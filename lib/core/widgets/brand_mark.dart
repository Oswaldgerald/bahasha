import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The church emblem used on the Bahasha website's sign-in page.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(Icons.church_rounded, size: size * 0.54, color: Colors.white),
    );
  }
}
