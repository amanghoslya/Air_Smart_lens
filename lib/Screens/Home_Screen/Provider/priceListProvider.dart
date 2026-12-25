import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/priceListResModel.dart';

class PriceListState {
  final bool isLoading;
  final bool isLoadMore;
  final List<PriceListFacet> brands;
  final List<PriceListFacet> lensTypes;
  final List<PriceListItem> items;
  final int total;
  final int page;
  final int totalPages;
  final int limit;
  final bool hasNextPage;
  final int onRequestCount;
  final String brand;
  final String lensType;
  final String search;
  final String? error;

  const PriceListState({
    this.isLoading = false,
    this.isLoadMore = false,
    this.brands = const [],
    this.lensTypes = const [],
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.totalPages = 1,
    this.limit = 100,
    this.hasNextPage = false,
    this.onRequestCount = 0,
    this.brand = '',
    this.lensType = '',
    this.search = '',
    this.error,
  });

  PriceListState copyWith({
    bool? isLoading,
    bool? isLoadMore,
    List<PriceListFacet>? brands,
    List<PriceListFacet>? lensTypes,
    List<PriceListItem>? items,
    int? total,
    int? page,
    int? totalPages,
    int? limit,
    bool? hasNextPage,
    int? onRequestCount,
    String? brand,
    String? lensType,
    String? search,
    String? error,
  }) {
    return PriceListState(
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      brands: brands ?? this.brands,
      lensTypes: lensTypes ?? this.lensTypes,
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      onRequestCount: onRequestCount ?? this.onRequestCount,
      brand: brand ?? this.brand,
      lensType: lensType ?? this.lensType,
      search: search ?? this.search,
      error: error,
    );
  }
}

class PriceListNotifier extends StateNotifier<PriceListState> {
  final Ref ref;

  PriceListNotifier(this.ref) : super(const PriceListState());

  Future<void> fetchPriceList({
    String? brand,
    String? lensType,
    String? search,
  }) async {
    state = state.copyWith(
      isLoading: true,
      isLoadMore: false,
      page: 1,
      brand: brand ?? state.brand,
      lensType: lensType ?? state.lensType,
      search: search ?? state.search,
      error: null,
    );

    try {
      final service = ref.read(authServiceProvider);
      final res = await service.getPriceList(
        brand: state.brand,
        lensType: state.lensType,
        search: state.search,
        page: 1,
        limit: state.limit,
      );

      final data = res.data;
      final list = data?.list ?? const [];
      final currentPage = data?.page ?? 1;
      final totalPages = data?.totalPages ?? 1;

      state = state.copyWith(
        isLoading: false,
        brands: data?.brands ?? state.brands,
        lensTypes: data?.lensTypes ?? state.lensTypes,
        items: list,
        total: data?.total ?? list.length,
        page: currentPage,
        totalPages: totalPages,
        hasNextPage: currentPage < totalPages,
        onRequestCount: data?.onRequestCount ?? 0,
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
    final nextPage = state.page + 1;
    state = state.copyWith(isLoadMore: true, error: null);

    try {
      final service = ref.read(authServiceProvider);
      final res = await service.getPriceList(
        brand: state.brand,
        lensType: state.lensType,
        search: state.search,
        page: nextPage,
        limit: state.limit,
      );

      final data = res.data;
      final newList = data?.list ?? const [];
      final currentPage = data?.page ?? nextPage;
      final totalPages = data?.totalPages ?? state.totalPages;

      state = state.copyWith(
        isLoadMore: false,
        items: [...state.items, ...newList],
        total: data?.total ?? state.total,
        page: currentPage,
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
}

final priceListProvider =
    StateNotifierProvider.autoDispose<PriceListNotifier, PriceListState>((ref) {
  return PriceListNotifier(ref);
});
