import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/finance_provider.dart';

/// Shows [child] with the number of saved operations, both expenses and income.
///
/// It watches [FinanceProvider], so adding or deleting an operation on any
/// screen changes the number at once.
class ExpensesBadge extends StatelessWidget {
  const ExpensesBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FinanceProvider>().entries.length;
    return Badge.count(count: count, isLabelVisible: count > 0, child: child);
  }
}
