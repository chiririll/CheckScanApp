import 'dart:convert';

import 'package:checkscan/core/export/receipts_jsonl.dart';
import 'package:checkscan/core/export/receipts_jsonl_import.dart';
import 'package:checkscan/core/models/receipt_record.dart';
import 'package:checkscan/core/state/app_state.dart';
import 'package:checkscan/core/storage/receipt_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_model/receipt_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../scan/fake_native_adapter.dart';
import '../support/receipt_fixtures.dart';

Receipt _receipt(String id, {int total = 1750}) => Receipt(
  id: id,
  issuedAt: DateTime.utc(2026, 8, 28, 15, 42),
  currency: 'RSD',
  scale: 3,
  type: 'refund',
  total: total,
  merchantName: 'Продавец',
  items: const [ReceiptItem(name: 'Помидоры', quantity: 1.75, price: 1000, sum: 1750)],
  extensions: const {providerLabelExtension: 'RS'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late ReceiptRepository repository;
  late AppState state;

  setUp(() {
    repository = ReceiptRepository(resolveDbPath: () async => inMemoryDatabasePath);
    state = AppState(repository: repository, adapter: FakeNativeAdapter());
  });

  tearDown(() async {
    state.dispose();
    await repository.close();
  });

  test('restores exported receipts and merchants, and skips duplicates within and across files', () async {
    final receipt = _receipt('new');
    final withoutId = _receipt('');
    final jsonl = encodeReceiptsJsonl([testRecord(receipt), testRecord(receipt), testRecord(withoutId)]);

    expect(await state.importReceiptsJsonl(jsonl), (added: 2, skipped: 1));
    expect(await state.importReceiptsJsonl(jsonl), (added: 0, skipped: 3));

    final restored = state.receipts.singleWhere((r) => r.receipt.id == 'new');
    expect(restored.receipt.toJson(), receipt.toJson());
    expect(restored.rawQr, isEmpty);
    expect(restored.canRetry, isFalse);
    expect(restored.isEditable, isFalse);
    expect((await repository.merchants.listAll()).single.id, restored.merchantId);
  });

  test('leaves an existing scan with the same receipt id untouched', () async {
    final local = await repository.upsertParsed(
      qrHash: 'provider:hash',
      adapterId: 'provider',
      rawQr: 'original QR',
      receipt: _receipt('existing'),
      lastStatus: statusIncomplete,
    );

    expect(await state.importReceiptsJsonl(_receipt('existing', total: 9000).encode()), (added: 0, skipped: 1));
    final kept = (await repository.listAll()).single;
    expect(kept.id, local.id);
    expect(kept.rawQr, local.rawQr);
    expect(kept.lastStatus, statusIncomplete);
    expect(kept.total, local.total);
  });

  test('reports the physical line number and makes no changes for a bad line', () async {
    final good = _receipt('new').encode();
    await expectLater(
      state.importReceiptsJsonl('$good\r\n\r\n{broken'),
      throwsA(isA<InvalidReceiptJsonl>().having((e) => e.line, 'line', 3)),
    );
    expect(await repository.listAll(), isEmpty);
    expect(await repository.merchants.listAll(), isEmpty);
  });

  test('rolls back receipts and merchants if a write fails', () async {
    final db = await repository.database.database;
    await db.execute('''
      CREATE TRIGGER reject_receipt BEFORE INSERT ON receipts
      WHEN NEW.total = 9000 BEGIN SELECT RAISE(ABORT, 'test error'); END
    ''');
    final contents = '${_receipt('first').encode()}\n${_receipt('second', total: 9000).encode()}';
    await expectLater(state.importReceiptsJsonl(contents), throwsA(isA<DatabaseException>()));
    expect(await repository.listAll(), isEmpty);
    expect(await repository.merchants.listAll(), isEmpty);
  });

  test('accepts blank files and CRLF with a UTF-8 BOM', () {
    expect(decodeReceiptsJsonl(' \r\n\n'), isEmpty);
    expect(decodeReceiptsJsonl('\uFEFF${_receipt('a').encode()}\r\n\r\n').single.id, 'a');
  });

  test('rejects other JSON formats, unsupported versions, and malformed receipt amounts', () {
    final receipt = _receipt('a').toJson();
    for (final invalid in [
      [],
      {...receipt, 'format': 'other'},
      {...receipt, 'version': 2},
      {...receipt, 'scale': -1},
      {...receipt, 'scale': 19},
      {...receipt, 'total': 10.5},
      {
        ...receipt,
        'items': [false],
      },
    ]) {
      expect(() => decodeReceiptsJsonl(jsonEncode(invalid)), throwsA(isA<InvalidReceiptJsonl>()));
    }
  });
}
