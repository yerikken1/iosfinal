import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';

/// The search box above the expense list.
///
/// It only displays and edits the text; the screen decides when to apply it.
class ExpenseSearchField extends StatelessWidget {
  const ExpenseSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onCleared,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: AppStrings.searchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: AppStrings.clearSearch,
                  icon: const Icon(Icons.close),
                  onPressed: onCleared,
                ),
        ),
        isDense: true,
      ),
    );
  }
}
