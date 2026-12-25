import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/smartSearchBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/smartSearchResModel.dart';

class SmartSearchState {
  final bool isLoading;
  final bool isLoadMore;
  final List<SmartSearchItem> items;
  final int total;
  final int pageNo;
  final int totalPages;
  final int limit;
  final bool hasNextPage;
  final ParsedQuery? parsedQuery;
  final Facets? facets;
  final String search;
  final String brand;
  final String lensType;
  final String coating;
  final String base;
  final String index;
  final double? minSph;
  final double? maxSph;
  final int? axis;
  final String sortBy;
  final String? error;

  const SmartSearchState({
    this.isLoading = false,
    this.isLoadMore = false,
    this.items = const [],
    this.total = 0,
    this.pageNo = 1,
    this.totalPages = 1,
    this.limit = 20,
    this.hasNextPage = false,
    this.parsedQuery,
    this.facets,
    this.search = '',
    this.brand = '',
    this.lensType = '',
    this.coating = '',
    this.base = '',
    this.index = '',
    this.minSph,
    this.maxSph,
    this.axis,
    this.sortBy = '',
    this.error,
  });

  SmartSearchState copyWith({
    bool? isLoading,
    bool? isLoadMore,
    List<SmartSearchItem>? items,
    int? total,
    int? pageNo,
    int? totalPages,
    int? limit,
    bool? hasNextPage,
    ParsedQuery? parsedQuery,
    Facets? facets,
    String? search,
    String? brand,
    String? lensType,
    String? coating,
    String? base,
    String? index,
    double? minSph,
    double? maxSph,
    int? axis,
    String? sortBy,
    String? error,
  }) {
    return SmartSearchState(
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      items: items ?? this.items,
      total: total ?? this.total,
      pageNo: pageNo ?? this.pageNo,
      totalPages: totalPages ?? this.totalPages,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      parsedQuery: parsedQuery ?? this.parsedQuery,
      facets: facets ?? this.facets,
      search: search ?? this.search,
      brand: brand ?? this.brand,
      lensType: lensType ?? this.lensType,
      coating: coating ?? this.coating,
      base: base ?? this.base,
      index: index ?? this.index,
      minSph: minSph ?? this.minSph,
      maxSph: maxSph ?? this.maxSph,
      axis: axis ?? this.axis,
      sortBy: sortBy ?? this.sortBy,
      error: error,
    );
  }
}

class SmartSearchNotifier extends StateNotifier<SmartSearchState> {
  final Ref ref;

  SmartSearchNotifier(this.ref) : super(const SmartSearchState());

  Future<void> search({
    String? query,
    String? brand,
    String? lensType,
    String? coating,
    String? base,
    String? index,
    double? minSph,
    double? maxSph,
    int? axis,
    String? sortBy,
  }) async {
    final q = query ?? state.search;
    state = state.copyWith(
      isLoading: true,
      isLoadMore: false,
      pageNo: 1,
      search: q,
      brand: brand ?? state.brand,
      lensType: lensType ?? state.lensType,
      coating: coating ?? state.coating,
      base: base ?? state.base,
      index: index ?? state.index,
      minSph: minSph ?? state.minSph,
      maxSph: maxSph ?? state.maxSph,
      axis: axis ?? state.axis,
      sortBy: sortBy ?? state.sortBy,
      error: null,
    );

    try {
      final service = ref.read(authServiceProvider);
      final res = await service.smartSearch(
        SmartSearchBodyModel(
          search: state.search,
          pageNo: 1,
          limit: state.limit,
          brand: state.brand,
          lensType: state.lensType,
          coating: state.coating,
          base: state.base,
          index: state.index,
          minSph: state.minSph,
          maxSph: state.maxSph,
          axis: state.axis,
          sortBy: state.sortBy,
        ),
      );

      final data = res.data;
      final list = data?.list ?? const [];
      final currentPage = data?.pageNo ?? 1;
      final totalPages = data?.totalPages ?? 1;

      state = state.copyWith(
        isLoading: false,
        items: list,
        total: data?.total ?? list.length,
        pageNo: currentPage,
        totalPages: totalPages,
        hasNextPage: currentPage < totalPages,
        parsedQuery: data?.parsedQuery,
        facets: data?.facets,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadMore || !state.hasNextPage) return;
    final nextPage = state.pageNo + 1;
    state = state.copyWith(isLoadMore: true, error: null);

    try {
      final service = ref.read(authServiceProvider);
      final res = await service.smartSearch(
        SmartSearchBodyModel(
          search: state.search,
          pageNo: nextPage,
          limit: state.limit,
          brand: state.brand,
          lensType: state.lensType,
          coating: state.coating,
          base: state.base,
          index: state.index,
          minSph: state.minSph,
          maxSph: state.maxSph,
          axis: state.axis,
          sortBy: state.sortBy,
        ),
      );

      final data = res.data;
      final newList = data?.list ?? const [];
      final currentPage = data?.pageNo ?? nextPage;
      final totalPages = data?.totalPages ?? state.totalPages;

      state = state.copyWith(
        isLoadMore: false,
        items: [...state.items, ...newList],
        total: data?.total ?? state.total,
        pageNo: currentPage,
        totalPages: totalPages,
        hasNextPage: currentPage < totalPages,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadMore: false,
        error: e.toString(),
      );
    }
  }

  void clear() {
    state = const SmartSearchState();
  }
}

final smartSearchProvider = StateNotifierProvider.autoDispose<SmartSearchNotifier, SmartSearchState>((ref) {
  return SmartSearchNotifier(ref);
});
