import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../domain/member_data.dart';
import '../contribution_ui.dart';

/// The category's icon on a light tint of the colour its church chose.
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({super.key, required this.category, this.size = 46});

  final ContributionCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category.colorHex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      ),
      child: Icon(
        categoryIcon(category.iconKey),
        color: color,
        size: size * 0.54,
      ),
    );
  }
}
