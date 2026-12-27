import 'package:flutter/material.dart';

import '../constants/app_layout.dart';
import 'status_tone.dart';

/// Inline message that explains a problem or a limit where it applies.
class NoticeBox extends StatelessWidget {
  const NoticeBox({
    super.key,
    required this.message,
    required this.tone,
    this.icon = Icons.info_outline_rounded,
  });

  final String message;
  final StatusTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: tone.foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: tone.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
