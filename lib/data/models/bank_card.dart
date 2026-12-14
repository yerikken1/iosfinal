import 'package:flutter/material.dart';

/// A card the user tracks by hand; holds no card number, CVV or PIN.
class BankCard {
  const BankCard({
    required this.id,
    required this.cardName,
    required this.colorValue,
    required this.currency,
    required this.createdAt,
    this.bankName = '',
  });

  factory BankCard.fromJson(Map<String, dynamic> json) {
    return BankCard(
      id: json['id'] as String,
      cardName: json['cardName'] as String,
      bankName: json['bankName'] as String? ?? '',
      colorValue: json['colorValue'] as int,
      currency: json['currency'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String cardName;

  /// Optional; empty when the user left it out.
  final String bankName;
  final int colorValue;
  final String currency;
  final DateTime createdAt;

  Color get color => Color(colorValue);

  BankCard copyWith({
    String? cardName,
    String? bankName,
    int? colorValue,
    String? currency,
  }) {
    return BankCard(
      id: id,
      cardName: cardName ?? this.cardName,
      bankName: bankName ?? this.bankName,
      colorValue: colorValue ?? this.colorValue,
      currency: currency ?? this.currency,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'cardName': cardName,
    'bankName': bankName,
    'colorValue': colorValue,
    'currency': currency,
    'createdAt': createdAt.toIso8601String(),
  };
}
