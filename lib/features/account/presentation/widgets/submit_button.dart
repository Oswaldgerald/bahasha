import 'package:flutter/material.dart';

import '../../../../core/widgets/button_spinner.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.submitting,
    required this.onPressed,
  });

  final String label;
  final bool submitting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!submitting) {
      return FilledButton(onPressed: onPressed, child: Text(label));
    }
    return FilledButton.icon(
      onPressed: null,
      icon: const ButtonSpinner(),
      label: const Text('Saving · Inahifadhi...'),
    );
  }
}
