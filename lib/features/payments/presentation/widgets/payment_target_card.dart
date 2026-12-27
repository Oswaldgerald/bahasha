import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../contributions/domain/member_data.dart';
import '../../../contributions/presentation/contribution_ui.dart';
import '../../../contributions/presentation/widgets/category_icon_box.dart';

/// The category and week that the payment is for.
class PaymentTargetCard extends StatelessWidget {
  const PaymentTargetCard({
    super.key,
    required this.category,
    required this.week,
  });

  final ContributionCategory category;
  final ContributionWeek week;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.cardPadding),
        child: Row(
          children: [
            CategoryIconBox(category: category, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.swahiliName, style: textTheme.titleLarge),
                  Text(
                    'Week ${week.number} · ${formatDate(week.sundayDate)}',
                    style: textTheme.bodyMedium,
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
