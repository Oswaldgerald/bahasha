import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/widgets/button_spinner.dart';

/// Cards that scroll below a header and end with a "Load more" button while
/// pages remain.
class PagedListView extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    required this.emptyMessage,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
    required this.onRefresh,
  });

  /// The header above the items and the footer below them.
  static const _fixedRows = 2;

  final Widget header;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Widget emptyMessage;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppLayout.pagePadding,
          AppLayout.pagePadding,
          AppLayout.pagePadding,
          28,
        ),
        itemCount: itemCount + _fixedRows,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: _buildRow,
      ),
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    if (index == 0) return header;
    if (index <= itemCount) return itemBuilder(context, index - 1);
    return _footer;
  }

  Widget get _footer {
    if (itemCount == 0) return emptyMessage;
    if (!hasMore) return const SizedBox.shrink();
    return Center(
      child: TextButton.icon(
        onPressed: loadingMore ? null : onLoadMore,
        icon: loadingMore
            ? const ButtonSpinner()
            : const Icon(Icons.expand_more_rounded),
        label: const Text('Load more · Zaidi'),
      ),
    );
  }
}
