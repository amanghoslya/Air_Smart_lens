import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Items per page for every list API that takes a page number and a limit.
const kPageSize = 10;

/// A list read from the API page by page: the pages loaded so far.
class PagedList<R, T> {
  /// The first page's answer, for what comes with the list (a summary, an unread count, the total).
  final R first;
  final List<T> items;

  /// The last page loaded.
  final int page;
  final bool hasMore;
  final bool loadingMore;

  const PagedList({required this.first, required this.items, this.page = 1, this.hasMore = false, this.loadingMore = false});

  PagedList<R, T> copyWith({List<T>? items, int? page, bool? hasMore, bool? loadingMore}) => PagedList(
        first: first,
        items: items ?? this.items,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

/// What a list answer says about paging; any of it may be missing.
typedef PageInfo = ({int? total, int? totalPages, bool? hasNext});

/// A list API read [kPageSize] at a time: [build] loads page 1, [loadMore] the next page
/// (call it when the list is scrolled to its end, see `PageEndLoader`).
/// Invalidating the provider starts again from page 1.
abstract class PagedListNotifier<R, T> extends AutoDisposeAsyncNotifier<PagedList<R, T>> {
  /// Fetches one page; [page] counts from 1.
  Future<R> fetchPage(int page, int limit);

  /// The items of one page's answer.
  List<T> itemsOf(R res);

  /// How many items the server sent on this page, before [itemsOf] dropped any.
  int countOf(R res) => itemsOf(res).length;

  PageInfo pageInfoOf(R res);

  /// An item's id, so an item that moved to the next page while paging is not shown twice.
  Object? keyOf(T item) => null;

  /// Keeps the list after the last screen showing it closes.
  bool get keepAlive => false;

  /// Bumped on every build and dispose, so a page that arrives for an older build is dropped.
  int _gen = 0;

  @override
  Future<PagedList<R, T>> build() async {
    _gen++;
    ref.onDispose(() => _gen++);
    if (keepAlive) ref.keepAlive();
    final res = await fetchPage(1, kPageSize);
    return PagedList(first: res, items: itemsOf(res), page: 1, hasMore: _hasMore(res, 1));
  }

  bool _hasMore(R res, int page) {
    if (countOf(res) == 0) return false;
    final i = pageInfoOf(res);
    if (i.hasNext != null) return i.hasNext!;
    if (i.totalPages != null) return page < i.totalPages!;
    if (i.total != null) return page * kPageSize < i.total!;
    return countOf(res) >= kPageSize;
  }

  /// Loads the next page and adds its items. Does nothing while a page is loading or when there
  /// are no more pages; a page that fails is asked for again on the next scroll.
  Future<void> loadMore() async {
    final cur = state.valueOrNull;
    if (cur == null || state.isLoading || cur.loadingMore || !cur.hasMore) return;
    final gen = _gen;
    state = AsyncData(cur.copyWith(loadingMore: true));
    final next = cur.page + 1;
    try {
      final res = await fetchPage(next, kPageSize);
      if (gen != _gen) return;
      final seen = <Object>{};
      for (final e in cur.items) {
        final k = keyOf(e);
        if (k != null) seen.add(k);
      }
      final add = <T>[];
      for (final e in itemsOf(res)) {
        final k = keyOf(e);
        if (k == null || seen.add(k)) add.add(e);
      }
      state = AsyncData(cur.copyWith(items: [...cur.items, ...add], page: next, hasMore: _hasMore(res, next), loadingMore: false));
    } catch (_) {
      if (gen != _gen) return;
      state = AsyncData(cur.copyWith(loadingMore: false));
    }
  }
}
