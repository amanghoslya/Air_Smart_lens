import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/creditHistoryResModel.dart';

/// The Ledger screen's state: the summary, the entries loaded so far, and the paging.
class CreditHistoryState {
  final bool isLoading; // first page
  final bool isLoadMore; // next page
  final String? type; // null = all, 'DEBIT', 'CREDIT'
  final CreditSummary? summary;
  final List<CreditHistoryItem> items;
  final int pageNo;
  final int totalPages;
  final int total;
  final String? error;

  const CreditHistoryState({
    this.isLoading = false,
    this.isLoadMore = false,
    this.type,
    this.summary,
    this.items = const [],
    this.pageNo = 1,
    this.totalPages = 1,
    this.total = 0,
    this.error,
  });

  bool get hasNextPage => pageNo < totalPages;

  CreditHistoryState copyWith({
    bool? isLoading,
    bool? isLoadMore,
    String? Function()? type,
    CreditSummary? summary,
    List<CreditHistoryItem>? items,
    int? pageNo,
    int? totalPages,
    int? total,
    String? error,
  }) {
    return CreditHistoryState(
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      type: type != null ? type() : this.type,
      summary: summary ?? this.summary,
      items: items ?? this.items,
      pageNo: pageNo ?? this.pageNo,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      error: error, // cleared unless passed again
    );
  }
}

class CreditHistoryNotifier extends StateNotifier<CreditHistoryState> {
  final Ref ref;
  static const pageSize = 10;

  /// Bumped on every first-page load, so a reply for an old filter is dropped.
  int _req = 0;

  CreditHistoryNotifier(this.ref) : super(const CreditHistoryState(isLoading: true)) {
    load();
  }

  /// First page for the current filter (also pull-to-refresh / retry).
  Future<void> load() async {
    final req = ++_req;
    final type = state.type;
    state = state.copyWith(isLoading: true, isLoadMore: false);
    try {
      final res = await ref.read(authServiceProvider).getCreditHistory(pageNo: 1, size: pageSize, type: type);
      if (!mounted || req != _req) return;
      final d = res.data;
      state = state.copyWith(
        isLoading: false,
        summary: d?.summary,
        items: d?.history ?? const [],
        pageNo: 1,
        totalPages: d?.pagination?.totalPages ?? 1,
        total: d?.pagination?.total ?? (d?.history?.length ?? 0),
      );
    } catch (e) {
      if (!mounted || req != _req) return;
      state = state.copyWith(isLoading: false, items: const [], error: _msg(e));
    }
  }

  /// All / Debit / Credit. Reloads from page 1.
  Future<void> setType(String? type) async {
    if (type == state.type && !state.isLoading) return;
    state = state.copyWith(type: () => type, items: const []);
    await load();
  }

  /// The next page, when the list is scrolled to its end.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadMore || !state.hasNextPage) return;
    final req = _req;
    state = state.copyWith(isLoadMore: true);
    try {
      final next = state.pageNo + 1;
      final res = await ref.read(authServiceProvider).getCreditHistory(pageNo: next, size: pageSize, type: state.type);
      if (!mounted || req != _req) return;
      final d = res.data;
      state = state.copyWith(
        isLoadMore: false,
        summary: d?.summary,
        items: [...state.items, ...?d?.history],
        pageNo: next,
        totalPages: d?.pagination?.totalPages ?? state.totalPages,
        total: d?.pagination?.total ?? state.total,
      );
    } catch (e) {
      if (!mounted || req != _req) return;
      state = state.copyWith(isLoadMore: false, error: _msg(e));
    }
  }
}

/// The server's message when there is one (the Dio interceptor puts it on `message`).
String _msg(Object e) {
  if (e is DioException) {
    final m = e.message?.trim() ?? '';
    if (m.isNotEmpty) return m;
    return 'Could not load the ledger. Check the internet and try again.';
  }
  return 'Could not load the ledger. Try again.';
}

/// Disposed when the Ledger closes, so it is fresh every time it opens.
final creditHistoryProvider = StateNotifierProvider.autoDispose<CreditHistoryNotifier, CreditHistoryState>(
  (ref) => CreditHistoryNotifier(ref),
);
