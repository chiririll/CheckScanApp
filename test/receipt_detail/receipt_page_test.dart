import 'package:checkscan/core/models/receipt_record.dart';
import 'package:checkscan/core/state/app_state.dart';
import 'package:checkscan/core/storage/receipt_repository.dart';
import 'package:checkscan/features/receipt_detail/receipt_page.dart';
import 'package:checkscan/l10n/app_localizations.dart';
import 'package:receipt_model/receipt_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../scan/fake_native_adapter.dart';
import '../support/receipt_fixtures.dart';

class _FakeRepository extends ReceiptRepository {
  _FakeRepository() : super(resolveDbPath: () async => 'unused.db');

  String? deletedId;

  @override
  Future<void> deleteById(String id) async {
    deletedId = id;
  }

  @override
  Future<List<ReceiptRecord>> listAll() async => const [];
}

ReceiptRecord _sample({Map<String, dynamic>? extensions}) {
  return testRecord(
    testReceipt(taxId: '7707083893', items: const [milkItem], extensions: extensions ?? const {}),
    qrHash: 'eq_payload:r1',
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru');
  });

  late _FakeRepository repository;
  late AppState state;

  setUp(() {
    repository = _FakeRepository();
    state = AppState(
      repository: repository,
      adapter: FakeNativeAdapter(),
    )..receipts = [_sample()];
  });

  Future<void> openReceipt(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReceiptPage(state: state, receiptId: 'r1'),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> openActions(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ещё'));
    await tester.pumpAndSettle();
  }

  testWidgets('refresh is a pull gesture and is not in the overflow menu', (tester) async {
    await openReceipt(tester);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    await openActions(tester);
    expect(find.text('Обновить данные'), findsNothing);
    expect(find.text('Удалить'), findsWidgets);
  });

  testWidgets('overflow copies each item with its quantity, price and recorded total', (tester) async {
    state.receipts = [
      testRecord(testReceipt(
        currency: 'EUR',
        scale: 3,
        items: const [
          ReceiptItem(name: 'Сыр\nвыдержанный', quantity: 0.5, price: 4500, sum: 2200),
          ReceiptItem(name: 'Хлеб', quantity: 2, price: 1000, sum: 2000),
        ],
      )),
    ];
    String? copiedText;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copiedText = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await openReceipt(tester);
    await openActions(tester);
    await tester.tap(find.text('Копировать позиции'));
    await tester.pumpAndSettle();

    expect(copiedText, 'Сыр выдержанный — 0.5 × 4,500 EUR = 2,200 EUR\nХлеб — 2 × 1 EUR = 2 EUR');
    expect(find.text('Позиции скопированы'), findsOneWidget);
  });

  testWidgets('overflow delete asks for confirmation and cancel keeps the receipt', (tester) async {
    await openReceipt(tester);
    expect(find.text('История'), findsOneWidget);

    await openActions(tester);
    await tester.tap(find.text('Удалить').last);
    await tester.pumpAndSettle();
    expect(find.text('Удалить чек?'), findsOneWidget);
    expect(find.text('Чек исчезнет из истории и статистики.'), findsOneWidget);

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Молоко 1 л'), findsOneWidget);
    expect(repository.deletedId, isNull);
    expect(state.receipts, isNotEmpty);
  });

  testWidgets('confirming delete removes the receipt and leaves the page', (tester) async {
    await openReceipt(tester);

    await openActions(tester);
    await tester.tap(find.text('Удалить').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('open'), findsOneWidget);
    expect(find.text('Молоко 1 л'), findsNothing);
    expect(repository.deletedId, 'r1');
    expect(state.receipts, isEmpty);
  });

  testWidgets('receipt without items is shown as a successful empty list', (tester) async {
    final empty = Receipt(
      id: 'r1',
      issuedAt: DateTime(2026, 8, 28, 18, 42),
      currency: 'RSD',
      scale: 2,
      type: 'sale',
      total: 174900,
      extensions: const {itemsUnavailableExtension: true},
    );
    state.receipts = [
      ReceiptRecord(
        id: 'r1',
        qrHash: 'rs_purs:h',
        adapterId: 'rs_purs',
        status: ReceiptStatus.ok,
        issuedAt: empty.issuedAt,
        merchantName: empty.merchantName,
        total: empty.total,
        currency: empty.currency,
        scale: 2,
        itemCount: 0,
        payload: empty.encode(),
        scannedAt: DateTime(2026, 8, 28, 18, 50),
        rawQr: 'https://suf.purs.gov.rs/v/?vl=x',
      ),
    ];
    await openReceipt(tester);
    expect(find.text('В чеке нет товаров'), findsOneWidget);
    expect(find.text('Список покупок пока не пришёл'), findsNothing);
    expect(find.text('Обновить состав'), findsNothing);
    await openActions(tester);
    expect(find.text('Копировать позиции'), findsNothing);
  });

  testWidgets('metadata stays collapsed until the spoiler is opened', (tester) async {
    state.receipts = [
      _sample(
        extensions: {
          'extra': {'fn': '8710000100905518'},
        },
      ),
    ];
    await openReceipt(tester);

    expect(find.text('Метаданные'), findsOneWidget);
    expect(find.text('fn'), findsNothing);
    expect(find.text('8710000100905518'), findsNothing);

    await tester.tap(find.text('Метаданные'));
    await tester.pumpAndSettle();

    expect(find.text('fn'), findsOneWidget);
    expect(find.text('8710000100905518'), findsOneWidget);
    expect(find.text('ИНН'), findsOneWidget);
    expect(find.text('7707083893'), findsOneWidget);
  });
}
