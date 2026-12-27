import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Circle with the member's initials.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.name, this.radius = 19});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primarySoft,
      foregroundColor: AppColors.primary,
      child: Text(
        _initials,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: radius * 0.68, fontWeight: FontWeight.w700),
      ),
    );
  }

  String get _initials {
    final parts = name.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    if (parts.isEmpty) return 'B';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}
