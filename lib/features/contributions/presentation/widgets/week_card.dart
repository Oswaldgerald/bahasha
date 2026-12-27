import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/member_data.dart';
import '../contribution_ui.dart';

class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.week, required this.onPay});

  final ContributionWeek week;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        key: ValueKey('contribution-week-${week.id}'),
        onTap: week.paymentEligible ? onPay : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          // The amount or action moves below the details when both don't fit
          // on one line, such as with large text.
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                _WeekDetails(week: week),
                _WeekTrailing(week: week),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekDetails extends StatelessWidget {
  const _WeekDetails({required this.week});

  final ContributionWeek week;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Week ${week.number}', style: textTheme.titleMedium),
        Text(formatDate(week.sundayDate), style: textTheme.bodySmall),
        const SizedBox(height: 8),
        StatusPill(
          label: weekStateLabel(week.state),
          tone: weekStateTone(week.state),
        ),
      ],
    );
  }
}

/// What the member gave for the week, or how to pay it.
class _WeekTrailing extends StatelessWidget {
  const _WeekTrailing({required this.week});

  final ContributionWeek week;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (week.contributed.amount > 0) {
      return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Text(
          formatMoney(week.contributed),
          style: textTheme.titleMedium,
        ),
      );
    }
    if (!week.paymentEligible) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            'Pay · Lipa',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
      ],
    );
  }
}
