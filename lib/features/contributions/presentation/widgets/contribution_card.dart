import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/member_data.dart';
import '../contribution_ui.dart';

class ContributionCard extends StatelessWidget {
  const ContributionCard({super.key, required this.contribution});

  final ContributionRecord contribution;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = contributionStatusTone(contribution.status);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.cardPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: tone.background,
              foregroundColor: tone.foreground,
              child: Icon(
                contributionStatusIcon(contribution.status),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatMoney(contribution.amount),
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    'Week ${contribution.weekNumber} · ${formatDate(contribution.contributionDate)}',
                    style: textTheme.bodySmall,
                  ),
                  Text(contribution.reference, style: textTheme.bodySmall),
                  const SizedBox(height: 8),
                  StatusPill(
                    label: contributionStatusLabel(contribution.status),
                    tone: tone,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
