import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_layout.dart';
import '../payment_provider_name.dart';

/// Mobile-money networks as a list, so every choice is visible at once and
/// long names wrap instead of overflowing.
class ProviderPicker extends StatelessWidget {
  const ProviderPicker({
    super.key,
    required this.providers,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final List<String> providers;
  final String? selected;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final provider in providers)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ProviderOption(
              name: paymentProviderName(provider),
              selected: provider == selected,
              onTap: enabled ? () => onSelected(provider) : null,
            ),
          ),
      ],
    );
  }
}

class _ProviderOption extends StatelessWidget {
  const _ProviderOption({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = selected ? AppColors.primary : AppColors.inputBorder;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onTap != null,
      child: Material(
        color: selected ? AppColors.primarySoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          side: BorderSide(color: accent, width: selected ? 1.6 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
