import 'package:flutter/material.dart';

import '../../../core/constants/app_layout.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../../core/widgets/state_message.dart';
import '../../contributions/data/member_api_service.dart';
import '../../contributions/domain/member_data.dart';
import '../../contributions/presentation/category_detail_page.dart';
import '../../payments/data/payment_api_service.dart';
import 'widgets/category_card.dart';
import 'widgets/member_header.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.memberName,
    required this.memberData,
    required this.paymentGateway,
    required this.onOpenAccount,
  });

  final String memberName;
  final MemberDataGateway memberData;
  final PaymentGateway paymentGateway;
  final VoidCallback onOpenAccount;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  MemberBootstrap? _bootstrap;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final result = await widget.memberData.bootstrap();
      if (mounted) setState(() => _bootstrap = result);
    } on Exception {
      if (mounted) _showLoadFailure();
    }
  }

  void _showLoadFailure() {
    setState(() => _failed = true);
    if (_bootstrap == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not refresh. Showing saved data · Imeshindikana kusasisha.',
        ),
      ),
    );
  }

  /// Reloads the totals after a payment and returns the category's new state.
  Future<ContributionCategory?> _reloadCategory(String categoryId) async {
    await _load();
    return _bootstrap?.categoryById(categoryId);
  }

  void _openCategory(MemberBootstrap data, ContributionCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryDetailPage(
          category: category,
          financialYearId: data.activePeriod.financialYearId,
          memberData: widget.memberData,
          paymentGateway: widget.paymentGateway,
          paymentsAvailable:
              data.capabilities.paymentsEnabled && category.paymentsEnabled,
          onPaymentCompleted: () => _reloadCategory(category.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppLayout.pagePadding,
        title: const Row(
          children: [
            BrandMark(size: 34),
            SizedBox(width: 10),
            Flexible(child: Text('Bahasha')),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'My account · Akaunti yangu',
              onPressed: widget.onOpenAccount,
              icon: MemberAvatar(name: widget.memberName),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: _DashboardBody(
          memberName: widget.memberName,
          data: _bootstrap,
          failed: _failed,
          onRefresh: _load,
          onCategorySelected: _openCategory,
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.memberName,
    required this.data,
    required this.failed,
    required this.onRefresh,
    required this.onCategorySelected,
  });

  final String memberName;
  final MemberBootstrap? data;
  final bool failed;
  final Future<void> Function() onRefresh;
  final void Function(MemberBootstrap, ContributionCategory) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    if (data != null) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: _DashboardList(
          memberName: memberName,
          data: data,
          onSelected: onCategorySelected,
        ),
      );
    }
    if (!failed) return const Center(child: CircularProgressIndicator());
    return Center(
      child: SingleChildScrollView(
        child: StateMessage(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load your contributions.',
          swahiliTitle: 'Imeshindikana kupakia taarifa.',
          onRetry: onRefresh,
        ),
      ),
    );
  }
}

class _DashboardList extends StatelessWidget {
  const _DashboardList({
    required this.memberName,
    required this.data,
    required this.onSelected,
  });

  final String memberName;
  final MemberBootstrap data;
  final void Function(MemberBootstrap, ContributionCategory) onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppLayout.pagePadding,
        8,
        AppLayout.pagePadding,
        28,
      ),
      children: [
        MemberHeader(name: memberName, data: data),
        const SizedBox(height: 26),
        Text('Choose a contribution', style: textTheme.titleLarge),
        Text('Chagua aina ya sadaka', style: textTheme.bodySmall),
        const SizedBox(height: 14),
        if (data.categories.isEmpty)
          const Card(
            child: StateMessage(
              icon: Icons.volunteer_activism_rounded,
              title: 'No contribution categories yet.',
              swahiliTitle: 'Hakuna aina za sadaka zilizowekwa.',
            ),
          ),
        for (final category in data.categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CategoryCard(
              category: category,
              onTap: () => onSelected(data, category),
            ),
          ),
      ],
    );
  }
}
