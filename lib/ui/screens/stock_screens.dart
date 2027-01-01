import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/addToCartProvider.dart';
import '../../Screens/Home_Screen/Provider/cartSyncProvider.dart';
import '../../Screens/Home_Screen/Provider/catalogProvider.dart';
import '../../Screens/Home_Screen/Provider/productDetailsProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/BodyModel/AddToCartBodyModel.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/quantity.dart';
import '../../core/search.dart';
import '../../state/app_state.dart';
import '../art.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../parts.dart';
import '../power_grid.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parcel_screens.dart' show typeName, CodeBadge, sendToCart;
import 'start_screens.dart' show PhotoCard;

// ---------------------------------------------------------------- lens type

ScreenView stockTypeScreen(BuildContext context, AppState s) {
  return ScreenView([
    Hd('Bulk ordering', right: SearchBtn(onTap: s.stockSearch)),
    ApiStockTypeBody(s: s),
  ]);
}

class ApiStockTypeBody extends ConsumerStatefulWidget {
  final AppState s;
  const ApiStockTypeBody({super.key, required this.s});

  @override
  ConsumerState<ApiStockTypeBody> createState() => _ApiStockTypeBodyState();
}

class _ApiStockTypeBodyState extends ConsumerState<ApiStockTypeBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final cat = ref.read(catalogProvider);
      if (cat.lensTypes.isEmpty && !cat.isLoading) {
        ref.read(catalogProvider.notifier).getCatalogData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = widget.s;
    final cat = ref.watch(catalogProvider);

    if (cat.isLoading && cat.lensTypes.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: const Center(
          child: LoaderLens(size: 96),
        ),
      );
    }

    // Only the "My products" strip below used these; it is commented out, so they are not worked out on every redraw.
    // final wishItems = ref.watch(wishlistProvider).valueOrNull ?? const [];

    // final apiProducts = <Product>[
    //   for (final w in wishItems)
    //     if (w.id == null || s.wishApi[w.id!.trim()] != false) s.registerApiProduct(wishlistCatalogItem(w), fallbackLensType: LensType.sv),
    // ];
    // if (apiProducts.isEmpty && cat.products.isNotEmpty) {
    //   for (final el in cat.products.take(8)) {
    //     final p = s.registerApiProduct(el, fallbackLensType: LensType.sv);
    //     if (!p.rx) apiProducts.add(p);
    //   }
    // }
    // final quickProducts = apiProducts.isNotEmpty ? apiProducts.where((p) => !p.rx).take(8).toList() : [for (final pid in s.data.meta.favs) s.product(pid)];

    int? countFor(String lt) {
      for (final item in cat.lensTypes) {
        if (appLensTypeOfApi(item.name) == lt && item.count != null) return item.count!;
      }
      return null;
    }

    const cards = [
      (LensType.sv, 'max1_face', 'Single vision', 'Grid: sphere × cylinder'),
      (LensType.kt, 'vishal1_face', 'KT', 'Grid: power × ADD'),
      (LensType.prog, 'kopperx1_face', 'Progressive', 'Grid: power × ADD'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Sec('Choose the lens type', margin: EdgeInsets.only(top: 4, bottom: 8)),
        // Strip(
        //   gap: 10,
        //   padding: const EdgeInsets.only(bottom: 4),
        //   children: [
        //     for (final p in quickProducts)
        //       Pressable(
        //         onTap: () => s.pickProduct(p.id),
        //         child: Container(
        //           width: 104,
        //           height: 162,
        //           padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        //           decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(14), boxShadow: c.e1),
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               ThumbBox(w: 88, h: 72, child: ProductArt(p)),
        //               const SizedBox(height: 6),
        //               Expanded(
        //                 child: Text(
        //                   shortName(p),
        //                   maxLines: 2,
        //                   overflow: TextOverflow.ellipsis,
        //                   style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.2, color: c.ink),
        //                 ),
        //               ),
        //               const SizedBox(height: 2),
        //               Text(typeName[p.ptype] ?? p.ptype, style: TextStyle(fontSize: 10.5, color: c.ink2)),
        //             ],
        //           ),
        //         ),
        //       ),
        //   ],
        // ),
        // const Sec('Or choose the lens type'),
        Gap([
          for (final x in cards)
            PhotoCard(
              title: x.$3,
              sub: x.$4,
              count: () {
                final n = countFor(x.$1);
                if (n != null) return '$n products';
                return cat.isLoading ? 'Loading...' : '';
              }(),
              image: x.$2,
              onTap: () => s.pickStockType(x.$1),
            ),
        ]),
      ],
    );
  }
}

// ---------------------------------------------------------------- product

ScreenView stockPickScreen(BuildContext context, AppState s) {
  final t = s.stype;
  return ScreenView([
    Hd(t != null ? typeName[t]! : 'All products', right: const BagBtn()),
    Transform.translate(
      offset: const Offset(0, -6),
      child: const Muted('Bulk order · choose the product', align: TextAlign.center, margin: EdgeInsets.only(bottom: 4)),
    ),
    SearchBox(initial: s.q, hint: 'Search: opal, photo, 1.67', onChanged: s.setQuery),
    if (t != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Strip(
          bleed: false,
          children: [
            for (final x in const [(LensType.sv, 'Single vision'), (LensType.kt, 'KT'), (LensType.prog, 'Progressive')])
              ChipBtn(x.$2, on: t == x.$1, onTap: () => s.switchStockType(x.$1)),
          ],
        ),
      ),
    ApiStockPickBody(s: s),
  ]);
}

class ApiStockPickBody extends ConsumerStatefulWidget {
  final AppState s;
  const ApiStockPickBody({super.key, required this.s});

  @override
  ConsumerState<ApiStockPickBody> createState() => _ApiStockPickBodyState();
}

class _ApiStockPickBodyState extends ConsumerState<ApiStockPickBody> {
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _pos) {
      _pos?.removeListener(_onScroll);
      _pos?.isScrollingNotifier.removeListener(_onScroll);
      _pos = p;
      _pos?.addListener(_onScroll);
      _pos?.isScrollingNotifier.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_onScroll);
    _pos?.isScrollingNotifier.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final p = _pos;
    if (p == null || !p.hasContentDimensions || !p.isScrollingNotifier.value) return;
    if (p.pixels >= p.maxScrollExtent - 300) {
      ref.read(bulkCatalogProvider(widget.s.stype ?? '').notifier).loadMore();
    }
  }

  /// The list and page after which the search last asked for more.
  (String?, int)? _searched;

  Widget _buildList(AppState s, List<Product> source, {bool isLoadMore = false}) {
    final q = s.q.trim();
    var ps = source.where((p) => !p.rx && (s.stype == null || p.ptype == s.stype)).toList();
    if (q.isNotEmpty) ps = ps.where((p) => lensMatch(p, q)).toList();

    Widget prow(Product p) {
      final fp = s.fromPrice(p);
      return RowCard(
        thumb: ThumbBox(child: ProductArt(p)),
        title: shortName(p),
        sub: '${typeName[p.ptype]} · ${p.lines.length} range${p.lines.length == 1 ? '' : 's'}${s.showPrice && fp != null ? ' · from ${money(fp)}' : ''}',
        chevron: true,
        onTap: () => s.pickProduct(p.id),
      );
    }

    final seenBrands = <String>{};
    final brandOrderList = <String>[
      for (final b in s.brands)
        if (ps.any((p) => p.brand == b) && seenBrands.add(b)) b,
      ...({
        for (final p in ps)
          if (seenBrands.add(p.brand)) p.brand,
      }.toList()
        ..sort()),
    ];
    final groups = [
      for (final b in brandOrderList) (b, ps.where((p) => p.brand == b).toList()),
    ].where((g) => g.$2.isNotEmpty).toList();

    if (ps.isEmpty) {
      if (isLoadMore) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: LoaderLens(size: 84)),
        );
      }
      return const EmptyState('No products', 'Try another word or lens type.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups) ...[
          Sec('${bname(g.$1)} · ${g.$2.length}'),
          Gap([for (final p in g.$2) prow(p)]),
        ],
        if (isLoadMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final fallbackType = s.stype ?? LensType.sv;
    final asyncCatalog = ref.watch(bulkCatalogProvider(s.stype ?? ''));

    return asyncCatalog.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: LoaderLens(size: 84)),
      ),
      error: (_, __) => LoadFailed('the products', onRetry: () => ref.invalidate(bulkCatalogProvider(s.stype ?? ''))),
      data: (page) {
        // The search looks through the pages loaded so far: while something is typed the next pages load too, one
        // after another, so a lens on a later page is found. A page that fails is asked for again on scrolling.
        if (s.q.trim().isNotEmpty && page.hasNextPage && !page.isLoadMore && _searched != (s.stype, page.pageNo)) {
          _searched = (s.stype, page.pageNo);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) ref.read(bulkCatalogProvider(s.stype ?? '').notifier).loadMore();
          });
        }
        final apiList = [
          for (final el in page.items) s.registerApiProduct(el, fallbackLensType: fallbackType),
        ];
        return _buildList(
          s,
          apiList,
          isLoadMore: page.isLoadMore,
        );
      },
    );
  }
}

// ---------------------------------------------------------------- range

ScreenView stockRangeScreen(BuildContext context, AppState s) {
  final pid = s.bulk.pid ?? s.data.meta.repeat;
  final p = s.product(pid);
  return ScreenView([
    const Hd('Choose a range', right: BagBtn()),
    if (p.apiId != null && p.apiId!.trim().isNotEmpty) ApiStockRangeBody(s: s, initialProduct: p) else _buildStockRangeBody(context, s, p),
  ]);
}

Widget _buildStockRangeBody(BuildContext context, AppState s, Product p) {
  final c = context.c;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RowCard(
          thumb: ThumbBox(child: ProductArt(p)),
          title: shortName(p),
          sub: p.name,
        ),
      ),
      const Sec('Stocked ranges'),
      Gap([
        for (var i = 0; i < p.lines.length; i++)
          () {
            final l = p.lines[i];
            final st = s.stock.stockOf(p, i);
            final dim = const ['na', 'soon', 'mto'].contains(st.state);
            final displayPrice = l.price != null ? (p.apiId != null ? l.price! : s.logic.tier(l.price!)) : null;
            return RowCard(
              dim: dim,
              onTap: dim ? null : () => s.pickRange(i),
              titleWidget: Text(
                rg(l.range),
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
              ),
              sub: '${l.read}${l.dia != null ? ' · ${l.dia} mm' : ''}',
              extra: [
                PriceLineText(
                  price: displayPrice != null && s.showPrice ? money(displayPrice) : '',
                  suffix: displayPrice != null && s.showPrice ? ' / pair' : '',
                  tag: StockTag(st),
                ),
              ],
              chevron: true,
            );
          }(),
      ]),
    ],
  );
}

class ApiStockRangeBody extends ConsumerWidget {
  final AppState s;
  final Product initialProduct;
  const ApiStockRangeBody({super.key, required this.s, required this.initialProduct});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetails = ref.watch(productDetailsProvider(initialProduct.apiId!));
    return asyncDetails.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: LoaderLens(size: 84)),
      ),
      error: (_, __) => _buildStockRangeBody(context, s, initialProduct),
      data: (res) {
        final d = res.data;
        final p = d != null ? s.updateProductFromDetails(d, existing: initialProduct) : initialProduct;
        return _buildStockRangeBody(context, s, p);
      },
    );
  }
}

// ---------------------------------------------------------------- power grid

ScreenView gridScreen(BuildContext context, AppState s) {
  final c = context.c;
  final p = s.product(s.bulk.pid!);
  final li = s.bulk.li;
  final l = p.lines[li];
  final gr = s.logic.lineGrid(p, li);
  final g = s.bulk.grid;
  final tot = g.values.fold<double>(0, (a, b) => a + b);
  final e = s.gEye;
  final mul = e == 'H' ? uMul('H', s.unit) : 1;
  final gUnit = e == 'H'
      ? (s.unit == 'pcs' ? 'pieces' : 'pairs')
      : e == 'P'
          ? 'pairs'
          : 'pieces · ${e == 'R' ? 'right' : 'left'} eye';
  String gWord(double q) => e == 'H'
      ? qWord('H', q, unit: s.unit)
      : e == 'P'
          ? qWord('P', q)
          : '${nfmt(q)} piece${q == 1 ? '' : 's'} · ${e == 'R' ? 'right' : 'left'} eye';
  final order = [
    for (final r in gr.rows)
      for (final col in gr.cols)
        if ((g[gridKey(r, col)] ?? 0) > 0) gridKey(r, col),
  ];
  final sel = s.bulk.sel;
  final wished = s.wishR.contains('${p.id}:$li');
  return ScreenView(
    [
      Hd(shortName(p), right: const BagBtn()),
      // 5 Nov: each range tab keeps its quantities and shows their total
      Bleed(
        child: RangeTabs(
          p: p,
          li: li,
          onTap: s.rangeTab,
          badge: (i) {
            final q = i == li ? tot : AppState.bulkTot(s.bulk.grids[i]);
            return q > 0 ? nfmt(q * mul) : null;
          },
          soon: true,
          priceFactor: (p.ptype == LensType.prog ? e != 'P' : s.unit == 'pcs') ? 0.5 : 1.0,
        ),
      ),
      if (p.ptype == LensType.prog) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Seg(items: const [('P', 'BE · both eyes'), ('R', 'Right eye'), ('L', 'Left eye')], value: s.bulk.eye, onTap: s.setBulkEye),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text('QUANTITIES IN', style: AppText.eyebrow(c).copyWith(fontSize: 11)),
              const SizedBox(width: 14),
              Text(
                e == 'P' ? 'Pairs' : 'Pieces · ${e == 'R' ? 'right eye' : 'left eye'}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.ink),
              ),
            ],
          ),
        ),
      ] else
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: UnitSwitch(unit: s.unit, onUnit: s.setUnit, label: 'Quantities in'),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Range '),
                    TextSpan(
                      text: rg(l.range),
                      style: TextStyle(fontWeight: FontWeight.w700, color: c.ink, fontFeatures: kTabular),
                    ),
                  ],
                ),
                style: AppText.small(c),
              ),
            ),
            FavBtn(on: wished, onText: 'Range saved', offText: 'Save range', margin: EdgeInsets.zero, onTap: () => s.toggleWishRange(p.id, li)),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: DefaultTextStyle.merge(
          style: TextStyle(fontSize: 12, color: c.ink2, height: 1.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.read),
              if (gr.sm != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [CodeBadge(gr.sm!, size: 11), Text(" Standard grid ${gr.smt}: greyed cells are outside this product's range.")],
                  ),
                ),
            ],
          ),
        ),
      ),
      PowerGridView(
        key: ValueKey('grid-${p.id}-$li-$e-${s.unit}'),
        s: s,
        p: p,
        li: li,
        gr: gr,
        values: g,
        mul: mul,
        onSelect: s.gridSelect,
        onType: s.gridType,
      ),
      GridLegend(api: p.apiId != null),
      SelectedBox(
        p: p,
        li: li,
        k: sel,
        title: 'Selected box',
        qtyWord: sel != null && (g[sel] ?? 0) > 0 ? gWord(g[sel]!) : '',
        st: sel != null && s.showQuantity ? s.stock.cellStock(p, li, sel) : null,
        power: sel != null ? s.logic.cellPower(p, sel) : null,
        empty: 'Its power shows here',
      ),
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(children: [Btn('Clear', ghost: true, onTap: tot > 0 ? s.gridClear : null)]),
      ),
      if (order.isNotEmpty) ...[
        Sec('In this grid · ${order.length} power${order.length == 1 ? '' : 's'}'),
        Gap([
          for (final k in order)
            RowCard(
              titleWidget: Text(
                powerTxt(s.logic.cellPower(p, k), p.ptype),
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
              ),
              extra: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: gWord(g[k]!)),
                      if (s.stock.cellStock(p, li, k).state == 'zero' && s.showQuantity)
                        TextSpan(
                          text: p.apiId != null ? ' · sold out' : ' · pre-order',
                          style: TextStyle(fontWeight: FontWeight.w700, color: c.warn),
                        ),
                    ],
                  ),
                  style: AppText.small(c),
                ),
              ],
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PowBtn(s.cellCode(k)),
                  IconBtn(Ic.trash, size: 18, label: 'Remove', onTap: () => s.gridRemove(k)),
                ],
              ),
            ),
        ]),
      ],
      const Muted(
        "Tap a box and type the quantity with the phone's number keyboard; Next on the keyboard moves to the next box. Hatched: not in this range.",
        margin: EdgeInsets.only(top: 10),
      ),
    ],
    foot: () {
      // 5 Nov: the footer counts every range with quantities
      final all = s.bulkAll;
      final allTot = all.fold<double>(0, (a, x) => a + AppState.bulkTot(x.$2));
      final val = all.fold<double>(0, (a, x) {
        final q = AppState.bulkTot(x.$2);
        final unitPrice = p.apiId != null ? (p.lines[x.$1].price ?? 0) : s.logic.tier(p.lines[x.$1].price ?? 0);
        return a + (e == 'R' || e == 'L' ? q / 2 : q) * unitPrice;
      });
      final nr = all.length;
      return Expanded(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: nfmt(allTot * mul),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                        ),
                        TextSpan(
                          text: ' $gUnit${nr > 1 ? ' · $nr ranges' : ''}',
                          style: TextStyle(fontSize: 12, color: c.ink2),
                        ),
                      ],
                    ),
                  ),
                  if (s.showPrice)
                    Text(
                      money(val),
                      style: TextStyle(fontSize: 12, color: c.ink2, fontFeatures: kTabular),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (s.allowCart)
              _BulkAddBtn(
                s: s,
                p: p,
                label: nr > 1 ? 'Add $nr ranges to cart' : 'Add to cart',
                enabled: allTot > 0,
              ),
          ],
        ),
      );
    }(),
  );
}

class _BulkAddBtn extends ConsumerWidget {
  final AppState s;
  final Product p;
  final String label;
  final bool enabled;
  const _BulkAddBtn({required this.s, required this.p, required this.label, required this.enabled});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Btn(
      label,
      expand: false,
      minWidth: 170,
      loading: s.adding,
      onTap: enabled ? () => addGridToCart(ref, s, p) : null,
    );
  }
}

/// Bulk grid Add to cart: sends every filled grid cell of an API product to
/// POST /customer/order/add-to-cart with `order_type: 'bulk'`, then runs [AppState.addGrid].
Future<void> addGridToCart(WidgetRef ref, AppState s, Product p) async {
  if (s.bulkAll.isEmpty) return;
  final rawId = p.apiId?.trim();
  if (rawId == null || rawId.isEmpty) {
    s.addGrid();
    return;
  }
  if (rawId.contains('|')) {
    s.toast('This lens cannot be ordered from the app yet.');
    return;
  }
  final e = s.gEye;
  final mul = e == 'H' ? uMul('H', s.unit) : 1;
  final itemUnit = (e == 'H' && s.unit == 'pcs') || e == 'R' || e == 'L' ? 'piece' : 'pair';
  final hasAxisAdd = p.ptype != LensType.sv;
  final items = <AddToCartBodyItem>[];

  for (final (_, gridMap) in s.bulkAll) {
    gridMap.forEach((k, q) {
      if (!(q > 0)) return;
      final cellRx = s.logic.cellPower(p, k);
      final rawQty = double.parse((q * mul).toStringAsFixed(1));
      final quantity = rawQty == rawQty.roundToDouble() ? rawQty.toInt() : rawQty;
      items.add(
        AddToCartBodyItem(
          productId: rawId,
          sph: cellRx.sph,
          cyl: cellRx.cyl,
          axis: hasAxisAdd && cellRx.cyl != 0 ? cellRx.axis : null,
          add: hasAxisAdd ? cellRx.add : null,
          quantity: quantity,
          unit: itemUnit,
          eye: e == 'R' || e == 'L' ? e : null,
        ),
      );
    });
  }

  if (items.isEmpty) {
    s.addGrid();
    return;
  }
  FocusManager.instance.primaryFocus?.unfocus(); // closes the keyboard, so no box changes while it is being sent

  await sendToCart(
    ref,
    s,
    () async {
      final service = ref.read(authServiceProvider);
      await removeEditedGrid(service, s); // opened with Edit in the cart: the old quantities go first
      await postCartItems(service, items: items, unit: itemUnit, orderType: s.bulk.grp ?? (s.via == 'parcel' ? 'parcel' : 'bulk'));
    },
    s.addGrid,
  );
}
