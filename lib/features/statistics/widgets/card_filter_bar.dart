import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/bank_card.dart';

/// Chips to switch the statistics between all cards and a single card.
class CardFilterBar extends StatelessWidget {
  const CardFilterBar({
    super.key,
    required this.cards,
    required this.selectedCardId,
    required this.onSelected,
  });

  final List<BankCard> cards;

  /// The chosen card, or null for all cards.
  final String? selectedCardId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text(AppStrings.allCards),
            selected: selectedCardId == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final card in cards) ...[
            const SizedBox(width: AppSpacing.sm),
            ChoiceChip(
              avatar: CircleAvatar(backgroundColor: card.color, radius: 6),
              label: Text(card.cardName),
              selected: selectedCardId == card.id,
              onSelected: (_) => onSelected(card.id),
            ),
          ],
        ],
      ),
    );
  }
}
