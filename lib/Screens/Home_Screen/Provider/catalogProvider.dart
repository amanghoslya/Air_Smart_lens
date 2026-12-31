// import 'dart:async';

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:air_smart_lens/core/AuthService/AuthService.dart';
// import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart';
// import 'package:air_smart_lens/core/Network/paged_list.dart' show kPageSize;

// class CatalogState {
//   final bool isLoading;
//   final bool isLoadMore;
//   final CatalogResModel? data;
//   final List<BrandElement> lensTypes;
//   final List<ListElement> products;
//   final int pageNo;
//   final int limit;
//   final bool hasNextPage;
//   final String? error;

//   const CatalogState({
//     this.isLoading = false,
//     this.isLoadMore = false,
//     this.data,
//     this.lensTypes = const [],
//     this.products = const [],
//     this.pageNo = 1,
//     this.limit = 10,
//     this.hasNextPage = true,
//     this.error,
//   });

//   CatalogState copyWith({
//     bool? isLoading,
//     bool? isLoadMore,
//     CatalogResModel? data,
//     List<BrandElement>? lensTypes,
//     List<ListElement>? products,
//     int? pageNo,
//     int? limit,
//     bool? hasNextPage,
//     String? error,
//   }) {
//     return CatalogState(
//       isLoading: isLoading ?? this.isLoading,
//       isLoadMore: isLoadMore ?? this.isLoadMore,
//       data: data ?? this.data,
//       lensTypes: lensTypes ?? this.lensTypes,
//       products: products ?? this.products,
//       pageNo: pageNo ?? this.pageNo,
//       limit: limit ?? this.limit,
//       hasNextPage: hasNextPage ?? this.hasNextPage,
//       error: error,
//     );
//   }
// }

// class CatalogNotifier extends StateNotifier<CatalogState> {
//   final Ref ref;

//   CatalogNotifier(this.ref) : super(const CatalogState(isLoading: true)) {
//     getCatalogData();
//   }

//   /// Default Catalog API (first page or refresh)
//   Future<void> getCatalogData({bool isRefresh = false}) async {
//     if (!isRefresh && state.lensTypes.isNotEmpty) {
//       if (state.isLoading) state = state.copyWith(isLoading: false);
//       return;
//     }

//     state = state.copyWith(isLoading: true, error: null);

//     try {
//       final service = ref.read(authServiceProvider);

//       final response = await service.catalogData(
//         pageNo: 1,
//         limit: state.limit,
//         brand: '',
//         index: '',
//         lensType: '',
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );

//       final lensTypes = response.data?.facets?.lensTypes ?? [];
//       final products = response.data?.list ?? [];
//       final hasNext = response.data?.hasNextPage ?? (products.length >= state.limit);

//       state = state.copyWith(
//         isLoading: false,
//         data: response,
//         lensTypes: lensTypes,
//         products: products,
//         pageNo: 1,
//         hasNextPage: hasNext,
//       );
//     } catch (e) {
//       state = state.copyWith(
//         isLoading: false,
//         error: e.toString(),
//       );
//     }
//   }

//   /// Pagination: load next page on scroll
//   Future<void> loadMoreCatalogData() async {
//     if (state.isLoading || state.isLoadMore || !state.hasNextPage) return;

//     state = state.copyWith(isLoadMore: true);

//     try {
//       final service = ref.read(authServiceProvider);
//       final nextPage = state.pageNo + 1;

//       final response = await service.catalogData(
//         pageNo: nextPage,
//         limit: state.limit,
//         brand: '',
//         index: '',
//         lensType: '',
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );

//       final newLensTypes = response.data?.facets?.lensTypes ?? [];
//       final newProducts = response.data?.list ?? [];

//       // Merge lens types without duplicates by name
//       final mergedLensTypes = List<BrandElement>.from(state.lensTypes);
//       for (final item in newLensTypes) {
//         final idx = mergedLensTypes.indexWhere(
//           (e) => (e.name ?? '').trim().toLowerCase() == (item.name ?? '').trim().toLowerCase(),
//         );
//         if (idx != -1) {
//           mergedLensTypes[idx] = item;
//         } else {
//           mergedLensTypes.add(item);
//         }
//       }

//       final mergedProducts = [...state.products, ...newProducts];
//       final hasNext = response.data?.hasNextPage ?? (newProducts.length >= state.limit);

//       state = state.copyWith(
//         isLoadMore: false,
//         data: response,
//         lensTypes: mergedLensTypes,
//         products: mergedProducts,
//         pageNo: nextPage,
//         hasNextPage: hasNext,
//       );
//     } catch (e) {
//       state = state.copyWith(isLoadMore: false);
//     }
//   }

//   /// Filter Catalog API
//   Future<void> filterCatalogData(CatalogeBodyModel body) async {
//     state = state.copyWith(isLoading: true, error: null);

//     try {
//       final service = ref.read(authServiceProvider);

//       final response = await service.catalogData(body: body);

//       final lensTypes = response.data?.facets?.lensTypes ?? [];
//       final products = response.data?.list ?? [];
//       final hasNext = response.data?.hasNextPage ?? (products.length >= (body.limit ?? state.limit));

//       state = state.copyWith(
//         isLoading: false,
//         data: response,
//         lensTypes: lensTypes,
//         products: products,
//         pageNo: body.pageNo ?? 1,
//         hasNextPage: hasNext,
//       );
//     } catch (e) {
//       state = state.copyWith(
//         isLoading: false,
//         error: e.toString(),
//       );
//     }
//   }

//   /// Clear Catalog Data
//   void clearCatalogData() {
//     state = const CatalogState();
//   }
// }

// /// Catalog StateNotifier Provider
// final catalogProvider = StateNotifierProvider<CatalogNotifier, CatalogState>((ref) {
//   return CatalogNotifier(ref);
// });

// /// Resolves the app's LensType key ('SV', 'KT', 'PROG') to the exact `lens_type`
// /// string returned by the backend catalog facets.
// String resolveApiLensType(String appLensType, List<BrandElement> apiLensTypes) {
//   for (final item in apiLensTypes) {
//     final name = item.name?.trim() ?? '';
//     if (name.isEmpty) continue;
//     final clean = name.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
//     if (appLensType == 'SV' && (clean.contains('single') || clean == 'sv')) return name;
//     if (appLensType == 'KT' && (clean.contains('kt') || clean.contains('bifocal'))) return name;
//     if (appLensType == 'PROG' && clean.contains('prog')) return name;
//     if (name.toLowerCase() == appLensType.trim().toLowerCase()) return name;
//   }
//   return appLensType;
// }

// /// Resolves the app's brand key or display name to the exact `brand` string
// /// returned by the backend catalog facets.
// String resolveApiBrand(String appBrandKey, String? brandName, List<BrandElement> apiBrands) {
//   String clean(String s) => s.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
//   final candidates = <String>[
//     if (brandName != null && brandName.trim().isNotEmpty) brandName.trim(),
//     appBrandKey.trim(),
//   ];
//   for (final cand in candidates) {
//     final cClean = clean(cand);
//     if (cClean.isEmpty) continue;
//     for (final item in apiBrands) {
//       final name = item.name?.trim() ?? '';
//       if (name.isEmpty) continue;
//       if (name.toLowerCase() == cand.toLowerCase() || clean(name) == cClean) {
//         return name;
//       }
//     }
//   }
//   if (brandName != null && brandName.trim().isNotEmpty) return brandName.trim();
//   return appBrandKey.trim();
// }

// /// Query key for live API filtering on Brand screen (All / SV / KT / PROG).
// typedef BrandCatalogQuery = ({String brandKey, String brandName, String appLensType});

// /// Query key for live API filtering on Lens Options & Results screens.
// typedef LensFilterQuery = ({String appLensType, String indicesKey, String coatingsKey});

// String buildFilterKey(Set<String> values) {
//   if (values.isEmpty) return '';
//   final sorted = values.toList()..sort();
//   return sorted.join('|');
// }

// String resolveApiCoatingKey(CoatingElement item) {
//   final raw = (item.code?.trim().isNotEmpty == true ? item.code! : (item.name ?? '')).split('(').first.trim().toUpperCase();
//   if (raw.isEmpty || raw == 'NONE' || raw == 'HARD COATING') return 'HC';
//   if (raw.startsWith('OPAL')) return 'OPAL';
//   if (raw.startsWith('SHINE')) return 'SHINE';
//   return raw;
// }

// String _resolveApiCoatingValue(String coatKey, CatalogResModel? baseRes) {
//   final facets = baseRes?.data?.facets?.coatings ?? const <CoatingElement>[];
//   final products = baseRes?.data?.list ?? const <ListElement>[];

//   for (final c in facets) {
//     if (resolveApiCoatingKey(c) != coatKey) continue;
//     final cCode = (c.code ?? '').trim();
//     final cName = (c.name ?? '').trim();
//     for (final p in products) {
//       final pCoat = (p.coating ?? '').trim();
//       if (pCoat.isEmpty) continue;
//       if (cCode.isNotEmpty && pCoat.toLowerCase() == cCode.toLowerCase()) return pCoat;
//       if (cName.isNotEmpty && pCoat.toLowerCase() == cName.toLowerCase()) return pCoat;
//     }
//   }

//   for (final p in products) {
//     final pCoat = (p.coating ?? '').trim();
//     if (pCoat.isEmpty) continue;
//     if (resolveApiCoatingKey(CoatingElement(name: pCoat, code: pCoat)) == coatKey) {
//       return pCoat;
//     }
//   }

//   for (final c in facets) {
//     if (resolveApiCoatingKey(c) != coatKey) continue;
//     if (c.code?.trim().isNotEmpty == true) return c.code!.trim();
//     if (c.name?.trim().isNotEmpty == true) return c.name!.trim();
//   }

//   return coatKey;
// }

// Future<CatalogResModel> _fetchAllCatalogPages(
//   AuthService service, {
//   String brand = '',
//   required String lensType,
//   dynamic index = '',
//   String coating = '',
// }) async {
//   final first = await service.catalogData(
//     pageNo: 1,
//     limit: 20,
//     brand: brand,
//     index: index,
//     lensType: lensType,
//     base: '',
//     coating: coating,
//     search: '',
//     sortBy: '',
//   );

//   final firstData = first.data;
//   if (firstData == null) return first;

//   final allItems = List<ListElement>.from(firstData.list ?? const <ListElement>[]);
//   final totalPages = firstData.totalPages ?? 1;
//   var hasNext = firstData.hasNextPage ?? (firstData.total != null && allItems.length < firstData.total!);
//   var page = 1;

//   while (hasNext && page < totalPages && page < 10) {
//     page++;
//     final next = await service.catalogData(
//       pageNo: page,
//       limit: 20,
//       brand: brand,
//       index: index,
//       lensType: lensType,
//       base: '',
//       coating: coating,
//       search: '',
//       sortBy: '',
//     );
//     final nextItems = next.data?.list ?? const <ListElement>[];
//     if (nextItems.isEmpty) break;
//     allItems.addAll(nextItems);
//     hasNext = next.data?.hasNextPage ?? false;
//   }

//   return CatalogResModel(
//     message: first.message,
//     code: first.code,
//     error: first.error,
//     data: Data(
//       total: firstData.total ?? allItems.length,
//       totalPages: firstData.totalPages,
//       pageNo: page,
//       limit: firstData.limit,
//       hasNextPage: hasNext,
//       hasPrevPage: firstData.hasPrevPage,
//       tabCounts: firstData.tabCounts,
//       facets: firstData.facets,
//       list: allItems,
//     ),
//   );
// }

// /// Fetches catalog facets (lens indices & coatings) and all products filtered by the selected lens type.
// final lensOptionsProvider = FutureProvider.autoDispose.family<CatalogResModel, String>((ref, appLensType) async {
//   final service = ref.read(authServiceProvider);

//   var lensTypes = ref.read(catalogProvider).lensTypes;
//   if (lensTypes.isEmpty) {
//     // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
//     await Future<void>.value();
//     await ref.read(catalogProvider.notifier).getCatalogData();
//     lensTypes = ref.read(catalogProvider).lensTypes;
//   }

//   final apiLensType = resolveApiLensType(appLensType, lensTypes);
//   return await _fetchAllCatalogPages(service, lensType: apiLensType);
// });

// /// Fetches live catalog products for Bulk ordering (`appLensType` is 'SV', 'KT', 'PROG', or ''
// /// for all lens types). Kept alive for 5 minutes so switching tabs or returning stays fast.
// /// Bulk screen's lenses for one lens type, loaded [kPageSize] (10) at a time.
// /// The next page loads when the user scrolls near the end.
// class BulkCatalogNotifier extends AutoDisposeFamilyAsyncNotifier<BrandCatalogPage, String> {
//   String _apiLensType = '';
//   int _gen = 0;

//   @override
//   Future<BrandCatalogPage> build(String appLensType) async {
//     final gen = ++_gen;
//     final link = ref.keepAlive();
//     Timer? timer;
//     ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
//     ref.onResume(() => timer?.cancel());
//     ref.onDispose(() => timer?.cancel());

//     final service = ref.read(authServiceProvider);
//     var lensTypes = ref.read(catalogProvider).lensTypes;
//     if (lensTypes.isEmpty) {
//       await Future<void>.value();
//       await ref.read(catalogProvider.notifier).getCatalogData();
//       lensTypes = ref.read(catalogProvider).lensTypes;
//     }

//     _apiLensType = appLensType.isEmpty ? '' : resolveApiLensType(appLensType, lensTypes);
//     final res = await service.catalogData(
//       pageNo: 1,
//       limit: kPageSize,
//       brand: '',
//       index: '',
//       lensType: _apiLensType,
//       base: '',
//       coating: '',
//       search: '',
//       sortBy: '',
//     );
//     if (gen != _gen) return const BrandCatalogPage();
//     final d = res.data;
//     final items = d?.list ?? const <ListElement>[];
//     final hasNext = d?.hasNextPage ?? (d?.totalPages != null ? 1 < d!.totalPages! : items.length >= kPageSize);
//     return BrandCatalogPage(
//       items: items,
//       total: d?.total,
//       tabCounts: d?.tabCounts,
//       pageNo: 1,
//       hasNextPage: hasNext,
//       isLoadMore: false,
//     );
//   }

//   Future<void> loadMore() async {
//     final cur = state.valueOrNull;
//     if (cur == null || !cur.hasNextPage || cur.isLoadMore) return;
//     final gen = _gen;
//     state = AsyncData(cur.copyWith(isLoadMore: true));
//     try {
//       final service = ref.read(authServiceProvider);
//       final nextPage = cur.pageNo + 1;
//       final res = await service.catalogData(
//         pageNo: nextPage,
//         limit: kPageSize,
//         brand: '',
//         index: '',
//         lensType: _apiLensType,
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );
//       if (gen != _gen) return;
//       final d = res.data;
//       final got = d?.list ?? const <ListElement>[];
//       final seen = {for (final it in cur.items) if (it.id != null) it.id!};
//       final merged = [
//         ...cur.items,
//         for (final it in got)
//           if (it.id == null || seen.add(it.id!)) it,
//       ];
//       final hasNext = got.isNotEmpty &&
//           (d?.hasNextPage ?? (d?.totalPages != null ? nextPage < d!.totalPages! : got.length >= kPageSize));
//       state = AsyncData(cur.copyWith(
//         items: merged,
//         pageNo: nextPage,
//         hasNextPage: hasNext,
//         isLoadMore: false,
//       ));
//     } catch (_) {
//       if (gen != _gen) return;
//       state = AsyncData(cur.copyWith(isLoadMore: false));
//     }
//   }
// }

// final bulkCatalogProvider =
//     AsyncNotifierProvider.autoDispose.family<BulkCatalogNotifier, BrandCatalogPage, String>(BulkCatalogNotifier.new);

// /// Lenses per page on the Brand screen; the next page loads when the list is scrolled to its end.
// const brandCatalogPageSize = 10;

// /// The Brand screen's lenses for one query: the pages loaded so far.
// class BrandCatalogPage {
//   final List<ListElement> items;
//   final int? total;
//   final TabCounts? tabCounts;
//   final int pageNo;
//   final bool hasNextPage;
//   final bool isLoadMore;

//   const BrandCatalogPage({
//     this.items = const [],
//     this.total,
//     this.tabCounts,
//     this.pageNo = 1,
//     this.hasNextPage = false,
//     this.isLoadMore = false,
//   });

//   BrandCatalogPage copyWith({List<ListElement>? items, int? pageNo, bool? hasNextPage, bool? isLoadMore}) => BrandCatalogPage(
//         items: items ?? this.items,
//         total: total,
//         tabCounts: tabCounts,
//         pageNo: pageNo ?? this.pageNo,
//         hasNextPage: hasNextPage ?? this.hasNextPage,
//         isLoadMore: isLoadMore ?? this.isLoadMore,
//       );
// }

// /// Live catalog lenses for one brand, optionally of one lens type ('All', 'SV', 'KT', 'PROG'),
// /// [brandCatalogPageSize] at a time: [build] loads page 1, [loadMore] the next page.
// class BrandCatalogNotifier extends AutoDisposeFamilyAsyncNotifier<BrandCatalogPage, BrandCatalogQuery> {
//   String _brand = '';
//   String _lensType = '';

//   /// Bumped on every build and dispose, so a page that arrives for an older build is dropped.
//   int _gen = 0;

//   @override
//   Future<BrandCatalogPage> build(BrandCatalogQuery query) async {
//     _gen++;
//     ref.onDispose(() => _gen++);
//     final service = ref.read(authServiceProvider);

//     final facets = await _catalogFacets(service, ref.read(catalogProvider).data);
//     final apiBrands = facets?.brands ?? const <BrandElement>[];
//     final apiLensTypes = facets?.lensTypes ?? const <BrandElement>[];
//     _brand = resolveApiBrand(query.brandKey, query.brandName, apiBrands);
//     _lensType = (query.appLensType == 'All' || query.appLensType.isEmpty) ? '' : resolveApiLensType(query.appLensType, apiLensTypes);

//     final res = await _fetch(service, 1);
//     final d = res.data;
//     final items = d?.list ?? const <ListElement>[];
//     return BrandCatalogPage(
//       items: items,
//       total: d?.total,
//       tabCounts: d?.tabCounts,
//       pageNo: 1,
//       hasNextPage: _hasNext(d, 1, items.length),
//     );
//   }

//   Future<CatalogResModel> _fetch(AuthService service, int pageNo) => service.catalogData(
//         pageNo: pageNo,
//         limit: brandCatalogPageSize,
//         brand: _brand,
//         index: '',
//         lensType: _lensType,
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );

//   static bool _hasNext(Data? d, int pageNo, int got) {
//     if (got == 0) return false;
//     if (d?.hasNextPage != null) return d!.hasNextPage!;
//     if (d?.totalPages != null) return pageNo < d!.totalPages!;
//     return got >= brandCatalogPageSize;
//   }

//   /// Loads the next page and adds its lenses to the list. Does nothing while a page is loading
//   /// or when there are no more pages; a failed page is tried again on the next scroll.
//   Future<void> loadMore() async {
//     final cur = state.valueOrNull;
//     if (cur == null || state.isLoading || cur.isLoadMore || !cur.hasNextPage) return;
//     final gen = _gen;
//     state = AsyncData(cur.copyWith(isLoadMore: true));
//     final next = cur.pageNo + 1;
//     try {
//       final res = await _fetch(ref.read(authServiceProvider), next);
//       if (gen != _gen) return;
//       final got = res.data?.list ?? const <ListElement>[];
//       String key(ListElement e) => e.id?.trim().isNotEmpty == true ? e.id!.trim() : '${e.productCode}|${e.coating}|${e.index}';
//       final seen = {for (final e in cur.items) key(e)};
//       state = AsyncData(cur.copyWith(
//         items: [
//           ...cur.items,
//           for (final e in got)
//             if (seen.add(key(e))) e
//         ],
//         pageNo: next,
//         hasNextPage: _hasNext(res.data, next, got.length),
//         isLoadMore: false,
//       ));
//     } catch (_) {
//       if (gen != _gen) return;
//       state = AsyncData(cur.copyWith(isLoadMore: false));
//     }
//   }
// }

// final brandCatalogProvider = AsyncNotifierProvider.autoDispose.family<BrandCatalogNotifier, BrandCatalogPage, BrandCatalogQuery>(BrandCatalogNotifier.new);

// /// The whole catalog's facets (brand names, lens types…): from the home screen's catalog when it is loaded,
// /// otherwise from a one-lens catalog call.
// Future<Facets?> _catalogFacets(AuthService service, CatalogResModel? loaded) async {
//   final res = loaded ??
//       await service.catalogData(
//         pageNo: 1,
//         limit: 1,
//         brand: '',
//         index: '',
//         lensType: '',
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );
//   return res.data?.facets;
// }

// /// The app's LensType key ('SV', 'KT', 'PROG') for a catalog `lens_type` such as 'Single Vision';
// /// null for a type the app has no key for, such as 'RX'.
// String? appLensTypeOfApi(String? apiLensType) {
//   final clean = (apiLensType ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
//   if (clean.contains('single') || clean == 'sv') return 'SV';
//   if (clean.contains('kt') || clean.contains('bifocal')) return 'KT';
//   if (clean.contains('prog')) return 'PROG';
//   return null;
// }

// /// One Brand page tab: [tab] is the app's LensType key, or the catalog's own name for a type the app has
// /// no key for ('RX'); [count] is how many of the brand's lenses the catalog has of that type.
// typedef BrandTypeCount = ({String tab, int count});

// /// How many lenses one brand has of each catalog lens type, for the Brand page tabs: the catalog's own `total`
// /// for the brand and that type, one call with limit 1 per type. (The catalog's `tabCounts` can't be used: its
// /// `prog` counts every lens that is not single vision, KT and RX included.) Types the brand has none of are left
// /// out; single vision, KT and progressive come first, then the rest in the catalog's order. Kept 5 minutes after
// /// the Brand page closes, so the tabs are there at once on the way back from a lens.
// final brandTypeCountsProvider = FutureProvider.autoDispose.family<List<BrandTypeCount>, ({String brandKey, String brandName})>((ref, q) async {
//   final link = ref.keepAlive();
//   Timer? timer;
//   ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
//   ref.onResume(() => timer?.cancel());
//   ref.onDispose(() => timer?.cancel());

//   final service = ref.read(authServiceProvider);
//   final facets = await _catalogFacets(service, ref.read(catalogProvider).data);
//   final brand = resolveApiBrand(q.brandKey, q.brandName, facets?.brands ?? const <BrandElement>[]);
//   final names = <String>{
//     for (final t in facets?.lensTypes ?? const <BrandElement>[])
//       if ((t.name ?? '').trim().isNotEmpty) t.name!.trim(),
//   }.toList();
//   final totals = await Future.wait([
//     for (final n in names)
//       service
//           .catalogData(pageNo: 1, limit: 1, brand: brand, index: '', lensType: n, base: '', coating: '', search: '', sortBy: '')
//           .then((r) => r.data?.total ?? 0),
//   ]);

//   final byTab = <String, int>{};
//   for (var i = 0; i < names.length; i++) {
//     if (totals[i] <= 0) continue;
//     final tab = appLensTypeOfApi(names[i]) ?? names[i];
//     byTab[tab] = (byTab[tab] ?? 0) + totals[i];
//   }
//   const appOrder = ['SV', 'KT', 'PROG'];
//   return [
//     for (final t in appOrder)
//       if (byTab.containsKey(t)) (tab: t, count: byTab[t]!),
//     for (final e in byTab.entries)
//       if (!appOrder.contains(e.key)) (tab: e.key, count: e.value),
//   ];
// });

// /// The parcel results list's lenses: the catalog pages loaded so far, before the power filter.
// class LensResultsPage {
//   final List<ListElement> items;

//   /// How many lenses the catalog holds for this query (its `total`); null when several index and
//   /// coating combinations are paged, as their totals are not known up front.
//   final int? total;
//   final bool hasMore;
//   final bool loadingMore;

//   const LensResultsPage({this.items = const [], this.total, this.hasMore = false, this.loadingMore = false});

//   LensResultsPage copyWith({List<ListElement>? items, bool? hasMore, bool? loadingMore}) => LensResultsPage(
//         items: items ?? this.items,
//         total: total,
//         hasMore: hasMore ?? this.hasMore,
//         loadingMore: loadingMore ?? this.loadingMore,
//       );
// }

// /// One catalog call the results list pages through: the lens type with at most one index and one coating.
// typedef _CatalogSource = ({String lensType, dynamic index, String coating});

// /// The lenses for the parcel results list (after Continue on the power screen), [kPageSize] at a
// /// time: [build] loads page 1, [loadMore] the next page, as the list is scrolled.
// /// With several ticked indices or coatings it pages through each combination in turn.
// class LensResultsNotifier extends AutoDisposeFamilyAsyncNotifier<LensResultsPage, LensFilterQuery> {
//   List<_CatalogSource> _sources = const [];

//   /// The source being paged, and the last page loaded from it.
//   int _src = 0;
//   int _page = 0;
//   final Set<String> _seen = {};

//   /// Bumped on every build and dispose, so a page that arrives for an older build is dropped.
//   int _gen = 0;

//   @override
//   Future<LensResultsPage> build(LensFilterQuery query) async {
//     final gen = ++_gen;
//     ref.onDispose(() => _gen++);
//     _keepWhileAway();
//     final service = ref.read(authServiceProvider);

//     var lensTypes = ref.read(catalogProvider).lensTypes;
//     if (lensTypes.isEmpty) {
//       // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
//       await Future<void>.value();
//       await ref.read(catalogProvider.notifier).getCatalogData();
//       lensTypes = ref.read(catalogProvider).lensTypes;
//     }
//     final apiLensType = resolveApiLensType(query.appLensType, lensTypes);

//     final selectedIndices = query.indicesKey.isEmpty ? <String>[] : query.indicesKey.split('|').where((e) => e.trim().isNotEmpty).toList();
//     final selectedCoatings = query.coatingsKey.isEmpty ? <String>[] : query.coatingsKey.split('|').where((e) => e.trim().isNotEmpty).toList();

//     // A ticked coating is sent as the catalog names it: read the names from this type's facets.
//     CatalogResModel? facetsRes;
//     if (selectedCoatings.isNotEmpty) {
//       facetsRes = await service.catalogData(
//         pageNo: 1,
//         limit: 1,
//         brand: '',
//         index: '',
//         lensType: apiLensType,
//         base: '',
//         coating: '',
//         search: '',
//         sortBy: '',
//       );
//     }

//     final indexParams = selectedIndices.isEmpty ? <dynamic>[''] : selectedIndices.map<dynamic>((v) => double.tryParse(v) ?? v).toList();
//     final coatingParams = selectedCoatings.isEmpty ? <String>[''] : selectedCoatings.map((k) => _resolveApiCoatingValue(k, facetsRes)).toList();

//     final res = await _fetch(service, (lensType: apiLensType, index: indexParams.first, coating: coatingParams.first), 1);
//     if (gen != _gen) return const LensResultsPage();
//     _sources = [
//       for (final idx in indexParams)
//         for (final coat in coatingParams) (lensType: apiLensType, index: idx, coating: coat),
//     ];
//     _src = 0;
//     _page = 0;
//     _seen.clear();
//     final items = _apply(res);
//     return LensResultsPage(items: items, total: _sources.length == 1 ? res.data?.total : null, hasMore: _src < _sources.length);
//   }

//   /// Opening a lens's product page closes the list; keep the pages loaded so far for a few minutes,
//   /// so Back shows the same lenses at the same place instead of starting again from page 1.
//   void _keepWhileAway() {
//     final link = ref.keepAlive();
//     Timer? timer;
//     ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
//     ref.onResume(() => timer?.cancel());
//     ref.onDispose(() => timer?.cancel());
//   }

//   Future<CatalogResModel> _fetch(AuthService service, _CatalogSource src, int pageNo) => service.catalogData(
//         pageNo: pageNo,
//         limit: kPageSize,
//         brand: '',
//         index: src.index,
//         lensType: src.lensType,
//         base: '',
//         coating: src.coating,
//         search: '',
//         sortBy: '',
//       );

//   static String _key(ListElement e) =>
//       e.id?.trim().isNotEmpty == true ? e.id!.trim() : '${e.brand}|${e.productName}|${e.coating}|${e.index}|${e.rangeLabel}|${e.productCode}';

//   /// Takes in the page just loaded from the current source: moves on to the next source when this
//   /// one has no more pages, and returns the lenses not seen before.
//   List<ListElement> _apply(CatalogResModel res) {
//     final page = _page + 1;
//     final got = res.data?.list ?? const <ListElement>[];
//     final d = res.data;
//     final more = got.isNotEmpty && (d?.hasNextPage ?? (d?.totalPages != null ? page < d!.totalPages! : got.length >= kPageSize));
//     if (more) {
//       _page = page;
//     } else {
//       _src++;
//       _page = 0;
//     }
//     return [
//       for (final e in got)
//         if (_seen.add(_key(e))) e,
//     ];
//   }

//   /// Loads the next page and adds its lenses. Does nothing while a page is loading or when there
//   /// are no more pages; a page that fails is asked for again on the next scroll.
//   Future<void> loadMore() async {
//     final cur = state.valueOrNull;
//     if (cur == null || state.isLoading || cur.loadingMore || !cur.hasMore || _src >= _sources.length) return;
//     final gen = _gen;
//     state = AsyncData(cur.copyWith(loadingMore: true));
//     try {
//       final res = await _fetch(ref.read(authServiceProvider), _sources[_src], _page + 1);
//       if (gen != _gen) return;
//       final add = _apply(res);
//       state = AsyncData(cur.copyWith(items: [...cur.items, ...add], hasMore: _src < _sources.length, loadingMore: false));
//     } catch (_) {
//       if (gen != _gen) return;
//       state = AsyncData(cur.copyWith(loadingMore: false));
//     }
//   }
// }

// /// The parcel results list (lens type plus ticked indices and coatings), loaded page by page on scroll.
// final lensResultsProvider = AsyncNotifierProvider.autoDispose.family<LensResultsNotifier, LensResultsPage, LensFilterQuery>(LensResultsNotifier.new);

// /// Fetches live filtered catalog data from API whenever lens type, lens index, or coating changes
// /// (or when the user taps the Show lenses button).
// final filteredLensCatalogProvider = FutureProvider.autoDispose.family<CatalogResModel, LensFilterQuery>((ref, query) async {
//   final service = ref.read(authServiceProvider);

//   var lensTypes = ref.read(catalogProvider).lensTypes;
//   if (lensTypes.isEmpty) {
//     // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
//     await Future<void>.value();
//     await ref.read(catalogProvider.notifier).getCatalogData();
//     lensTypes = ref.read(catalogProvider).lensTypes;
//   }

//   final apiLensType = resolveApiLensType(query.appLensType, lensTypes);

//   final selectedIndices = query.indicesKey.isEmpty ? <String>[] : query.indicesKey.split('|').where((e) => e.trim().isNotEmpty).toList();
//   final selectedCoatings = query.coatingsKey.isEmpty ? <String>[] : query.coatingsKey.split('|').where((e) => e.trim().isNotEmpty).toList();

//   if (selectedIndices.isEmpty && selectedCoatings.isEmpty) {
//     return await _fetchAllCatalogPages(service, lensType: apiLensType);
//   }

//   final baseRes = ref.read(lensOptionsProvider(query.appLensType)).valueOrNull;

//   final indexParams = selectedIndices.isEmpty ? <dynamic>[''] : selectedIndices.map<dynamic>((v) => double.tryParse(v) ?? v).toList();
//   final coatingParams = selectedCoatings.isEmpty ? <String>[''] : selectedCoatings.map((k) => _resolveApiCoatingValue(k, baseRes)).toList();

//   if (indexParams.length == 1 && coatingParams.length == 1) {
//     return await _fetchAllCatalogPages(
//       service,
//       lensType: apiLensType,
//       index: indexParams.first,
//       coating: coatingParams.first,
//     );
//   }

//   final futures = <Future<CatalogResModel>>[];
//   for (final idx in indexParams) {
//     for (final coat in coatingParams) {
//       futures.add(
//         _fetchAllCatalogPages(
//           service,
//           lensType: apiLensType,
//           index: idx,
//           coating: coat,
//         ),
//       );
//     }
//   }
//   final responses = await Future.wait(futures);
//   final seenIds = <String>{};
//   final merged = <ListElement>[];
//   for (final r in responses) {
//     for (final item in r.data?.list ?? const <ListElement>[]) {
//       final key = (item.id?.trim().isNotEmpty == true)
//           ? item.id!.trim()
//           : '${item.brand}|${item.productName}|${item.coating}|${item.index}|${item.rangeLabel}|${item.productCode}';
//       if (seenIds.add(key)) {
//         merged.add(item);
//       }
//     }
//   }

//   final first = responses.first;
//   return CatalogResModel(
//     message: first.message,
//     code: first.code,
//     error: first.error,
//     data: Data(
//       total: merged.length,
//       totalPages: 1,
//       pageNo: 1,
//       limit: merged.length,
//       hasNextPage: false,
//       hasPrevPage: false,
//       tabCounts: first.data?.tabCounts,
//       facets: first.data?.facets,
//       list: merged,
//     ),
//   );
// });

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/catalogBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart' show kPageSize;

class CatalogState {
  final bool isLoading;
  final bool isLoadMore;
  final CatalogResModel? data;
  final List<BrandElement> lensTypes;
  final List<ListElement> products;
  final int pageNo;
  final int limit;
  final bool hasNextPage;
  final String? error;

  const CatalogState({
    this.isLoading = false,
    this.isLoadMore = false,
    this.data,
    this.lensTypes = const [],
    this.products = const [],
    this.pageNo = 1,
    this.limit = 10,
    this.hasNextPage = true,
    this.error,
  });

  CatalogState copyWith({
    bool? isLoading,
    bool? isLoadMore,
    CatalogResModel? data,
    List<BrandElement>? lensTypes,
    List<ListElement>? products,
    int? pageNo,
    int? limit,
    bool? hasNextPage,
    String? error,
  }) {
    return CatalogState(
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      data: data ?? this.data,
      lensTypes: lensTypes ?? this.lensTypes,
      products: products ?? this.products,
      pageNo: pageNo ?? this.pageNo,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      error: error,
    );
  }
}

class CatalogNotifier extends StateNotifier<CatalogState> {
  final Ref ref;

  CatalogNotifier(this.ref) : super(const CatalogState(isLoading: true)) {
    getCatalogData();
  }

  /// Default Catalog API (first page or refresh)
  Future<void> getCatalogData({bool isRefresh = false}) async {
    if (!isRefresh && state.lensTypes.isNotEmpty) {
      if (state.isLoading) state = state.copyWith(isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(authServiceProvider);

      final response = await service.catalogData(
        pageNo: 1,
        limit: state.limit,
        brand: '',
        index: '',
        lensType: '',
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );

      final lensTypes = response.data?.facets?.lensTypes ?? [];
      final products = response.data?.list ?? [];
      final hasNext = response.data?.hasNextPage ?? (products.length >= state.limit);

      state = state.copyWith(
        isLoading: false,
        data: response,
        lensTypes: lensTypes,
        products: products,
        pageNo: 1,
        hasNextPage: hasNext,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Pagination: load next page on scroll
  Future<void> loadMoreCatalogData() async {
    if (state.isLoading || state.isLoadMore || !state.hasNextPage) return;

    state = state.copyWith(isLoadMore: true);

    try {
      final service = ref.read(authServiceProvider);
      final nextPage = state.pageNo + 1;

      final response = await service.catalogData(
        pageNo: nextPage,
        limit: state.limit,
        brand: '',
        index: '',
        lensType: '',
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );

      final newLensTypes = response.data?.facets?.lensTypes ?? [];
      final newProducts = response.data?.list ?? [];

      // Merge lens types without duplicates by name
      final mergedLensTypes = List<BrandElement>.from(state.lensTypes);
      for (final item in newLensTypes) {
        final idx = mergedLensTypes.indexWhere(
          (e) => (e.name ?? '').trim().toLowerCase() == (item.name ?? '').trim().toLowerCase(),
        );
        if (idx != -1) {
          mergedLensTypes[idx] = item;
        } else {
          mergedLensTypes.add(item);
        }
      }

      final mergedProducts = [...state.products, ...newProducts];
      final hasNext = response.data?.hasNextPage ?? (newProducts.length >= state.limit);

      state = state.copyWith(
        isLoadMore: false,
        data: response,
        lensTypes: mergedLensTypes,
        products: mergedProducts,
        pageNo: nextPage,
        hasNextPage: hasNext,
      );
    } catch (e) {
      state = state.copyWith(isLoadMore: false);
    }
  }

  /// Filter Catalog API
  Future<void> filterCatalogData(CatalogeBodyModel body) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(authServiceProvider);

      final response = await service.catalogData(body: body);

      final lensTypes = response.data?.facets?.lensTypes ?? [];
      final products = response.data?.list ?? [];
      final hasNext = response.data?.hasNextPage ?? (products.length >= (body.limit ?? state.limit));

      state = state.copyWith(
        isLoading: false,
        data: response,
        lensTypes: lensTypes,
        products: products,
        pageNo: body.pageNo ?? 1,
        hasNextPage: hasNext,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Clear Catalog Data
  void clearCatalogData() {
    state = const CatalogState();
  }
}

/// Catalog StateNotifier Provider
final catalogProvider = StateNotifierProvider<CatalogNotifier, CatalogState>((ref) {
  return CatalogNotifier(ref);
});

/// Resolves the app's LensType key ('SV', 'KT', 'PROG') to the exact `lens_type`
/// string returned by the backend catalog facets.
String resolveApiLensType(String appLensType, List<BrandElement> apiLensTypes) {
  for (final item in apiLensTypes) {
    final name = item.name?.trim() ?? '';
    if (name.isEmpty) continue;
    final clean = name.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    if (appLensType == 'SV' && (clean.contains('single') || clean == 'sv')) return name;
    if (appLensType == 'KT' && (clean.contains('kt') || clean.contains('bifocal'))) return name;
    if (appLensType == 'PROG' && clean.contains('prog')) return name;
    if (name.toLowerCase() == appLensType.trim().toLowerCase()) return name;
  }
  return appLensType;
}

/// Resolves the app's brand key or display name to the exact `brand` string
/// returned by the backend catalog facets.
String resolveApiBrand(String appBrandKey, String? brandName, List<BrandElement> apiBrands) {
  String clean(String s) => s.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  final candidates = <String>[
    if (brandName != null && brandName.trim().isNotEmpty) brandName.trim(),
    appBrandKey.trim(),
  ];
  for (final cand in candidates) {
    final cClean = clean(cand);
    if (cClean.isEmpty) continue;
    for (final item in apiBrands) {
      final name = item.name?.trim() ?? '';
      if (name.isEmpty) continue;
      if (name.toLowerCase() == cand.toLowerCase() || clean(name) == cClean) {
        return name;
      }
    }
  }
  if (brandName != null && brandName.trim().isNotEmpty) return brandName.trim();
  return appBrandKey.trim();
}

/// Query key for live API filtering on Brand screen (All / SV / KT / PROG).
typedef BrandCatalogQuery = ({String brandKey, String brandName, String appLensType});

/// Query key for live API filtering on Lens Options & Results screens.
typedef LensFilterQuery = ({String appLensType, String indicesKey, String coatingsKey});

String buildFilterKey(Set<String> values) {
  if (values.isEmpty) return '';
  final sorted = values.toList()..sort();
  return sorted.join('|');
}

String resolveApiCoatingKey(CoatingElement item) {
  final raw = (item.code?.trim().isNotEmpty == true ? item.code! : (item.name ?? '')).split('(').first.trim().toUpperCase();
  if (raw.isEmpty || raw == 'NONE' || raw == 'HARD COATING') return 'HC';
  if (raw.startsWith('OPAL')) return 'OPAL';
  if (raw.startsWith('SHINE')) return 'SHINE';
  return raw;
}

String _resolveApiCoatingValue(String coatKey, CatalogResModel? baseRes) {
  final facets = baseRes?.data?.facets?.coatings ?? const <CoatingElement>[];
  final products = baseRes?.data?.list ?? const <ListElement>[];

  for (final c in facets) {
    if (resolveApiCoatingKey(c) != coatKey) continue;
    final cCode = (c.code ?? '').trim();
    final cName = (c.name ?? '').trim();
    for (final p in products) {
      final pCoat = (p.coating ?? '').trim();
      if (pCoat.isEmpty) continue;
      if (cCode.isNotEmpty && pCoat.toLowerCase() == cCode.toLowerCase()) return pCoat;
      if (cName.isNotEmpty && pCoat.toLowerCase() == cName.toLowerCase()) return pCoat;
    }
  }

  for (final p in products) {
    final pCoat = (p.coating ?? '').trim();
    if (pCoat.isEmpty) continue;
    if (resolveApiCoatingKey(CoatingElement(name: pCoat, code: pCoat)) == coatKey) {
      return pCoat;
    }
  }

  for (final c in facets) {
    if (resolveApiCoatingKey(c) != coatKey) continue;
    if (c.code?.trim().isNotEmpty == true) return c.code!.trim();
    if (c.name?.trim().isNotEmpty == true) return c.name!.trim();
  }

  return coatKey;
}

Future<CatalogResModel> _fetchAllCatalogPages(
  AuthService service, {
  String brand = '',
  required String lensType,
  dynamic index = '',
  String coating = '',
}) async {
  final first = await service.catalogData(
    pageNo: 1,
    limit: 20,
    brand: brand,
    index: index,
    lensType: lensType,
    base: '',
    coating: coating,
    search: '',
    sortBy: '',
  );

  final firstData = first.data;
  if (firstData == null) return first;

  final allItems = List<ListElement>.from(firstData.list ?? const <ListElement>[]);
  final totalPages = firstData.totalPages ?? 1;
  var hasNext = firstData.hasNextPage ?? (firstData.total != null && allItems.length < firstData.total!);
  var page = 1;

  while (hasNext && page < totalPages && page < 10) {
    page++;
    final next = await service.catalogData(
      pageNo: page,
      limit: 20,
      brand: brand,
      index: index,
      lensType: lensType,
      base: '',
      coating: coating,
      search: '',
      sortBy: '',
    );
    final nextItems = next.data?.list ?? const <ListElement>[];
    if (nextItems.isEmpty) break;
    allItems.addAll(nextItems);
    hasNext = next.data?.hasNextPage ?? false;
  }

  return CatalogResModel(
    message: first.message,
    code: first.code,
    error: first.error,
    data: Data(
      total: firstData.total ?? allItems.length,
      totalPages: firstData.totalPages,
      pageNo: page,
      limit: firstData.limit,
      hasNextPage: hasNext,
      hasPrevPage: firstData.hasPrevPage,
      tabCounts: firstData.tabCounts,
      facets: firstData.facets,
      list: allItems,
    ),
  );
}

/// Fetches catalog facets (lens indices & coatings) and all products filtered by the selected lens type.
final lensOptionsProvider = FutureProvider.autoDispose.family<CatalogResModel, String>((ref, appLensType) async {
  final service = ref.read(authServiceProvider);

  var lensTypes = ref.read(catalogProvider).lensTypes;
  if (lensTypes.isEmpty) {
    // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
    await Future<void>.value();
    await ref.read(catalogProvider.notifier).getCatalogData();
    lensTypes = ref.read(catalogProvider).lensTypes;
  }

  final apiLensType = resolveApiLensType(appLensType, lensTypes);
  return await _fetchAllCatalogPages(service, lensType: apiLensType);
});

/// Fetches live catalog products for Bulk ordering (`appLensType` is 'SV', 'KT', 'PROG', or ''
/// for all lens types). Kept alive for 5 minutes so switching tabs or returning stays fast.
/// Bulk screen's lenses for one lens type, loaded [kPageSize] (10) at a time.
/// The next page loads when the user scrolls near the end.
class BulkCatalogNotifier extends AutoDisposeFamilyAsyncNotifier<BrandCatalogPage, String> {
  String _apiLensType = '';
  int _gen = 0;

  @override
  Future<BrandCatalogPage> build(String appLensType) async {
    final gen = ++_gen;
    final link = ref.keepAlive();
    Timer? timer;
    ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
    ref.onResume(() => timer?.cancel());
    ref.onDispose(() => timer?.cancel());

    final service = ref.read(authServiceProvider);
    var lensTypes = ref.read(catalogProvider).lensTypes;
    if (lensTypes.isEmpty) {
      await Future<void>.value();
      await ref.read(catalogProvider.notifier).getCatalogData();
      lensTypes = ref.read(catalogProvider).lensTypes;
    }

    _apiLensType = appLensType.isEmpty ? '' : resolveApiLensType(appLensType, lensTypes);
    final res = await service.catalogData(
      pageNo: 1,
      limit: kPageSize,
      brand: '',
      index: '',
      lensType: _apiLensType,
      base: '',
      coating: '',
      search: '',
      sortBy: '',
    );
    if (gen != _gen) return const BrandCatalogPage();
    final d = res.data;
    final items = d?.list ?? const <ListElement>[];
    final hasNext = d?.hasNextPage ?? (d?.totalPages != null ? 1 < d!.totalPages! : items.length >= kPageSize);
    return BrandCatalogPage(
      items: items,
      total: d?.total,
      tabCounts: d?.tabCounts,
      pageNo: 1,
      hasNextPage: hasNext,
      isLoadMore: false,
    );
  }

  Future<void> loadMore() async {
    final cur = state.valueOrNull;
    if (cur == null || !cur.hasNextPage || cur.isLoadMore) return;
    final gen = _gen;
    state = AsyncData(cur.copyWith(isLoadMore: true));
    try {
      final service = ref.read(authServiceProvider);
      final nextPage = cur.pageNo + 1;
      final res = await service.catalogData(
        pageNo: nextPage,
        limit: kPageSize,
        brand: '',
        index: '',
        lensType: _apiLensType,
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );
      if (gen != _gen) return;
      final d = res.data;
      final got = d?.list ?? const <ListElement>[];
      final seen = {
        for (final it in cur.items)
          if (it.id != null) it.id!
      };
      final merged = [
        ...cur.items,
        for (final it in got)
          if (it.id == null || seen.add(it.id!)) it,
      ];
      final hasNext = got.isNotEmpty && (d?.hasNextPage ?? (d?.totalPages != null ? nextPage < d!.totalPages! : got.length >= kPageSize));
      state = AsyncData(cur.copyWith(
        items: merged,
        pageNo: nextPage,
        hasNextPage: hasNext,
        isLoadMore: false,
      ));
    } catch (_) {
      if (gen != _gen) return;
      state = AsyncData(cur.copyWith(isLoadMore: false));
    }
  }
}

final bulkCatalogProvider = AsyncNotifierProvider.autoDispose.family<BulkCatalogNotifier, BrandCatalogPage, String>(BulkCatalogNotifier.new);

/// Lenses per page on the Brand screen; the next page loads when the list is scrolled to its end.
const brandCatalogPageSize = 10;

/// The Brand screen's lenses for one query: the pages loaded so far.
class BrandCatalogPage {
  final List<ListElement> items;
  final int? total;
  final TabCounts? tabCounts;
  final int pageNo;
  final bool hasNextPage;
  final bool isLoadMore;

  const BrandCatalogPage({
    this.items = const [],
    this.total,
    this.tabCounts,
    this.pageNo = 1,
    this.hasNextPage = false,
    this.isLoadMore = false,
  });

  BrandCatalogPage copyWith({List<ListElement>? items, int? pageNo, bool? hasNextPage, bool? isLoadMore}) => BrandCatalogPage(
        items: items ?? this.items,
        total: total,
        tabCounts: tabCounts,
        pageNo: pageNo ?? this.pageNo,
        hasNextPage: hasNextPage ?? this.hasNextPage,
        isLoadMore: isLoadMore ?? this.isLoadMore,
      );
}

/// Live catalog lenses for one brand, optionally of one lens type ('All', 'SV', 'KT', 'PROG'),
/// [brandCatalogPageSize] at a time: [build] loads page 1, [loadMore] the next page.
class BrandCatalogNotifier extends AutoDisposeFamilyAsyncNotifier<BrandCatalogPage, BrandCatalogQuery> {
  String _brand = '';
  String _lensType = '';

  /// Bumped on every build and dispose, so a page that arrives for an older build is dropped.
  int _gen = 0;

  @override
  Future<BrandCatalogPage> build(BrandCatalogQuery query) async {
    _gen++;
    ref.onDispose(() => _gen++);
    final service = ref.read(authServiceProvider);

    final facets = await _catalogFacets(service, ref.read(catalogProvider).data);
    final apiBrands = facets?.brands ?? const <BrandElement>[];
    final apiLensTypes = facets?.lensTypes ?? const <BrandElement>[];
    _brand = resolveApiBrand(query.brandKey, query.brandName, apiBrands);
    _lensType = (query.appLensType == 'All' || query.appLensType.isEmpty) ? '' : resolveApiLensType(query.appLensType, apiLensTypes);

    final res = await _fetch(service, 1);
    final d = res.data;
    final items = d?.list ?? const <ListElement>[];
    return BrandCatalogPage(
      items: items,
      total: d?.total,
      tabCounts: d?.tabCounts,
      pageNo: 1,
      hasNextPage: _hasNext(d, 1, items.length),
    );
  }

  Future<CatalogResModel> _fetch(AuthService service, int pageNo) => service.catalogData(
        pageNo: pageNo,
        limit: brandCatalogPageSize,
        brand: _brand,
        index: '',
        lensType: _lensType,
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );

  static bool _hasNext(Data? d, int pageNo, int got) {
    if (got == 0) return false;
    if (d?.hasNextPage != null) return d!.hasNextPage!;
    if (d?.totalPages != null) return pageNo < d!.totalPages!;
    return got >= brandCatalogPageSize;
  }

  /// Loads the next page and adds its lenses to the list. Does nothing while a page is loading
  /// or when there are no more pages; a failed page is tried again on the next scroll.
  Future<void> loadMore() async {
    final cur = state.valueOrNull;
    if (cur == null || state.isLoading || cur.isLoadMore || !cur.hasNextPage) return;
    final gen = _gen;
    state = AsyncData(cur.copyWith(isLoadMore: true));
    final next = cur.pageNo + 1;
    try {
      final res = await _fetch(ref.read(authServiceProvider), next);
      if (gen != _gen) return;
      final got = res.data?.list ?? const <ListElement>[];
      String key(ListElement e) => e.id?.trim().isNotEmpty == true ? e.id!.trim() : '${e.productCode}|${e.coating}|${e.index}';
      final seen = {for (final e in cur.items) key(e)};
      state = AsyncData(cur.copyWith(
        items: [
          ...cur.items,
          for (final e in got)
            if (seen.add(key(e))) e
        ],
        pageNo: next,
        hasNextPage: _hasNext(res.data, next, got.length),
        isLoadMore: false,
      ));
    } catch (_) {
      if (gen != _gen) return;
      state = AsyncData(cur.copyWith(isLoadMore: false));
    }
  }
}

final brandCatalogProvider = AsyncNotifierProvider.autoDispose.family<BrandCatalogNotifier, BrandCatalogPage, BrandCatalogQuery>(BrandCatalogNotifier.new);

/// The whole catalog's facets (brand names, lens types…): from the home screen's catalog when it is loaded,
/// otherwise from a one-lens catalog call.
Future<Facets?> _catalogFacets(AuthService service, CatalogResModel? loaded) async {
  final res = loaded ??
      await service.catalogData(
        pageNo: 1,
        limit: 1,
        brand: '',
        index: '',
        lensType: '',
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );
  return res.data?.facets;
}

/// The app's LensType key ('SV', 'KT', 'PROG') for a catalog `lens_type` such as 'Single Vision';
/// null for a type the app has no key for, such as 'RX'.
String? appLensTypeOfApi(String? apiLensType) {
  final clean = (apiLensType ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  if (clean.contains('single') || clean == 'sv') return 'SV';
  if (clean.contains('kt') || clean.contains('bifocal')) return 'KT';
  if (clean.contains('prog')) return 'PROG';
  return null;
}

/// One Brand page tab: [tab] is the app's LensType key, or the catalog's own name for a type the app has
/// no key for ('RX'); [count] is how many of the brand's lenses the catalog has of that type.
typedef BrandTypeCount = ({String tab, int count});

/// How many lenses one brand has of each catalog lens type, for the Brand page tabs: the catalog's own `total`
/// for the brand and that type, one call with limit 1 per type. (The catalog's `tabCounts` can't be used: its
/// `prog` counts every lens that is not single vision, KT and RX included.) Types the brand has none of are left
/// out; single vision, KT and progressive come first, then the rest in the catalog's order. Kept 5 minutes after
/// the Brand page closes, so the tabs are there at once on the way back from a lens.
final brandTypeCountsProvider = FutureProvider.autoDispose.family<List<BrandTypeCount>, ({String brandKey, String brandName})>((ref, q) async {
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());

  final service = ref.read(authServiceProvider);
  final facets = await _catalogFacets(service, ref.read(catalogProvider).data);
  final brand = resolveApiBrand(q.brandKey, q.brandName, facets?.brands ?? const <BrandElement>[]);
  final names = <String>{
    for (final t in facets?.lensTypes ?? const <BrandElement>[])
      if ((t.name ?? '').trim().isNotEmpty) t.name!.trim(),
  }.toList();
  final totals = await Future.wait([
    for (final n in names)
      service
          .catalogData(pageNo: 1, limit: 1, brand: brand, index: '', lensType: n, base: '', coating: '', search: '', sortBy: '')
          .then((r) => r.data?.total ?? 0),
  ]);

  final byTab = <String, int>{};
  for (var i = 0; i < names.length; i++) {
    if (totals[i] <= 0) continue;
    final tab = appLensTypeOfApi(names[i]) ?? names[i];
    byTab[tab] = (byTab[tab] ?? 0) + totals[i];
  }
  const appOrder = ['SV', 'KT', 'PROG'];
  return [
    for (final t in appOrder)
      if (byTab.containsKey(t)) (tab: t, count: byTab[t]!),
    for (final e in byTab.entries)
      if (!appOrder.contains(e.key)) (tab: e.key, count: e.value),
  ];
});

/// The parcel results list's lenses: the catalog pages loaded so far, before the power filter.
class LensResultsPage {
  final List<ListElement> items;

  /// How many lenses the catalog holds for this query (its `total`); null when several index and
  /// coating combinations are paged, as their totals are not known up front.
  final int? total;
  final bool hasMore;
  final bool loadingMore;

  /// The last page call failed. Pages do not load by themselves again until Retry or a scroll.
  final bool failed;

  const LensResultsPage({this.items = const [], this.total, this.hasMore = false, this.loadingMore = false, this.failed = false});

  LensResultsPage copyWith({List<ListElement>? items, bool? hasMore, bool? loadingMore, bool? failed}) => LensResultsPage(
        items: items ?? this.items,
        total: total,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        failed: failed ?? this.failed,
      );
}

/// One catalog call the results list pages through: the lens type with at most one index and one coating.
typedef _CatalogSource = ({String lensType, dynamic index, String coating});

/// Lenses asked for in one call of the results list. Most of them do not have the chosen power, so a page is
/// larger here than in the other lists.
const _resultsPageSize = 20;

/// The lenses for the parcel results list (after Continue on the power screen), [_resultsPageSize] at a
/// time: [build] loads page 1, [loadMore] the next page, as the list is scrolled.
/// With several ticked indices or coatings it pages through each combination in turn.
class LensResultsNotifier extends AutoDisposeFamilyAsyncNotifier<LensResultsPage, LensFilterQuery> {
  List<_CatalogSource> _sources = const [];

  /// The source being paged, and the last page loaded from it.
  int _src = 0;
  int _page = 0;
  final Set<String> _seen = {};

  /// How many pages the current source has, when the server says so; then a few are asked for together.
  int? _pages;

  /// The list is not on screen: no more pages are asked for.
  bool _away = false;

  /// Bumped on every build and dispose, so a page that arrives for an older build is dropped.
  int _gen = 0;

  @override
  Future<LensResultsPage> build(LensFilterQuery query) async {
    final gen = ++_gen;
    ref.onDispose(() => _gen++);
    _keepWhileAway();
    final service = ref.read(authServiceProvider);

    var lensTypes = ref.read(catalogProvider).lensTypes;
    if (lensTypes.isEmpty) {
      // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
      await Future<void>.value();
      await ref.read(catalogProvider.notifier).getCatalogData();
      lensTypes = ref.read(catalogProvider).lensTypes;
    }
    final apiLensType = resolveApiLensType(query.appLensType, lensTypes);

    final selectedIndices = query.indicesKey.isEmpty ? <String>[] : query.indicesKey.split('|').where((e) => e.trim().isNotEmpty).toList();
    final selectedCoatings = query.coatingsKey.isEmpty ? <String>[] : query.coatingsKey.split('|').where((e) => e.trim().isNotEmpty).toList();

    // A ticked coating is sent as the catalog names it: read the names from this type's facets.
    CatalogResModel? facetsRes;
    if (selectedCoatings.isNotEmpty) {
      facetsRes = await service.catalogData(
        pageNo: 1,
        limit: 1,
        brand: '',
        index: '',
        lensType: apiLensType,
        base: '',
        coating: '',
        search: '',
        sortBy: '',
      );
    }

    final indexParams = selectedIndices.isEmpty ? <dynamic>[''] : selectedIndices.map<dynamic>((v) => double.tryParse(v) ?? v).toList();
    final coatingParams = selectedCoatings.isEmpty ? <String>[''] : selectedCoatings.map((k) => _resolveApiCoatingValue(k, facetsRes)).toList();

    final res = await _fetch(service, (lensType: apiLensType, index: indexParams.first, coating: coatingParams.first), 1);
    if (gen != _gen) return const LensResultsPage();
    _sources = [
      for (final idx in indexParams)
        for (final coat in coatingParams) (lensType: apiLensType, index: idx, coating: coat),
    ];
    _src = 0;
    _page = 0;
    _pages = null;
    _away = false;
    _seen.clear();
    final items = _apply(res);
    return LensResultsPage(items: items, total: _sources.length == 1 ? res.data?.total : null, hasMore: _src < _sources.length);
  }

  /// Opening a lens's product page closes the list; keep the pages loaded so far for a few minutes,
  /// so Back shows the same lenses at the same place instead of starting again from page 1.
  void _keepWhileAway() {
    final link = ref.keepAlive();
    Timer? timer;
    ref.onCancel(() {
      _away = true;
      timer = Timer(const Duration(minutes: 5), link.close);
    });
    ref.onResume(() {
      _away = false;
      timer?.cancel();
    });
    ref.onDispose(() => timer?.cancel());
  }

  Future<CatalogResModel> _fetch(AuthService service, _CatalogSource src, int pageNo) => service.catalogData(
        pageNo: pageNo,
        limit: _resultsPageSize,
        brand: '',
        index: src.index,
        lensType: src.lensType,
        base: '',
        coating: src.coating,
        search: '',
        sortBy: '',
      );

  static String _key(ListElement e) =>
      e.id?.trim().isNotEmpty == true ? e.id!.trim() : '${e.brand}|${e.productName}|${e.coating}|${e.index}|${e.rangeLabel}|${e.productCode}';

  /// Takes in the page just loaded from the current source: moves on to the next source when this
  /// one has no more pages, and returns the lenses not seen before.
  List<ListElement> _apply(CatalogResModel res) {
    final page = _page + 1;
    final got = res.data?.list ?? const <ListElement>[];
    final d = res.data;
    final more = got.isNotEmpty && (d?.hasNextPage ?? (d?.totalPages != null ? page < d!.totalPages! : got.length >= _resultsPageSize));
    if (more) {
      _page = page;
      _pages = d?.totalPages;
    } else {
      _src++;
      _page = 0;
      _pages = null;
    }
    return [
      for (final e in got)
        if (_seen.add(_key(e))) e,
    ];
  }

  /// Loads pages until they bring [count] more lenses that [matches] says yes to, or the catalog ends. Does nothing
  /// while it is already running. A page that fails stops it ([LensResultsPage.failed]).
  Future<void> loadMore({required bool Function(ListElement) matches, int count = 1}) async {
    final cur = state.valueOrNull;
    if (cur == null || state.isLoading || cur.loadingMore || !cur.hasMore || _src >= _sources.length) return;
    final gen = _gen;
    var page = cur.copyWith(loadingMore: true, failed: false);
    state = AsyncData(page);
    var found = 0;
    try {
      while (found < count && _src < _sources.length && !_away) {
        final service = ref.read(authServiceProvider);
        final src = _src, from = _page + 1;
        final last = _pages == null ? from : (from + 3).clamp(from, _pages! < from ? from : _pages!);
        final answers = await Future.wait([for (var i = from; i <= last; i++) _fetch(service, _sources[src], i)]);
        if (gen != _gen) return;
        final add = <ListElement>[];
        for (final res in answers) {
          if (_src != src) break; // the page before was the last one
          add.addAll(_apply(res));
        }
        found += add.where(matches).length;
        page = page.copyWith(items: [...page.items, ...add], hasMore: _src < _sources.length);
        state = AsyncData(page);
      }
      state = AsyncData(page.copyWith(loadingMore: false));
    } catch (_) {
      if (gen != _gen) return;
      state = AsyncData(page.copyWith(loadingMore: false, failed: true));
    }
  }
}

/// The parcel results list (lens type plus ticked indices and coatings), loaded page by page on scroll.
final lensResultsProvider = AsyncNotifierProvider.autoDispose.family<LensResultsNotifier, LensResultsPage, LensFilterQuery>(LensResultsNotifier.new);

/// Fetches live filtered catalog data from API whenever lens type, lens index, or coating changes
/// (or when the user taps the Show lenses button).
final filteredLensCatalogProvider = FutureProvider.autoDispose.family<CatalogResModel, LensFilterQuery>((ref, query) async {
  final service = ref.read(authServiceProvider);

  var lensTypes = ref.read(catalogProvider).lensTypes;
  if (lensTypes.isEmpty) {
    // Load the catalog after this provider's build: Riverpod forbids changing another provider during it.
    await Future<void>.value();
    await ref.read(catalogProvider.notifier).getCatalogData();
    lensTypes = ref.read(catalogProvider).lensTypes;
  }

  final apiLensType = resolveApiLensType(query.appLensType, lensTypes);

  final selectedIndices = query.indicesKey.isEmpty ? <String>[] : query.indicesKey.split('|').where((e) => e.trim().isNotEmpty).toList();
  final selectedCoatings = query.coatingsKey.isEmpty ? <String>[] : query.coatingsKey.split('|').where((e) => e.trim().isNotEmpty).toList();

  if (selectedIndices.isEmpty && selectedCoatings.isEmpty) {
    return await _fetchAllCatalogPages(service, lensType: apiLensType);
  }

  final baseRes = ref.read(lensOptionsProvider(query.appLensType)).valueOrNull;

  final indexParams = selectedIndices.isEmpty ? <dynamic>[''] : selectedIndices.map<dynamic>((v) => double.tryParse(v) ?? v).toList();
  final coatingParams = selectedCoatings.isEmpty ? <String>[''] : selectedCoatings.map((k) => _resolveApiCoatingValue(k, baseRes)).toList();

  if (indexParams.length == 1 && coatingParams.length == 1) {
    return await _fetchAllCatalogPages(
      service,
      lensType: apiLensType,
      index: indexParams.first,
      coating: coatingParams.first,
    );
  }

  final futures = <Future<CatalogResModel>>[];
  for (final idx in indexParams) {
    for (final coat in coatingParams) {
      futures.add(
        _fetchAllCatalogPages(
          service,
          lensType: apiLensType,
          index: idx,
          coating: coat,
        ),
      );
    }
  }
  final responses = await Future.wait(futures);
  final seenIds = <String>{};
  final merged = <ListElement>[];
  for (final r in responses) {
    for (final item in r.data?.list ?? const <ListElement>[]) {
      final key = (item.id?.trim().isNotEmpty == true)
          ? item.id!.trim()
          : '${item.brand}|${item.productName}|${item.coating}|${item.index}|${item.rangeLabel}|${item.productCode}';
      if (seenIds.add(key)) {
        merged.add(item);
      }
    }
  }

  final first = responses.first;
  return CatalogResModel(
    message: first.message,
    code: first.code,
    error: first.error,
    data: Data(
      total: merged.length,
      totalPages: 1,
      pageNo: 1,
      limit: merged.length,
      hasNextPage: false,
      hasPrevPage: false,
      tabCounts: first.data?.tabCounts,
      facets: first.data?.facets,
      list: merged,
    ),
  );
});
