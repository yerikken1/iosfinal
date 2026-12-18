import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/finance_provider.dart';
import '../not_found/not_found_screen.dart';
import 'card_detail_screen.dart';

/// The target of a `/card/<id>` link: the card's screen, or "not found" when
/// no such card exists (a mistyped id, or a card that was deleted).
class CardLinkScreen extends StatefulWidget {
  const CardLinkScreen({super.key, required this.cardId});

  final String cardId;

  @override
  State<CardLinkScreen> createState() => _CardLinkScreenState();
}

class _CardLinkScreenState extends State<CardLinkScreen> {
  // Decided once: deleting the card from its own screen must not swap this
  // page for "not found" while it is closing.
  late final bool _exists =
      context.read<FinanceProvider>().cardById(widget.cardId) != null;

  @override
  Widget build(BuildContext context) {
    return _exists
        ? CardDetailScreen(cardId: widget.cardId)
        : const NotFoundScreen();
  }
}
