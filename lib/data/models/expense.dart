import '../../core/constants/app_constants.dart';

/// One manually entered expense, linked to a card and a category by id.
class Expense {
  const Expense({
    required this.id,
    required this.cardId,
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.date,
    this.notes = '',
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
    );
  }

  final String id;
  final String cardId;
  final String categoryId;

  /// Always positive, in the currency of the card it belongs to.
  final double amount;
  final String description;
  final DateTime date;
  final String notes;

  Expense copyWith({
    String? cardId,
    String? categoryId,
    double? amount,
    String? description,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id,
      cardId: cardId ?? this.cardId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      notes: notes ?? this.notes,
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
  };
}
