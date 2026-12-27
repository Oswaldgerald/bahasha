import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_layout.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../contributions/domain/member_data.dart';
import '../../../contributions/presentation/contribution_ui.dart';
import '../../../contributions/presentation/widgets/category_icon_box.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final ContributionCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppLayout.cardPadding),
          child: Row(
            children: [
              CategoryIconBox(category: category),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.swahiliName, style: textTheme.titleMedium),
                    Text(
                      frequencyLabel(category.frequency),
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatMoney(category.totalContributed),
                          style: textTheme.titleMedium,
                        ),
                        // Only a weekly category the member can catch up on
                        // is ever behind or up to date.
                        if (category.acceptsAppPayments)
                          _WeeksPill(missingWeeks: category.missingWeeksCount),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeksPill extends StatelessWidget {
  const _WeeksPill({required this.missingWeeks});

  final int missingWeeks;

  @override
  Widget build(BuildContext context) {
    if (missingWeeks == 0) {
      return const StatusPill(
        label: 'Up to date · Imekamilika',
        tone: StatusTone.success,
      );
    }
    return StatusPill(
      label: '$missingWeeks missing · Hazijalipwa',
      tone: StatusTone.warning,
    );
  }
}
