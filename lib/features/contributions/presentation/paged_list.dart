import '../domain/member_data.dart';

/// Items gathered so far from a cursor-paginated endpoint.
class PagedList<T> {
  PagedList(this._fetch);

  final Future<PagedResult<T>> Function(String? cursor) _fetch;
  final List<T> items = [];
  bool hasMore = false;
  bool loadingMore = false;
  String? _cursor;

  Future<void> reload() async {
    final page = await _fetch(null);
    items.clear();
    _append(page);
  }

  Future<void> loadMore() async {
    loadingMore = true;
    try {
      _append(await _fetch(_cursor));
    } finally {
      loadingMore = false;
    }
  }

  void _append(PagedResult<T> page) {
    items.addAll(page.items);
    _cursor = page.nextCursor;
    hasMore = page.hasMore;
  }
}
