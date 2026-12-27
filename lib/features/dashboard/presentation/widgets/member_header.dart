import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_layout.dart';
import '../../../contributions/domain/member_data.dart';
import '../../../contributions/presentation/contribution_ui.dart';

class MemberHeader extends StatelessWidget {
  const MemberHeader({super.key, required this.name, required this.data});

  final String name;
  final MemberBootstrap data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: AppColors.onPrimaryMuted,
    );
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $name',
            style: textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            '${data.member.churchName} · Bahasha ${data.member.bahashaNumber}',
            style: muted,
          ),
          if (data.totalContributed case final total?) ...[
            const SizedBox(height: 22),
            Text(_totalLabel(data.activePeriod.year), style: muted),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatMoney(total),
                style: textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
            ),
          ],
          const SizedBox(height: 18),
          _CurrentWeek(week: data.activePeriod.week),
        ],
      ),
    );
  }

  static String _totalLabel(int? year) {
    return year == null
        ? 'Total contributed · Jumla'
        : 'Contributed in $year · Jumla ya $year';
  }
}

class _CurrentWeek extends StatelessWidget {
  const _CurrentWeek({required this.week});

  final ActiveWeek? week;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (title, detail) = _texts(week);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onPrimaryMuted,
                  ),
                ),
                Text(
                  detail,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static (String, String) _texts(ActiveWeek? week) {
    if (week == null) {
      return (
        'No active week · Hakuna wiki ya sasa',
        'Contact your church office',
      );
    }
    return (
      'Current week · Wiki ya sasa',
      'Week ${week.number} · ${formatDate(week.sundayDate)}',
    );
  }
}
