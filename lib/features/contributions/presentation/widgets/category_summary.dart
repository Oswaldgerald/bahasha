import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../domain/member_data.dart';
import '../contribution_ui.dart';
import 'category_icon_box.dart';

class CategorySummary extends StatelessWidget {
  const CategorySummary({
    super.key,
    required this.category,
    required this.paymentsAvailable,
    this.showPaymentHint = true,
  });

  final ContributionCategory category;
  final bool paymentsAvailable;
  final bool showPaymentHint;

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
                  Text('Total contributed · Jumla', style: textTheme.bodySmall),
                  Text(
                    formatMoney(category.totalContributed),
                    style: textTheme.titleLarge,
                  ),
                  if (showPaymentHint) ...[
                    const SizedBox(height: 4),
                    Text(_paymentHint, style: textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _paymentHint {
    if (!paymentsAvailable) {
      return 'Online payment coming soon · Malipo yanakuja';
    }
    return category.acceptsAppPayments
        ? 'Choose a week to pay · Chagua wiki ya kulipa'
        : 'Pay through your church · Lipa kupitia kanisa';
  }
}
