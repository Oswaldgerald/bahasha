import 'package:flutter/material.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/home_button.dart';
import '../../../core/widgets/state_message.dart';
import '../../payments/data/payment_api_service.dart';
import '../../payments/presentation/payment_page.dart';
import '../data/member_api_service.dart';
import '../domain/member_data.dart';
import 'paged_list.dart';
import 'widgets/category_summary.dart';
import 'widgets/contribution_card.dart';
import 'widgets/paged_list_view.dart';
import 'widgets/week_card.dart';

class CategoryDetailPage extends StatefulWidget {
  const CategoryDetailPage({
    super.key,
    required this.category,
    required this.financialYearId,
    required this.memberData,
    required this.paymentGateway,
    required this.paymentsAvailable,
    this.onPaymentCompleted,
  });

  final ContributionCategory category;
  final String? financialYearId;
  final MemberDataGateway memberData;
  final PaymentGateway paymentGateway;
  final bool paymentsAvailable;

  /// Refreshes the dashboard and returns this category with its new total.
  final Future<ContributionCategory?> Function()? onPaymentCompleted;

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  late ContributionCategory _category = widget.category;
  late final _weeks = PagedList<ContributionWeek>(
    (cursor) => widget.memberData.categoryWeeks(
      categoryId: widget.category.id,
      financialYearId: widget.financialYearId,
      cursor: cursor,
    ),
  );
  late final _contributions = PagedList<ContributionRecord>(
    (cursor) => widget.memberData.contributions(
      categoryId: widget.category.id,
      financialYearId: widget.financialYearId,
      cursor: cursor,
    ),
  );
  bool _loading = true;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Keeps the lists on screen while refreshing. A failure only takes over the
  /// page when there is nothing to show yet.
  Future<void> _load() async {
    try {
      await Future.wait([_weeks.reload(), _contributions.reload()]);
      _hasLoaded = true;
    } on Exception {
      if (_hasLoaded) {
        _showMessage('Could not refresh · Imeshindikana kusasisha.');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _retry() {
    setState(() => _loading = true);
    _load();
  }

  Future<void> _loadMore(PagedList<Object> list) async {
    if (list.loadingMore) return;
    final loading = list.loadMore();
    setState(() {});
    try {
      await loading;
    } on Exception {
      _showMessage('Could not load more. Please retry · Jaribu tena.');
    }
    if (mounted) setState(() {});
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openPayment(ContributionWeek week) async {
    final paymentCompleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PaymentPage(
          category: _category,
          week: week,
          financialYearId: widget.financialYearId,
          paymentGateway: widget.paymentGateway,
          paymentsAvailable: widget.paymentsAvailable,
        ),
      ),
    );
    if (paymentCompleted != true) return;
    await Future.wait([_load(), _refreshCategory()]);
  }

  Future<void> _refreshCategory() async {
    final refreshed = await widget.onPaymentCompleted?.call();
    if (!mounted || refreshed == null) return;
    setState(() => _category = refreshed);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: _CategoryTitle(category: _category),
          actions: const [HomeButton()],
          bottom: _category.isWeekly
              ? const TabBar(
                  tabs: [
                    Tab(text: 'Weeks · Wiki'),
                    Tab(text: 'History · Historia'),
                  ],
                )
              : null,
        ),
        body: ContentWidth(child: _body),
      ),
    );
  }

  Widget get _body {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (!_hasLoaded) return _LoadFailure(onRetry: _retry);
    final history = _historyList;
    if (!_category.isWeekly) return history;
    return TabBarView(children: [_weekList, history]);
  }

  Widget get _weekList {
    return _withSummary(
      list: _weeks,
      emptyMessage: const StateMessage(
        icon: Icons.calendar_today_rounded,
        title: 'No weeks have been set up yet.',
        swahiliTitle: 'Hakuna ratiba ya wiki.',
      ),
      itemBuilder: (_, index) {
        final week = _weeks.items[index];
        return WeekCard(week: week, onPay: () => _openPayment(week));
      },
    );
  }

  Widget get _historyList {
    return _withSummary(
      list: _contributions,
      // Weekly categories explain payment beside the weeks instead.
      showPaymentHint: !_category.isWeekly,
      emptyMessage: const StateMessage(
        icon: Icons.receipt_long_rounded,
        title: 'No contributions recorded yet.',
        swahiliTitle: 'Hakuna sadaka iliyorekodiwa.',
      ),
      itemBuilder: (_, index) =>
          ContributionCard(contribution: _contributions.items[index]),
    );
  }

  Widget _withSummary({
    required PagedList<Object> list,
    required Widget emptyMessage,
    required IndexedWidgetBuilder itemBuilder,
    bool showPaymentHint = true,
  }) {
    return PagedListView(
      header: CategorySummary(
        category: _category,
        paymentsAvailable: widget.paymentsAvailable,
        showPaymentHint: showPaymentHint,
      ),
      itemCount: list.items.length,
      itemBuilder: itemBuilder,
      emptyMessage: emptyMessage,
      hasMore: list.hasMore,
      loadingMore: list.loadingMore,
      onLoadMore: () => _loadMore(list),
      onRefresh: _load,
    );
  }
}

class _CategoryTitle extends StatelessWidget {
  const _CategoryTitle({required this.category});

  final ContributionCategory category;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(category.swahiliName),
        if (category.name != category.swahiliName)
          Text(category.name, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: StateMessage(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load this category.',
          swahiliTitle: 'Imeshindikana kupakia taarifa.',
          onRetry: onRetry,
        ),
      ),
    );
  }
}
