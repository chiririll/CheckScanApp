import 'package:sqflite/sqflite.dart';

import '../storage/database.dart';
import '../storage/row.dart';
import '../util/collections.dart';
import 'merchant.dart';

class MerchantRepository {
  MerchantRepository({required this.database});

  final CheckScanDatabase database;

  Future<Database> get _db => database.database;

  Future<List<Merchant>> listAll() async {
    final db = await _db;
    final rows = await db.query('merchant', orderBy: 'name ASC');
    final aliasRows = await db.query('merchant_alias');
    final aliases = <String, List<MerchantAlias>>{};
    for (final row in aliasRows) {
      aliases.putIfAbsent(row.str('merchant_id'), () => []).add(
        MerchantAlias(id: row.str('id'), name: row.optStr('name'), taxId: row.optStr('tax_id')),
      );
    }
    return [
      for (final row in rows)
        Merchant(
          id: row.str('id'),
          name: row.str('name'),
          parentId: row.optStr('parent_id'),
          aliases: aliases[row.str('id')] ?? const [],
        ),
    ];
  }

  /// Merchant id for a receipt: by tax id, then by name, else a new merchant.
  Future<String> resolve({String? name, String? taxId, Transaction? transaction}) async {
    final trimmedTax = trimmedOrNull(taxId);
    final trimmedName = trimmedOrNull(name);
    Future<String> resolveIn(DatabaseExecutor db) async {
      for (final (column, value) in [('tax_id', trimmedTax), ('name', trimmedName)]) {
        if (value == null) continue;
        final rows = await db.query('merchant_alias', where: '$column = ?', whereArgs: [value], limit: 1);
        if (rows.isNotEmpty) return rows.first.str('merchant_id');
      }
      final merchantId = await db.insert('merchant', {'name': trimmedName ?? '—'});
      await db.insert('merchant_alias', {
        'name': trimmedName,
        'tax_id': trimmedTax,
        'merchant_id': merchantId,
      });
      return '$merchantId';
    }

    return transaction != null ? resolveIn(transaction) : (await _db).transaction(resolveIn);
  }

  Future<void> update(
    String id, {
    String? name,
    String? parentId,
    bool clearParent = false,
  }) async {
    final values = <String, Object?>{
      'name': ?name?.trim(),
      if (clearParent) 'parent_id': null else if (parentId != null && parentId != id) 'parent_id': dbId(parentId),
    };
    if (values.isEmpty) return;
    await (await _db).update('merchant', values, where: 'id = ?', whereArgs: [dbId(id)]);
  }

  Future<void> addAlias(String merchantId, {String? name, String? taxId}) async {
    final trimmedName = trimmedOrNull(name);
    final trimmedTax = trimmedOrNull(taxId);
    if (trimmedName == null && trimmedTax == null) return;
    await (await _db).insert('merchant_alias', {
      'name': trimmedName,
      'tax_id': trimmedTax,
      'merchant_id': dbId(merchantId),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
