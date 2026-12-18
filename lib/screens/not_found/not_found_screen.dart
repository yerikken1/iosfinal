import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../widgets/shared/empty_state.dart';

/// Shown when a link points to something the app does not have.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.notFoundTitle)),
      body: const EmptyState(
        icon: Icons.link_off,
        title: AppStrings.notFoundTitle,
        message: AppStrings.notFoundHint,
      ),
    );
  }
}
