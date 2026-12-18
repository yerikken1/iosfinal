import '../core/constants/app_constants.dart';
import 'entry_kind.dart';

/// One manually entered money movement, an expense or an income, linked to a
/// card and a category by id.
class Expense {
  const Expense({
    required this.id,
    required this.cardId,
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.date,
    this.notes = '',
    this.kind = EntryKind.expense,
    this.currency,
  });

  /// Throws when the saved amount is not a usable money value, so the store
  /// skips the entry instead of letting it break every total.
  factory Expense.fromJson(Map<String, dynamic> json) {
    final amount = (json['amount'] as num).toDouble();
    if (!amount.isFinite || amount <= 0 || amount > AppConstants.maxAmount) {
      throw FormatException('Amount out of range', amount);
    }
    return Expense(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      categoryId: json['categoryId'] as String,
      amount: amount,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String? ?? '',
      kind: EntryKind.fromName(json['kind']),
      currency: json['currency'] as String?,
    );
  }

  final String id;
  final String cardId;
  final String categoryId;

  /// Always positive, in [currency]; [kind] says which way the money went.
  final double amount;
  final String description;
  final DateTime date;
  final String notes;
  final EntryKind kind;

  /// Null means the currency of the card, as in data saved by older versions.
  final String? currency;

  /// What the record does to a balance: income adds, an expense takes away.
  double get signedAmount => kind == EntryKind.income ? amount : -amount;

  Expense copyWith({
    String? cardId,
    String? categoryId,
    double? amount,
    String? description,
    DateTime? date,
    String? notes,
    EntryKind? kind,
    String? currency,
  }) {
    return Expense(
      id: id,
      cardId: cardId ?? this.cardId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'cardId': cardId,
    'categoryId': categoryId,
    'amount': amount,
    'description': description,
    'date': date.toIso8601String(),
    'notes': notes,
    'kind': kind.name,
    'currency': currency,
  };
}
