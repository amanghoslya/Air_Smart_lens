import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/rangesProvider.dart';
import '../../core/Data/responseModel/rangeProductsResModel.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../state/app_state.dart';
import '../art.dart';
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

/// Helper to convert a RangeProductItem from live API into a Product instance and register it in extraProducts.
Product _resolveProductFromRangeItem(AppState s, RangeProductItem item, String fallbackType) {
  final cleanName = item.productName?.trim().toLowerCase() ?? '';
  final cleanCode = item.productCode?.trim().toLowerCase() ?? '';

  for (final p in s.catalog) {
    if (cleanCode.isNotEmpty && p.name.trim().toLowerCase() == cleanCode) return p;
    if (cleanName.isNotEmpty && p.name.trim().toLowerCase() == cleanName) return p;
  }
  for (final p in s.logic.extraProducts.values) {
    if (item.id != null && p.apiId == item.id) return p;
    if (cleanCode.isNotEmpty && p.name.trim().toLowerCase() == cleanCode) return p;
  }

  final rawBrand = (item.brand?.trim().isNotEmpty == true) ? item.brand!.trim() : 'AIR SMART';
  final brandUpper = rawBrand.toUpperCase();
  final ptype = (item.lensType?.trim().isNotEmpty == true) ? item.lensType!.trim() : fallbackType;
  final rangeStr = (item.rangeLabel?.trim().isNotEmpty == true)
      ? item.rangeLabel!.trim()
      : ((item.read?.trim().isNotEmpty == true) ? item.read!.trim() : (s.rgCode.isNotEmpty ? s.rgCode : 'Standard'));

  final sMin = item.minSph?.toDouble() ?? -0.25;
  final sMax = item.maxSph?.toDouble() ?? -2.00;
  final cMin = item.minCyl?.toDouble() ?? 0.0;
  final cMax = item.maxCyl?.toDouble() ?? 0.0;
  final priceInt = (item.price != null && item.price! > 0) ? item.price!.round() : null;

  final line = PriceLine(
    dia: item.diameter,
    range: rangeStr,
    add: '',
    axis: '',
    price: priceInt,
    read: item.read ?? rangeStr,
    status: 'ok',
    boxes: [
      PowerBlock(
        s: [sMin, sMax],
        c: [cMin, cMax],
        ss: 0.25,
        cs: 0.25,
      ),
    ],
  );

  final nextPid = 900000 + (item.id?.hashCode.abs() ?? (item.productCode?.hashCode.abs() ?? 1) % 100000);

  final product = Product(
    id: nextPid,
    brand: brandUpper,
    name: item.productName ?? item.productCode ?? 'Lens',
    coating: item.coating ?? '',
    base: item.base ?? '',
    ptype: ptype,
    rx: false,
    index: item.index != null ? item.index!.toString() : '1.56',
    lines: [line],
    apiId: item.id,
    imageUrl: item.brandImage,
    apiAvailable: item.available,
    apiNa: false,
  );

  s.logic.extraProducts[nextPid] = product;
  return product;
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

    return Gap([
      for (final x in _rangeTypes)
        Builder(
          builder: (context) {
            final apiCount = state.countForType(x.$1);
            final rangeCount = apiCount > 0 ? apiCount : s.logic.rangeIndex(x.$1).length;
            final prodCount = s.catalog.where((p) => p.ptype == x.$1).length;

            return PhotoCard(
              title: x.$3,
              sub: '$rangeCount ranges',
              count: '$prodCount products',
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

    final localRanges = s.logic.rangeIndex(t);
    final localGroups = <String>[];
    for (final g in localRanges) {
      if (!localGroups.contains(g.group)) localGroups.add(g.group);
    }

    final totalCount = state.totalRanges > 0 ? state.totalRanges : localRanges.length;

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
          '$totalCount ranges. Tap one to see every lens made in it.',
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
                                if (lensesCount != null)
                                  TextSpan(text: '$lensesCount lens${lensesCount == 1 ? '' : 'es'}'),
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
        ] else if (localGroups.isNotEmpty) ...[
          // Graceful fallback to local indexed ranges if API returned no groups
          for (final g in localGroups) ...[
            Sec('$g · ${localRanges.where((x) => x.group == g).length}'),
            Gap([
              for (var i = 0; i < localRanges.length; i++)
                if (localRanges[i].group == g)
                  RowCard(
                    titleWidget: Text(
                      rg(localRanges[i].code),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                    ),
                    sub: localRanges[i].read,
                    extra: [
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${localRanges[i].items.length} lens${localRanges[i].items.length == 1 ? '' : 'es'}'),
                              if (s.showPrice && localRanges[i].from != null) ...[
                                TextSpan(text: ' · from ${money(localRanges[i].from!)}'),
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
                    onTap: () => s.pickRangeCode(
                      i,
                      code: localRanges[i].code,
                      read: localRanges[i].read,
                      group: localRanges[i].group,
                    ),
                  ),
            ]),
          ],
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Muted(state.error ?? 'No ranges found for ${LensType.names[t] ?? t}.'),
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
    final allLocal = s.logic.rangeIndex(t);
    final fallbackCode = allLocal.isNotEmpty ? allLocal[s.rgI.clamp(0, allLocal.length - 1)].code : '-2/ADD';
    final code = s.rgCode.isNotEmpty ? s.rgCode : fallbackCode;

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
        // Fallback to local mock if available
        if (allLocal.isNotEmpty) {
          final r = allLocal[s.rgI.clamp(0, allLocal.length - 1)];
          final byB = [
            for (final b in s.brands)
              if (r.items.any((x) => x.p.brand == b)) (b, r.items.where((x) => x.p.brand == b).toList()),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Hd(rg(r.code), right: const BagBtn()),
              Muted(
                '${LensType.names[t]} · ${r.items.length} lens${r.items.length == 1 ? '' : 'es'} made in this range',
                align: TextAlign.center,
                margin: const EdgeInsets.only(bottom: 4),
              ),
              Muted(r.read, align: TextAlign.center, margin: const EdgeInsets.only(bottom: 6)),
              for (final (b, arr) in byB) ...[
                Sec('${bname(b)} · ${arr.length}'),
                Gap([
                  for (final x in arr)
                    Builder(
                      builder: (context) {
                        final l = x.p.lines[x.li];
                        final stockStatus = s.stock.stockOf(x.p, x.li);
                        final sub = [if (l.dia != null) '${l.dia} mm', if (l.read != r.read) l.read].join(' · ');
                        return RowCard(
                          thumb: ThumbBox(child: ProductArt(x.p, li: x.li)),
                          title: shortName(x.p),
                          sub: sub.isEmpty ? null : sub,
                          extra: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (l.price != null && l.price != 0 && s.showPrice) ...[
                                    Text(
                                      money(s.logic.tier(l.price!)),
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                                    ),
                                    Text(' / pair', style: TextStyle(fontSize: 12, color: c.ink2)),
                                  ],
                                  StockTag(stockStatus),
                                ],
                              ),
                            ),
                          ],
                          chevron: true,
                          onTap: () => showRangeSheet(context, x.p, x.li),
                        );
                      },
                    ),
                ]),
              ],
              const Muted(
                'Tap a lens to order in this range as a parcel (power wheels or the power chart) or in bulk (the power grid).',
                margin: EdgeInsets.only(top: 12),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hd(rg(code), right: const BagBtn()),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Muted('Error loading products: $e'),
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
            if (displayRead.isNotEmpty)
              Muted(displayRead, align: TextAlign.center, margin: const EdgeInsets.only(bottom: 6)),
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
                                  if (prod.price != null && prod.price! > 0 && s.showPrice) ...[
                                    Text(
                                      money(prod.price!.round()),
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
                            final p = _resolveProductFromRangeItem(s, prod, t);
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
                                if (prod.price != null && prod.price! > 0 && s.showPrice) ...[
                                  Text(
                                    money(prod.price!.round()),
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
                          final p = _resolveProductFromRangeItem(s, prod, t);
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
