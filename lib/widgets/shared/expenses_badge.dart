import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/finance_provider.dart';

/// Shows [child] with the number of saved expenses on it.
///
/// It watches [FinanceProvider], so adding or deleting an expense on any
/// screen changes the number at once.
class ExpensesBadge extends StatelessWidget {
  const ExpensesBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FinanceProvider>().expenses.length;
    return Badge.count(count: count, isLabelVisible: count > 0, child: child);
  }
}
