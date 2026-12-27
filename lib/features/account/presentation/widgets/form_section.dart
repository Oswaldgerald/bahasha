import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';

/// Card that groups related inputs under an English and Swahili heading.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.title,
    required this.swahiliTitle,
    required this.children,
  });

  final String title;
  final String swahiliTitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.titleMedium),
            Text(swahiliTitle, style: textTheme.bodySmall),
            for (final child in children) ...[
              const SizedBox(height: 16),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
