import 'package:nfc_card_reader/features/scanner/domain/entities/nfc_card.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/card_balance.dart';
import 'package:nfc_card_reader/features/scanner/domain/entities/card_transaction.dart';

class ScanHistoryEntry {
  const ScanHistoryEntry({
    required this.id,
    required this.cardId,
    required this.cardBrand,
    required this.cardType,
    required this.timestamp,
    required this.type,
    required this.amount,
    required this.source,
    required this.resultKind,
    this.balanceAfter,
    this.label,
    this.technology,
    this.message,
    this.debugDump,
  });

  final String id;
  final String cardId;
  final String cardBrand;
  final String cardType;
  final DateTime timestamp;
  final TransactionType type;
  final int amount;
  final TransactionSource source;
  final String resultKind;
  final int? balanceAfter;
  final String? label;
  final String? technology;
  final String? message;
  final String? debugDump;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cardId': cardId,
      'cardBrand': cardBrand,
      'cardType': cardType,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'amount': amount,
      'source': source.name,
      'resultKind': resultKind,
      'balanceAfter': balanceAfter,
      'label': label,
      'technology': technology,
      'message': message,
      'debugDump': debugDump,
    };
  }

  factory ScanHistoryEntry.fromJson(Map<dynamic, dynamic> json) {
    return ScanHistoryEntry(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      cardBrand: json['cardBrand'] as String,
      cardType: json['cardType'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: TransactionType.values.firstWhere(
        (value) => value.name == json['type'],
        orElse: () => TransactionType.unknown,
      ),
      amount: json['amount'] as int? ?? 0,
      source: TransactionSource.values.firstWhere(
        (value) => value.name == json['source'],
        orElse: () => TransactionSource.unknown,
      ),
      resultKind: json['resultKind'] as String? ?? 'unknown',
      balanceAfter: json['balanceAfter'] as int?,
      label: json['label'] as String?,
      technology: json['technology'] as String?,
      message: json['message'] as String?,
      debugDump: json['debugDump'] as String?,
    );
  }

  CardTransaction toTransaction() {
    return CardTransaction(
      id: id,
      cardId: cardId,
      cardBrand: cardBrand,
      cardType: cardType,
      timestamp: timestamp,
      type: type,
      amount: amount,
      balanceAfter: balanceAfter,
      source: source,
      label: label,
    );
  }
}

class LatestCardSnapshot {
  const LatestCardSnapshot({
    required this.brand,
    required this.cardType,
    required this.cardId,
    required this.technology,
    required this.updatedAt,
    required this.resultKind,
    this.cardNumber,
    this.balance,
    this.message,
    this.nfcCard,
  });

  final CardBrand brand;
  final String cardType;
  final String cardId;
  final String technology;
  final DateTime updatedAt;
  final String resultKind;
  final String? cardNumber;
  final CardBalance? balance;
  final String? message;
  final NfcCard? nfcCard;

  bool get hasReadableBalance =>
      balance != null && balance!.isFromNfc && resultKind == 'success';
}
