// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../Screens/Home_Screen/Provider/catalogProvider.dart';
// import '../../Screens/Home_Screen/Provider/rangesProvider.dart';
// import '../../core/Data/responseModel/catalogResModel.dart' as catalog_res;
// import '../../core/Data/responseModel/rangeProductsResModel.dart';
// import '../../core/brands.dart';
// import '../../core/format.dart';
// import '../../core/models.dart';
// import '../../state/app_state.dart';
// import '../lens3d.dart';
// import '../parts.dart';
// import '../shell.dart';
// import '../theme.dart';
// import '../widgets.dart';
// import 'start_screens.dart' show PhotoCard;

// // ---------------------------------------------------------------- Shop by range (3 Nov)
// // Shop › Shop by range: the lens type, then every range code of that type (grouped: minus, plus, compound …), then
// // every lens made in the chosen range, by brand. Tapping a lens opens the same Parcel / Bulk sheet as a brand page.

// const _rangeTypes = [
//   (LensType.sv, 'max1_face', 'Single vision'),
//   (LensType.kt, 'vishal1_face', 'KT'),
//   (LensType.prog, 'kopperx1_face', 'Progressive'),
// ];

// /// Converts a [RangeProductItem] from the live API into an API-backed [Product] via
// /// [AppState.registerApiProduct] so `apiId`, `ptype`, and ranges match server ordering.
// Product resolveProductFromRangeItem(AppState s, RangeProductItem item, String fallbackType) {
//   final rangeStr = (item.rangeLabel?.trim().isNotEmpty == true)
//       ? item.rangeLabel!.trim()
//       : ((item.read?.trim().isNotEmpty == true) ? item.read!.trim() : (s.rgCode.isNotEmpty ? s.rgCode : 'Standard'));
//   return s.registerApiProduct(
//     catalog_res.ListElement(
//       id: item.id,
//       brand: item.brand,
//       brandImage: item.brandImage,
//       index: item.index,
//       base: item.base,
//       coating: item.coating,
//       diameter: item.diameter,
//       lensType: item.lensType,
//       productName: item.productName,
//       productCode: item.productCode,
//       minSph: item.minSph ?? -0.25,
//       maxSph: item.maxSph ?? -2.00,
//       minCyl: item.minCyl ?? 0.0,
//       maxCyl: item.maxCyl ?? 0.0,
//       rangeLabel: rangeStr,
//       customerPrice: item.price,
//       isNegotiated: item.isNegotiated,
//       available: item.available,
//     ),
//     fallbackLensType: fallbackType,
//   );
// }

// Widget _brandFallbackThumb(String? brand, AppColors c) {
//   final initial = (brand != null && brand.trim().isNotEmpty) ? brand.trim()[0].toUpperCase() : 'L';
//   return Container(
//     width: 44,
//     height: 44,
//     decoration: BoxDecoration(
//       color: c.card2,
//       borderRadius: BorderRadius.circular(10),
//     ),
//     alignment: Alignment.center,
//     child: Text(
//       initial,
//       style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.ink),
//     ),
//   );
// }

// // ---------------------------------------------------------------- Range Cards View (Shop by range)
// ScreenView rangeTypeScreen(BuildContext context, AppState s) => ScreenView([
//       const Hd('Shop by range', right: BagBtn()),
//       const Muted('Choose the lens type, then the range', align: TextAlign.center, margin: EdgeInsets.only(bottom: 12)),
//       ApiRangeTypeCards(s: s),
//     ]);

// class ApiRangeTypeCards extends ConsumerWidget {
//   final AppState s;
//   const ApiRangeTypeCards({super.key, required this.s});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(rangesProvider);
//     final lensTypes = ref.watch(catalogProvider).lensTypes;

//     return Gap([
//       for (final x in _rangeTypes)
//         Builder(
//           builder: (context) {
//             final apiCount = state.countForType(x.$1);
//             // both counts are the server's; a count that has not arrived is left out
//             int? prodCount;
//             for (final item in lensTypes) {
//               if (appLensTypeOfApi(item.name) == x.$1 && item.count != null) prodCount = (prodCount ?? 0) + item.count!.toInt();
//             }

//             return PhotoCard(
//               title: x.$3,
//               sub: apiCount > 0 ? '$apiCount ranges' : 'See every range',
//               count: prodCount == null ? '' : '$prodCount products',
//               image: x.$2,
//               onTap: () {
//                 s.pickRangeType(x.$1);
//                 ref.read(rangesProvider.notifier).changeType(x.$1);
//               },
//             );
//           },
//         ),
//     ]);
//   }
// }

// // ---------------------------------------------------------------- Range Tab View (Ranges List & Groupings)
// ScreenView rangeListScreen(BuildContext context, AppState s) {
//   return ScreenView([
//     Hd('${LensType.names[s.rgType] ?? s.rgType} ranges', right: const BagBtn()),
//     ApiRangeListBody(s: s),
//   ]);
// }

// class ApiRangeListBody extends ConsumerStatefulWidget {
//   final AppState s;
//   const ApiRangeListBody({super.key, required this.s});

//   @override
//   ConsumerState<ApiRangeListBody> createState() => _ApiRangeListBodyState();
// }

// class _ApiRangeListBodyState extends ConsumerState<ApiRangeListBody> {
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       ref.read(rangesProvider.notifier).changeType(widget.s.rgType);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = context.c;
//     final s = widget.s;
//     final t = s.rgType;
//     final state = ref.watch(rangesProvider);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         Strip(
//           bleed: false,
//           children: [
//             for (final x in _rangeTypes)
//               ChipBtn(
//                 x.$3,
//                 on: t == x.$1,
//                 onTap: () {
//                   s.pickRangeType(x.$1, stay: true);
//                   ref.read(rangesProvider.notifier).changeType(x.$1);
//                 },
//               ),
//           ],
//         ),
//         Muted(
//           '${state.isLoading ? '' : '${state.totalRanges} ranges. '}Tap one to see every lens made in it.',
//           margin: const EdgeInsets.only(top: 6, bottom: 4),
//         ),
//         if (state.isLoading)
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 48),
//             child: Center(
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator.adaptive(strokeWidth: 2),
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     'Loading ranges...',
//                     style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.ink2),
//                   ),
//                 ],
//               ),
//             ),
//           )
//         else if (state.groups.isNotEmpty) ...[
//           for (final g in state.groups) ...[
//             Sec('${g.name ?? 'Group'} · ${g.ranges?.length ?? g.count ?? 0}'),
//             Gap([
//               for (var i = 0; i < (g.ranges?.length ?? 0); i++) ...[
//                 Builder(
//                   builder: (context) {
//                     final item = g.ranges![i];
//                     final code = item.code ?? '';
//                     final read = item.read ?? '';
//                     final lensesCount = item.lensesCount;
//                     final fromPrice = item.fromPrice;

//                     return RowCard(
//                       titleWidget: Text(
//                         rg(code),
//                         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
//                       ),
//                       sub: read.isNotEmpty ? read : null,
//                       extra: [
//                         Padding(
//                           padding: const EdgeInsets.only(top: 4),
//                           child: Text.rich(
//                             TextSpan(
//                               children: [
//                                 if (lensesCount != null) TextSpan(text: '$lensesCount lens${lensesCount == 1 ? '' : 'es'}'),
//                                 if (s.showPrice && fromPrice != null && fromPrice > 0) ...[
//                                   TextSpan(text: ' · from ${money(fromPrice.round())}'),
//                                   TextSpan(
//                                     text: ' / pair',
//                                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: c.ink2),
//                                   ),
//                                 ],
//                               ],
//                             ),
//                             style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
//                           ),
//                         ),
//                       ],
//                       chevron: true,
//                       onTap: () {
//                         s.pickRangeCode(i, code: code, read: read, group: g.name);
//                       },
//                     );
//                   },
//                 ),
//               ],
//             ]),
//           ],
//         ] else ...[
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 40),
//             child: Column(
//               children: [
//                 Muted(state.error != null ? 'Could not load the ranges. Check the internet and try again.' : 'No ranges found for ${LensType.names[t] ?? t}.'),
//                 const SizedBox(height: 12),
//                 ChipBtn('Retry', onTap: () => ref.read(rangesProvider.notifier).fetchRanges(type: t)),
//               ],
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }

// // ---------------------------------------------------------------- Range Click Detail (Products by Range)
// ScreenView rangeProdsScreen(BuildContext context, AppState s) {
//   return ScreenView([
//     ApiRangeProdsBody(s: s),
//   ]);
// }

// class ApiRangeProdsBody extends ConsumerWidget {
//   final AppState s;
//   const ApiRangeProdsBody({super.key, required this.s});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final c = context.c;
//     final t = s.rgType;

//     // Determine the active range code
//     final code = s.rgCode.isNotEmpty ? s.rgCode : '-2/ADD';

//     final asyncProds = ref.watch(rangeProductsProvider((code: code, type: t)));

//     return asyncProds.when(
//       loading: () => Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Hd(rg(code), right: const BagBtn()),
//           Muted(
//             '${LensType.names[t] ?? t} · Loading lenses...',
//             align: TextAlign.center,
//             margin: const EdgeInsets.only(bottom: 6),
//           ),
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 60),
//             child: Center(
//               child: LoaderLens(size: 72),
//             ),
//           ),
//         ],
//       ),
//       error: (e, st) {
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Hd(rg(code), right: const BagBtn()),
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 40),
//               child: Column(
//                 children: [
//                   const Muted('Could not load the lenses. Check the internet and try again.'),
//                   const SizedBox(height: 12),
//                   ChipBtn('Retry', onTap: () => ref.invalidate(rangeProductsProvider((code: code, type: t)))),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//       data: (res) {
//         final data = res.data;
//         final displayCode = data?.rangeCode ?? code;
//         final displayRead = data?.rangeRead ?? s.rgRead;
//         final totalCount = data?.totalProducts ?? data?.products?.length ?? 0;
//         final brands = data?.brands ?? [];

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Hd(rg(displayCode), right: const BagBtn()),
//             Muted(
//               '${LensType.names[t] ?? t} · $totalCount lens${totalCount == 1 ? '' : 'es'} made in this range',
//               align: TextAlign.center,
//               margin: const EdgeInsets.only(bottom: 4),
//             ),
//             if (displayRead.isNotEmpty) Muted(displayRead, align: TextAlign.center, margin: const EdgeInsets.only(bottom: 6)),
//             if (brands.isNotEmpty) ...[
//               for (final b in brands) ...[
//                 Sec('${bname(b.brand ?? 'Brand')} · ${b.count ?? b.products?.length ?? 0}'),
//                 Gap([
//                   for (final prod in b.products ?? [])
//                     Builder(
//                       builder: (context) {
//                         final specs = [
//                           if (prod.index != null) '${prod.index}',
//                           if (prod.base != null && prod.base!.isNotEmpty) prod.base!,
//                           if (prod.coating != null && prod.coating!.isNotEmpty) prod.coating!,
//                           if (prod.diameter != null) '${prod.diameter} mm',
//                           if (prod.read != null && prod.read != displayRead) prod.read!,
//                         ].join(' · ');

//                         return RowCard(
//                           thumb: ThumbBox(
//                             child: (prod.brandImage != null && prod.brandImage!.trim().isNotEmpty)
//                                 ? ClipRRect(
//                                     borderRadius: BorderRadius.circular(8),
//                                     child: Image.network(
//                                       prod.brandImage!.trim(),
//                                       fit: BoxFit.contain,
//                                       errorBuilder: (_, __, ___) => _brandFallbackThumb(prod.brand, c),
//                                     ),
//                                   )
//                                 : _brandFallbackThumb(prod.brand, c),
//                           ),
//                           title: prod.productName ?? prod.productCode ?? 'Lens',
//                           sub: specs.isEmpty ? null : specs,
//                           extra: [
//                             Padding(
//                               padding: const EdgeInsets.only(top: 4),
//                               child: Wrap(
//                                 crossAxisAlignment: WrapCrossAlignment.center,
//                                 spacing: 6,
//                                 children: [
//                                   if (prod.price != null && prod.price! > 0 && s.showPrice) ...[
//                                     Text(
//                                       money(prod.price!.round()),
//                                       style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
//                                     ),
//                                     Text(' / pair', style: TextStyle(fontSize: 12, color: c.ink2)),
//                                   ],
//                                   if (prod.available == true)
//                                     const StockTag(StockStatus('in'))
//                                   else if (prod.available == false)
//                                     const StockTag(StockStatus('zero', qty: 0)),
//                                 ],
//                               ),
//                             ),
//                           ],
//                           chevron: true,
//                           onTap: () {
//                             final p = resolveProductFromRangeItem(s, prod, t);
//                             showRangeSheet(context, p, 0);
//                           },
//                         );
//                       },
//                     ),
//                 ]),
//               ],
//             ] else if (data?.products != null && data!.products!.isNotEmpty) ...[
//               // If brands grouping is missing but products array is present
//               Sec('Products · ${data.products!.length}'),
//               Gap([
//                 for (final prod in data.products!)
//                   Builder(
//                     builder: (context) {
//                       final specs = [
//                         if (prod.index != null) '${prod.index}',
//                         if (prod.base != null && prod.base!.isNotEmpty) prod.base!,
//                         if (prod.coating != null && prod.coating!.isNotEmpty) prod.coating!,
//                         if (prod.diameter != null) '${prod.diameter} mm',
//                       ].join(' · ');

//                       return RowCard(
//                         thumb: ThumbBox(
//                           child: (prod.brandImage != null && prod.brandImage!.trim().isNotEmpty)
//                               ? ClipRRect(
//                                   borderRadius: BorderRadius.circular(8),
//                                   child: Image.network(
//                                     prod.brandImage!.trim(),
//                                     fit: BoxFit.contain,
//                                     errorBuilder: (_, __, ___) => _brandFallbackThumb(prod.brand, c),
//                                   ),
//                                 )
//                               : _brandFallbackThumb(prod.brand, c),
//                         ),
//                         title: prod.productName ?? prod.productCode ?? 'Lens',
//                         sub: specs.isEmpty ? null : specs,
//                         extra: [
//                           Padding(
//                             padding: const EdgeInsets.only(top: 4),
//                             child: Wrap(
//                               crossAxisAlignment: WrapCrossAlignment.center,
//                               spacing: 6,
//                               children: [
//                                 if (prod.price != null && prod.price! > 0 && s.showPrice) ...[
//                                   Text(
//                                     money(prod.price!.round()),
//                                     style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
//                                   ),
//                                   Text(' / pair', style: TextStyle(fontSize: 12, color: c.ink2)),
//                                 ],
//                                 if (prod.available == true)
//                                   const StockTag(StockStatus('in'))
//                                 else if (prod.available == false)
//                                   const StockTag(StockStatus('zero', qty: 0)),
//                               ],
//                             ),
//                           ),
//                         ],
//                         chevron: true,
//                         onTap: () {
//                           final p = resolveProductFromRangeItem(s, prod, t);
//                           showRangeSheet(context, p, 0);
//                         },
//                       );
//                     },
//                   ),
//               ]),
//             ] else ...[
//               const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 40),
//                 child: Center(
//                   child: Muted('No lenses found for this range.'),
//                 ),
//               ),
//             ],
//             const Muted(
//               'Tap a lens to order in this range as a parcel (power wheels or the power chart) or in bulk (the power grid).',
//               margin: EdgeInsets.only(top: 12),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/catalogProvider.dart';
import '../../Screens/Home_Screen/Provider/rangesProvider.dart';
import '../../core/Data/responseModel/catalogResModel.dart' as catalog_res;
import '../../core/Data/responseModel/rangeProductsResModel.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../state/app_state.dart';
import '../lens3d.dart';
import '../parts.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import 'start_screens.dart' show PhotoCard;

// ---------------------------------------------------------------- Shop by range (3 Nov)
// Shop › Shop by range: the lens type, then every range code of that type (grouped: minus, plus, compound …), then
// every lens made in the chosen range, by brand. Tapping a lens opens the same Parcel / Bulk sheet as a brand page.

const _rangeTypes = [
  (LensType.sv, 'max1_face', 'Single vision'),
  (LensType.kt, 'vishal1_face', 'KT'),
  (LensType.prog, 'kopperx1_face', 'Progressive'),
];

/// Converts a [RangeProductItem] from the live API into an API-backed [Product] via
/// [AppState.registerApiProduct] so `apiId`, `ptype`, and ranges match server ordering.
Product resolveProductFromRangeItem(AppState s, RangeProductItem item, String fallbackType) {
  final rangeStr = (item.rangeLabel?.trim().isNotEmpty == true)
      ? item.rangeLabel!.trim()
      : ((item.read?.trim().isNotEmpty == true) ? item.read!.trim() : (s.rgCode.isNotEmpty ? s.rgCode : 'Standard'));
  return s.registerApiProduct(
    catalog_res.ListElement(
      id: item.id,
      brand: item.brand,
      brandImage: item.brandImage,
      index: item.index,
      base: item.base,
      coating: item.coating,
      diameter: item.diameter,
      lensType: item.lensType,
      productName: item.productName,
      productCode: item.productCode,
      minSph: item.minSph ?? -0.25,
      maxSph: item.maxSph ?? -2.00,
      minCyl: item.minCyl ?? 0.0,
      maxCyl: item.maxCyl ?? 0.0,
      rangeLabel: rangeStr,
      customerPrice: item.price,
      isNegotiated: item.isNegotiated,
      available: item.available,
    ),
    fallbackLensType: fallbackType,
  );
}

Widget _brandFallbackThumb(String? brand, AppColors c) {
  final initial = (brand != null && brand.trim().isNotEmpty) ? brand.trim()[0].toUpperCase() : 'L';
  return Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: c.card2,
      borderRadius: BorderRadius.circular(10),
    ),
    alignment: Alignment.center,
    child: Text(
      initial,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.ink),
    ),
  );
}

// ---------------------------------------------------------------- Range Cards View (Shop by range)
ScreenView rangeTypeScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Shop by range', right: BagBtn()),
      const Muted('Choose the lens type, then the range', align: TextAlign.center, margin: EdgeInsets.only(bottom: 12)),
      ApiRangeTypeCards(s: s),
    ]);

class ApiRangeTypeCards extends ConsumerWidget {
  final AppState s;
  const ApiRangeTypeCards({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rangesProvider);
    final lensTypes = ref.watch(catalogProvider).lensTypes;

    return Gap([
      for (final x in _rangeTypes)
        Builder(
          builder: (context) {
            final apiCount = state.countForType(x.$1);
            // both counts are the server's; a count that has not arrived is left out
            int? prodCount;
            for (final item in lensTypes) {
              if (appLensTypeOfApi(item.name) == x.$1 && item.count != null) prodCount = (prodCount ?? 0) + item.count!.toInt();
            }

            return PhotoCard(
              title: x.$3,
              sub: apiCount > 0 ? '$apiCount ranges' : 'See every range',
              count: prodCount == null ? '' : '$prodCount products',
              image: x.$2,
              onTap: () {
                s.pickRangeType(x.$1);
                ref.read(rangesProvider.notifier).changeType(x.$1);
              },
            );
          },
        ),
    ]);
  }
}

// ---------------------------------------------------------------- Range Tab View (Ranges List & Groupings)
ScreenView rangeListScreen(BuildContext context, AppState s) {
  return ScreenView([
    Hd('${LensType.names[s.rgType] ?? s.rgType} ranges', right: const BagBtn()),
    ApiRangeListBody(s: s),
  ]);
}

class ApiRangeListBody extends ConsumerStatefulWidget {
  final AppState s;
  const ApiRangeListBody({super.key, required this.s});

  @override
  ConsumerState<ApiRangeListBody> createState() => _ApiRangeListBodyState();
}

class _ApiRangeListBodyState extends ConsumerState<ApiRangeListBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(rangesProvider.notifier).changeType(widget.s.rgType);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = widget.s;
    final t = s.rgType;
    final state = ref.watch(rangesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Strip(
          bleed: false,
          children: [
            for (final x in _rangeTypes)
              ChipBtn(
                x.$3,
                on: t == x.$1,
                onTap: () {
                  s.pickRangeType(x.$1, stay: true);
                  ref.read(rangesProvider.notifier).changeType(x.$1);
                },
              ),
          ],
        ),
        Muted(
          '${state.isLoading ? '' : '${state.totalRanges} ranges. '}Tap one to see every lens made in it.',
          margin: const EdgeInsets.only(top: 6, bottom: 4),
        ),
        if (state.isLoading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Loading ranges...',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.ink2),
                  ),
                ],
              ),
            ),
          )
        else if (state.groups.isNotEmpty) ...[
          for (final g in state.groups) ...[
            Sec('${g.name ?? 'Group'} · ${g.ranges?.length ?? g.count ?? 0}'),
            Gap([
              for (var i = 0; i < (g.ranges?.length ?? 0); i++) ...[
                Builder(
                  builder: (context) {
                    final item = g.ranges![i];
                    final code = item.code ?? '';
                    final read = item.read ?? '';
                    final lensesCount = item.lensesCount;
                    final fromPrice = item.fromPrice;

                    return RowCard(
                      titleWidget: Text(
                        rg(code),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                      ),
                      sub: read.isNotEmpty ? read : null,
                      extra: [
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                if (lensesCount != null) TextSpan(text: '$lensesCount lens${lensesCount == 1 ? '' : 'es'}'),
                                if (s.showPrice && fromPrice != null && fromPrice > 0) ...[
                                  TextSpan(text: ' · from ${money(fromPrice.round())}'),
                                  TextSpan(
                                    text: ' / pair',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: c.ink2),
                                  ),
                                ],
                              ],
                            ),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                          ),
                        ),
                      ],
                      chevron: true,
                      onTap: () {
                        s.pickRangeCode(i, code: code, read: read, group: g.name);
                      },
                    );
                  },
                ),
              ],
            ]),
          ],
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Muted(state.error != null ? 'Could not load the ranges. Check the internet and try again.' : 'No ranges found for ${LensType.names[t] ?? t}.'),
                const SizedBox(height: 12),
                ChipBtn('Retry', onTap: () => ref.read(rangesProvider.notifier).fetchRanges(type: t)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- Range Click Detail (Products by Range)
ScreenView rangeProdsScreen(BuildContext context, AppState s) {
  return ScreenView([
    ApiRangeProdsBody(s: s),
  ]);
}

class ApiRangeProdsBody extends ConsumerWidget {
  final AppState s;
  const ApiRangeProdsBody({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final t = s.rgType;

    // Determine the active range code
    final code = s.rgCode.isNotEmpty ? s.rgCode : '-2/ADD';

    final asyncProds = ref.watch(rangeProductsProvider((code: code, type: t)));

    return asyncProds.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hd(rg(code), right: const BagBtn()),
          Muted(
            '${LensType.names[t] ?? t} · Loading lenses...',
            align: TextAlign.center,
            margin: const EdgeInsets.only(bottom: 6),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(
              child: LoaderLens(size: 72),
            ),
          ),
        ],
      ),
      error: (e, st) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hd(rg(code), right: const BagBtn()),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  const Muted('Could not load the lenses. Check the internet and try again.'),
                  const SizedBox(height: 12),
                  ChipBtn('Retry', onTap: () => ref.invalidate(rangeProductsProvider((code: code, type: t)))),
                ],
              ),
            ),
          ],
        );
      },
      data: (res) {
        final data = res.data;
        final displayCode = data?.rangeCode ?? code;
        final displayRead = data?.rangeRead ?? s.rgRead;
        final totalCount = data?.totalProducts ?? data?.products?.length ?? 0;
        final brands = data?.brands ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hd(rg(displayCode), right: const BagBtn()),
            Muted(
              '${LensType.names[t] ?? t} · $totalCount lens${totalCount == 1 ? '' : 'es'} made in this range',
              align: TextAlign.center,
              margin: const EdgeInsets.only(bottom: 4),
            ),
            if (displayRead.isNotEmpty) Muted(displayRead, align: TextAlign.center, margin: const EdgeInsets.only(bottom: 6)),
            if (brands.isNotEmpty) ...[
              for (final b in brands) ...[
                Sec('${bname(b.brand ?? 'Brand')} · ${b.count ?? b.products?.length ?? 0}'),
                Gap([
                  for (final prod in b.products ?? [])
                    Builder(
                      builder: (context) {
                        final specs = [
                          if (prod.index != null) '${prod.index}',
                          if (prod.base != null && prod.base!.isNotEmpty) prod.base!,
                          if (prod.coating != null && prod.coating!.isNotEmpty) prod.coating!,
                          if (prod.diameter != null) '${prod.diameter} mm',
                          if (prod.read != null && prod.read != displayRead) prod.read!,
                        ].join(' · ');

                        return RowCard(
                          thumb: ThumbBox(
                            child: (prod.brandImage != null && prod.brandImage!.trim().isNotEmpty)
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      prod.brandImage!.trim(),
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => _brandFallbackThumb(prod.brand, c),
                                    ),
                                  )
                                : _brandFallbackThumb(prod.brand, c),
                          ),
                          title: prod.productName ?? prod.productCode ?? 'Lens',
                          sub: specs.isEmpty ? null : specs,
                          extra: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                children: [
                                  if ((prod.pricePerPair ?? prod.price) != null && (prod.pricePerPair ?? prod.price)! > 0 && s.showPrice) ...[
                                    Text(
                                      money((prod.pricePerPair ?? prod.price)!),
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                                    ),
                                    Text(' / pair', style: TextStyle(fontSize: 12, color: c.ink2)),
                                  ],
                                  if (prod.available == true)
                                    const StockTag(StockStatus('in'))
                                  else if (prod.available == false)
                                    const StockTag(StockStatus('zero', qty: 0)),
                                ],
                              ),
                            ),
                          ],
                          chevron: true,
                          onTap: () {
                            final p = resolveProductFromRangeItem(s, prod, t);
                            showRangeSheet(context, p, 0);
                          },
                        );
                      },
                    ),
                ]),
              ],
            ] else if (data?.products != null && data!.products!.isNotEmpty) ...[
              // If brands grouping is missing but products array is present
              Sec('Products · ${data.products!.length}'),
              Gap([
                for (final prod in data.products!)
                  Builder(
                    builder: (context) {
                      final specs = [
                        if (prod.index != null) '${prod.index}',
                        if (prod.base != null && prod.base!.isNotEmpty) prod.base!,
                        if (prod.coating != null && prod.coating!.isNotEmpty) prod.coating!,
                        if (prod.diameter != null) '${prod.diameter} mm',
                      ].join(' · ');

                      return RowCard(
                        thumb: ThumbBox(
                          child: (prod.brandImage != null && prod.brandImage!.trim().isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    prod.brandImage!.trim(),
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => _brandFallbackThumb(prod.brand, c),
                                  ),
                                )
                              : _brandFallbackThumb(prod.brand, c),
                        ),
                        title: prod.productName ?? prod.productCode ?? 'Lens',
                        sub: specs.isEmpty ? null : specs,
                        extra: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              children: [
                                if ((prod.pricePerPair ?? prod.price) != null && (prod.pricePerPair ?? prod.price)! > 0 && s.showPrice) ...[
                                  Text(
                                    money((prod.pricePerPair ?? prod.price)!),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                                  ),
                                  Text(' / pair', style: TextStyle(fontSize: 12, color: c.ink2)),
                                ],
                                if (prod.available == true)
                                  const StockTag(StockStatus('in'))
                                else if (prod.available == false)
                                  const StockTag(StockStatus('zero', qty: 0)),
                              ],
                            ),
                          ),
                        ],
                        chevron: true,
                        onTap: () {
                          final p = resolveProductFromRangeItem(s, prod, t);
                          showRangeSheet(context, p, 0);
                        },
                      );
                    },
                  ),
              ]),
            ] else ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Muted('No lenses found for this range.'),
                ),
              ),
            ],
            const Muted(
              'Tap a lens to order in this range as a parcel (power wheels or the power chart) or in bulk (the power grid).',
              margin: EdgeInsets.only(top: 12),
            ),
          ],
        );
      },
    );
  }
}
