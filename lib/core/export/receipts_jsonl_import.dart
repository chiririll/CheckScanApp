import 'dart:convert';

import 'package:receipt_model/receipt_model.dart';

class InvalidReceiptJsonl implements Exception {
  const InvalidReceiptJsonl(this.line);

  final int line;
}

/// Validates every nonblank line before any receipt is written to storage.
List<Receipt> decodeReceiptsJsonl(String contents) {
  final receipts = <Receipt>[];
  var line = 0;
  for (final text in const LineSplitter().convert(contents)) {
    line++;
    final raw = text.trim();
    if (raw.isEmpty) continue;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic> || !_validReceipt(json)) throw InvalidReceiptJsonl(line);
      receipts.add(Receipt.fromJson(json));
    } on FormatException {
      throw InvalidReceiptJsonl(line);
    }
  }
  return receipts;
}

// Receipt.fromJson tolerates missing or malformed fields for display. Import must
// not silently turn a broken backup into receipts with zero totals or today's date.
bool _validReceipt(Map<String, dynamic> json) {
  final issuedAt = json['issued_at'];
  final currency = json['currency'];
  final scale = json['scale'];
  final items = json['items'];
  final merchant = json['merchant'];
  final extensions = json['extensions'];
  return Receipt.isReceiptJson(json) &&
      json['version'] is int &&
      json['version'] == receiptFormatVersion &&
      json['id'] is String &&
      issuedAt is String &&
      DateTime.tryParse(issuedAt) != null &&
      currency is String &&
      currency.trim().isNotEmpty &&
      scale is int &&
      scale >= 0 &&
      // 10^18 is the largest power of ten that fits the integer money divisor.
      scale <= 18 &&
      json['total'] is int &&
      (merchant == null || merchant is Map<String, dynamic>) &&
      (extensions == null || extensions is Map<String, dynamic>) &&
      (items == null || (items is List && items.every(_validItem)));
}

bool _validItem(Object? value) {
  if (value is! Map<String, dynamic>) return false;
  final quantity = value['quantity'];
  return value['name'] is String &&
      quantity is num &&
      quantity.isFinite &&
      value['price'] is int &&
      value['sum'] is int;
}
