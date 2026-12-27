import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Meaning of a status, with the colours that express it.
enum StatusTone {
  success(AppColors.success, AppColors.successSoft),
  warning(AppColors.warning, AppColors.warningSoft),
  danger(AppColors.error, AppColors.errorSoft),
  info(AppColors.primary, AppColors.primarySoft),
  neutral(AppColors.textSecondary, AppColors.surfaceMuted);

  const StatusTone(this.foreground, this.background);

  final Color foreground;
  final Color background;
}
