import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/api_key_controller.dart';
import '../../providers/rates_provider.dart';

/// Lets the user save a personal exchange-rate API key.
///
/// The key goes straight into encrypted storage; the field is hidden and is
/// never filled in again, so the saved key cannot be read back from the screen.
class ApiKeySection extends StatefulWidget {
  const ApiKeySection({super.key});

  @override
  State<ApiKeySection> createState() => _ApiKeySectionState();
}

class _ApiKeySectionState extends State<ApiKeySection> {
  final TextEditingController _controller = TextEditingController();

  /// A flag rather than the text, so the message follows the language.
  bool _rejected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final keys = context.read<ApiKeyController>();
    final rates = context.read<RatesProvider>();
    final saved = await keys.save(_controller.text);
    if (!mounted) {
      return;
    }
    setState(() => _rejected = !saved);
    if (saved) {
      _controller.clear();
      rates.reloadIfStarted();
    }
  }

  Future<void> _remove() async {
    final keys = context.read<ApiKeyController>();
    final rates = context.read<RatesProvider>();
    await keys.clear();
    if (!mounted) {
      return;
    }
    setState(() => _rejected = false);
    rates.reloadIfStarted();
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = context.watch<ApiKeyController>().hasKey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.apiKeyTitle, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(AppStrings.apiKeyHint),
        const SizedBox(height: AppSpacing.md),
        if (hasKey)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline),
            title: Text(AppStrings.apiKeySaved),
            trailing: IconButton(
              tooltip: AppStrings.apiKeyRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: _remove,
            ),
          )
        else
          TextField(
            controller: _controller,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: AppStrings.apiKeyField,
              errorText: _rejected ? AppStrings.apiKeyInvalid : null,
              prefixIcon: const Icon(Icons.vpn_key_outlined),
              suffixIcon: IconButton(
                tooltip: AppStrings.save,
                icon: const Icon(Icons.check),
                onPressed: _save,
              ),
            ),
          ),
      ],
    );
  }
}
