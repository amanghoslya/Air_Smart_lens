import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Screens/Home_Screen/Provider/OrderListProvider.dart';
import '../../Screens/Home_Screen/Provider/RxOrderProvider.dart';
import '../../Screens/Home_Screen/Provider/cartListProvider.dart';
import '../../Screens/Home_Screen/Provider/checkoutOptionsProvider.dart';
import '../../Screens/Home_Screen/Provider/checkoutProvider.dart';
import '../../Screens/Home_Screen/Provider/deleteSavedProvider.dart';
import '../../Screens/Home_Screen/Provider/getSaveLetterProvider.dart';
import '../../Screens/Home_Screen/Provider/moveToCartProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/BodyModel/CheckoutBodyModel.dart';
import '../../core/Data/responseModel/AddToCartListResModel.dart' as cart_api;
import '../../core/Data/responseModel/OrderListResModel.dart' hide Data;
import '../../core/Data/responseModel/RxOrderResModel.dart' as rx_res;
import '../../core/Data/responseModel/catalogResModel.dart' as catalog_res;
import '../../core/Network/paged_list.dart';
import 'order_detail_view_screen.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../core/js_compat.dart';
import '../../core/models.dart';
import '../../core/quantity.dart';
import '../../services/get_profile_provider.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../art.dart';
import '../icons.dart';
import '../lens3d.dart';
import '../parts.dart';
import '../sheets.dart';
import '../shell.dart';
import '../theme.dart';
import '../page_end_loader.dart';
import '../widgets.dart';
import 'parcel_screens.dart' show typeName;

/// Maps API-synced CartLines to their server cart item `_id`(s) for remove-from-cart.
final Map<CartLine, List<String>> _apiCartItemIds = {};

Future<void> _removeCartItemsFromApi(
  BuildContext context,
  AppState s, {
  required List<int> indices,
  required VoidCallback onLocalRemove,
}) async {
  final ids = <String>[];
  final lines = <CartLine>[];
  for (final idx in indices) {
    if (idx < 0 || idx >= s.cart.length) continue;
    final line = s.cart[idx];
    lines.add(line);
    final apiIds = _apiCartItemIds[line];
    if (apiIds != null && apiIds.isNotEmpty) {
      ids.addAll(apiIds.where((id) => id.isNotEmpty));
    }
  }
  if (ids.isEmpty) {
    for (final line in lines) {
      _apiCartItemIds.remove(line);
    }
    onLocalRemove();
    return;
  }
  if (s.loader != null) return;
  final container = ProviderScope.containerOf(context, listen: false);
  s.showLoader('Removing...', null);
  try {
    final res = await container.read(authServiceProvider).removeFromCartData(itemIds: ids);
    s.hideLoader();
    if (res.error == true) {
      s.toast(res.message ?? 'Could not remove item from cart.');
      return;
    }
    for (final line in lines) {
      _apiCartItemIds.remove(line);
    }
    onLocalRemove();
    container.invalidate(cartListProvider);
    s.toast(res.message ?? 'Removed from cart');
  } catch (e) {
    s.hideLoader();
    s.toast('Could not remove item: $e');
  }
}

Future<void> _saveForLaterFromApi(
  BuildContext context,
  AppState s,
  int index, {
  String choice = 'save_for_later',
}) async {
  if (index < 0 || index >= s.cart.length) return;
  if (s.loader != null) return;
  final line = s.cart[index];
  final container = ProviderScope.containerOf(context, listen: false);
  s.showLoader('Saving for later...', null);
  try {
    var apiIds = _apiCartItemIds[line];
    var apiId = (apiIds != null && apiIds.isNotEmpty) ? apiIds.first : null;
    if (apiId == null || apiId.isEmpty) {
      final cartRes = await container.read(cartListProvider.future);
      apiIds = _apiCartItemIds[line];
      apiId = (apiIds != null && apiIds.isNotEmpty) ? apiIds.first : null;
      if ((apiId == null || apiId.isEmpty) && index < s.cart.length) {
        final fallbackIds = _apiCartItemIds[s.cart[index]];
        apiId = (fallbackIds != null && fallbackIds.isNotEmpty) ? fallbackIds.first : null;
      }
      if (apiId == null || apiId.isEmpty) {
        final items = cartRes.data?.items ?? const [];
        for (final it in items) {
          if (it.id != null && it.id!.isNotEmpty && it.productId == line.pid) {
            apiId = it.id;
            break;
          }
        }
      }
    }
    if (apiId == null || apiId.isEmpty) {
      s.hideLoader();
      s.saveForLater(index);
      return;
    }
    final res = await container.read(authServiceProvider).saveForLaterData(itemId: apiId, choice: choice);
    s.hideLoader();
    if (res.error == true) {
      s.toast(res.message ?? 'Could not save this item for later.');
      return;
    }
    s.saveForLater(index);
    container.invalidate(cartListProvider);
    container.invalidate(getSaveLetterProvider);
    s.toast(res.message ?? 'Saved for later');
  } catch (e) {
    s.hideLoader();
    s.toast('Could not save for later: $e');
  }
}

/// `sumLine(c)`: title and one-line summary of a cart line.
({String t, String m, Product? p}) sumLine(AppState s, CartLine c) {
  if (c.kind == 'rxreq') {
    final lt = c.lt!;
    return (
      t: 'RX request · ${typeName[lt]}',
      m: (c.rxL != null ? 'R ${powerTxt(c.rx, lt)} · L ${powerTxt(c.rxL!, lt)}' : powerTxt(c.rx, lt)) +
          (c.ref.isNotEmpty ? ' · ${c.ref}' : '') +
          (c.pref.isNotEmpty ? ' · ${c.pref}' : ''),
      p: null,
    );
  }
  final p = s.product(c.pid!);
  if (c.kind == 'grid') {
    final l = p.lines[c.li];
    final e = c.eye == 'R'
        ? ' · right eye'
        : c.eye == 'L'
            ? ' · left eye'
            : '';
    return (t: shortName(p), m: 'Bulk$e · ${rg(l.range)}${l.dia != null ? ' · ${l.dia} mm' : ''} · ${c.cells} powers', p: p);
  }
  return (
    t: shortName(p),
    m: '${typeName[p.ptype]} · ${c.rxL != null ? 'R ${powerTxt(c.rx, p.ptype)} · L ${powerTxt(c.rxL!, p.ptype)}' : powerTxt(c.rx, p.ptype)}'
        '${c.stock == 'mto' ? ' · made to order' : ''}${c.ref.isNotEmpty ? ' · ${c.ref}' : ''}',
    p: p,
  );
}

/// `lineHead(c)`: the lens type and range under a cart line's name (5 Nov).
String lineHead(AppState s, CartLine c) {
  if (c.kind == 'rxreq') return sumLine(s, c).m;
  final p = s.product(c.pid!);
  final l = p.lines[c.li];
  return '${typeName[p.ptype]} · range ${rg(l.range)}${l.dia != null ? ' · ${l.dia} mm' : ''}'
      '${c.kind == 'grid' && c.eye == 'R' ? ' · right eye' : c.kind == 'grid' && c.eye == 'L' ? ' · left eye' : ''}'
      '${c.stock == 'mto' ? ' · made to order' : ''}${c.ref.isNotEmpty ? ' · ${c.ref}' : ''}';
}

/// `powTable(c, i)` rows: every power of a cart line with its quantity and price (5 Nov).
List<(String, String, double?)> powRows(AppState s, CartLine c) {
  if (c.kind == 'rxreq') {
    return [
      (c.rxL != null ? 'R ${powerTxt(c.rx, c.lt!)}\nL ${powerTxt(c.rxL!, c.lt!)}' : powerTxt(c.rx, c.lt!), '${nfmt(c.qty)} pair${c.qty == 1 ? '' : 's'}', null),
    ];
  }
  final p = s.product(c.pid!);
  if (c.kind == 'one') {
    final qR = c.qR, qL = c.qL;
    final unitR = (p.apiId != null ? (p.lines[c.li].price ?? 0) : s.logic.tier(p.lines[c.li].price ?? 0)) / 2;
    final unitL = (p.apiId != null ? (p.lines[c.liL ?? c.li].price ?? 0) : s.logic.tier(p.lines[c.liL ?? c.li].price ?? 0)) / 2;
    if (c.rxL != null || (p.ptype == LensType.prog && qR != qL)) {
      return [
        if (qR > 0) (powerTxt(c.rx, p.ptype), 'R · ${nfmt(qR)} lens${qR == 1 ? '' : 'es'}', qR * unitR),
        if (qL > 0) (powerTxt(c.rxL ?? c.rx, p.ptype), 'L · ${nfmt(qL)} lens${qL == 1 ? '' : 'es'}', qL * unitL),
      ];
    }
    return [(powerTxt(c.rx, p.ptype), lineQtyTxt(c), c.qty * c.price)];
  }
  final per = c.eye == 'P' ? 1.0 : 0.5;
  final rows = [for (final e in c.grid.entries) (e.value, s.logic.cellPower(p, e.key))]..sort((a, b) {
      final x = b.$2.sph.compareTo(a.$2.sph);
      if (x != 0) return x;
      final y = a.$2.cyl.compareTo(b.$2.cyl);
      return y != 0 ? y : a.$2.add.compareTo(b.$2.add);
    });
  return [
    for (final (q, x) in rows)
      (powerTxt(x, p.ptype), c.eye == 'P' ? '${nfmt(q)} pair${q == 1 ? '' : 's'}' : '${nfmt(q)} lens${q == 1 ? '' : 'es'}', q * per * c.price),
  ];
}

class _PowTable extends StatelessWidget {
  final CartLine line;
  final int i;
  const _PowTable(this.line, this.i);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = context.c;
    final rows = powRows(s, line);
    const cap = 4;
    final open = s.cexp.contains(i);
    final show = open ? rows : rows.take(cap).toList();
    TextStyle st({bool head = false, bool bold = false}) => TextStyle(
          fontSize: head ? 10.5 : 12.5,
          fontWeight: head || bold ? FontWeight.w600 : FontWeight.w400,
          letterSpacing: head ? .5 : 0,
          color: head ? c.ink2 : c.ink,
          fontFeatures: kTabular,
        );
    Widget row(String a, String b, String v, {bool head = false, bool total = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: head || total ? c.sunk : null,
            border: head ? null : Border(top: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 17,
                child: Text(
                  a,
                  style: st(head: head, bold: total),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 10,
                child: Text(
                  b,
                  style: st(head: head, bold: total),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                v,
                textAlign: TextAlign.right,
                style: st(head: head, bold: true),
              ),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (line.kind != 'rxreq') row('POWER', 'QTY', s.showPrice ? 'PRICE' : '', head: true),
          for (final r in show) row(r.$1, r.$2, r.$3 == null ? (s.showPrice ? 'Price on call' : '') : s.pr(r.$3!)),
          if (rows.length > cap)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              alignment: Alignment.centerLeft,
              child: LinkBtn(open ? 'Show fewer' : 'Show all ${rows.length} powers', size: 12, onTap: () => s.toggleCexp(i)),
            ),
          if (line.kind != 'rxreq' && (rows.length > 1 || line.kind == 'grid'))
            row(
              '${rows.length} power${rows.length == 1 ? '' : 's'}',
              line.kind == 'grid' && line.eye != 'P' ? '${nfmt(line.lenses ?? 0)} lenses' : '${nfmt(line.qty)} pair${line.qty == 1 ? '' : 's'}',
              s.pr(line.qty * line.price),
              total: true,
            ),
        ],
      ),
    );
  }
}

/// Order as: Parcel / Bulk, for a line added from a brand, search, favourites, Shop by range or a product page.
class _AssignRow extends StatelessWidget {
  final int i;
  final String g;
  const _AssignRow(this.i, this.g);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = context.c;
    Widget opt(String v, String l) {
      final on = g == v;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        button: true,
        label: l,
        child: GestureDetector(
          onTap: on ? null : () => s.setLineGroup(i, v),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: on ? c.ink : c.line, width: on ? 1.5 : 1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: on ? c.ink : c.ink2, width: 1.5),
                  ),
                  padding: const EdgeInsets.all(2.5),
                  child: on
                      ? DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink),
                        )
                      : null,
                ),
                const SizedBox(width: 7),
                Text(
                  l,
                  style: TextStyle(fontSize: 12.5, fontWeight: on ? FontWeight.w600 : FontWeight.w400, color: c.ink),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          Text('Order as', style: TextStyle(fontSize: 12.5, color: c.ink2)),
          opt('parcel', 'Parcel'),
          opt('bulk', 'Bulk'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- cart

/// The cart (5 Nov): two groups, Parcel order and Bulk order, each checked out on its own; All / Parcel / Bulk at
/// the top; every line shows its powers; Order as on free lines; Save for later.
class _SavedForLaterSection extends ConsumerStatefulWidget {
  final AppState s;
  const _SavedForLaterSection({required this.s});

  @override
  ConsumerState<_SavedForLaterSection> createState() => _SavedForLaterSectionState();
}

class _SavedForLaterSectionState extends ConsumerState<_SavedForLaterSection> {
  final Set<String> _busyIds = {};
  final Set<String> _removedIds = {};

  Future<void> _moveToCart(String savedId) async {
    if (_busyIds.contains(savedId)) return;
    setState(() => _busyIds.add(savedId));
    try {
      final res = await ref.read(moveToCartProvider(savedId).future);
      if (!mounted) return;
      if (res.error == true) {
        setState(() => _busyIds.remove(savedId));
        widget.s.toast(res.message ?? 'Could not move to cart');
        return;
      }
      setState(() {
        _busyIds.remove(savedId);
        _removedIds.add(savedId);
      });
      _apiCartItemIds.clear();
      widget.s.cart.clear();
      ref.invalidate(getSaveLetterProvider);
      ref.invalidate(cartListProvider);
      widget.s.refresh();
      widget.s.toast(res.message ?? 'Moved to cart');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyIds.remove(savedId));
      widget.s.toast('Could not move to cart');
    }
  }

  Future<void> _deleteSaved(String savedId) async {
    if (_busyIds.contains(savedId)) return;
    setState(() => _busyIds.add(savedId));
    try {
      final res = await ref.read(deleteSavedProvider(savedId).future);
      if (!mounted) return;
      if (res.error == true) {
        setState(() => _busyIds.remove(savedId));
        widget.s.toast(res.message ?? 'Could not remove saved item');
        return;
      }
      setState(() {
        _busyIds.remove(savedId);
        _removedIds.add(savedId);
      });
      ref.invalidate(getSaveLetterProvider);
      widget.s.toast(res.message ?? 'Removed from saved for later');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyIds.remove(savedId));
      widget.s.toast('Could not remove saved item');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final savedAsync = ref.watch(getSaveLetterProvider);
    final res = savedAsync.valueOrNull;
    if (res == null) return const SizedBox.shrink();

    final items = (res.data?.list ?? const []).where((e) => e.id == null || !_removedIds.contains(e.id)).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Sec('Saved for later · ${items.length}', margin: const EdgeInsets.only(top: 22, bottom: 8)),
        Gap([
          for (final item in items)
            () {
              final savedId = item.id ?? '';
              final isBusy = savedId.isNotEmpty && _busyIds.contains(savedId);
              final orderLabel = (item.orderType ?? '').toLowerCase() == 'bulk' ? 'Bulk' : 'Parcel';
              final powerText = (item.power != null && item.power!.trim().isNotEmpty) ? item.power!.trim() : (item.rangeLabel ?? '');
              final qtyText = item.qty != null ? '${item.qty! % 1 == 0 ? item.qty!.toInt() : item.qty} ${item.qtyUnit ?? item.unit ?? ''}'.trim() : '';
              final subParts = [
                orderLabel,
                if (powerText.isNotEmpty) powerText,
                if (qtyText.isNotEmpty) qtyText,
              ];
              return Opacity(
                opacity: isBusy ? .55 : .85,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
                  child: Row(
                    children: [
                      ThumbBox(
                        w: 52,
                        h: 52,
                        child: (item.brandImage != null && item.brandImage!.isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item.brandImage!,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => SvgIcon(Ic.rx, size: 22, color: c.ink2),
                                ),
                              )
                            : SvgIcon(Ic.rx, size: 22, color: c.ink2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name ?? item.productCode ?? 'Saved item',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink),
                            ),
                            Text(
                              subParts.join(' · '),
                              style: TextStyle(fontSize: 11.5, color: c.ink2),
                            ),
                            const SizedBox(height: 4),
                            LinkBtn(
                              isBusy ? 'Moving...' : 'Move to cart',
                              size: 12.5,
                              onTap: isBusy || savedId.isEmpty ? () {} : () => _moveToCart(savedId),
                            ),
                          ],
                        ),
                      ),
                      if (isBusy)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                          ),
                        )
                      else
                        IconBtn(
                          Ic.trash,
                          size: 18,
                          label: 'Remove',
                          onTap: savedId.isEmpty ? () {} : () => _deleteSaved(savedId),
                        ),
                    ],
                  ),
                ),
              );
            }(),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
          child: Text(
            'Saved lines are not ordered. Stock is checked again when you move them back.',
            style: AppText.small(c),
          ),
        ),
      ],
    );
  }
}

ScreenView cartScreen(BuildContext context, AppState s) {
  final c = context.c;
  final groups = s.cartGroups;
  final both = groups.parcel.isNotEmpty && groups.bulk.isNotEmpty;
  final view = s.cartView;
  void edit(int i) {
    if (s.cart[i].kind == 'grid') {
      s.editGridLine(i);
    } else {
      showQtySheet(context, i);
    }
  }

  Widget item(int i) {
    final x = s.cart[i];
    final sl = sumLine(s, x);
    final av = s.logic.lineAvail(x);
    final sh = av < x.qty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ThumbBox(
                w: 56,
                h: 56,
                child: sl.p != null ? ProductArt(sl.p!, li: x.li) : SvgIcon(Ic.rx, size: 22, color: c.ink2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sl.t,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.25, color: c.ink),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(lineHead(s, x), style: TextStyle(fontSize: 11.5, color: c.ink2)),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (x.kind != 'rxreq') IconBtn(Ic.edit, size: 18, label: 'Edit', onTap: () => edit(i)),
                  if (x.kind == 'one' && x.stock != 'mto') PowBtn(s.cartCode(x)),
                  IconBtn(
                    Ic.trash,
                    size: 18,
                    label: 'Remove',
                    onTap: () => _removeCartItemsFromApi(
                      context,
                      s,
                      indices: [i],
                      onLocalRemove: () => s.removeLine(i),
                    ),
                  ),
                ],
              ),
            ],
          ),
          _PowTable(x, i),
          if (x.free) _AssignRow(i, x.group),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: LinkBtn('Save for later', size: 12.5, onTap: () => _saveForLaterFromApi(context, s, i)),
            ),
          ),
          if (sh)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(color: c.warnSoft, borderRadius: BorderRadius.circular(10)),
              child: DefaultTextStyle.merge(
                style: TextStyle(fontSize: 12.5, color: c.warn),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You ordered ${nfmt(x.qty)} pair${x.qty == 1 ? '' : 's'}; ${av > 0 ? '${nfmt(av)} ${av == 1 ? 'is' : 'are'} available' : 'none are available right now'}.',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (av > 0) _OutlineSmall('Order ${nfmt(av)}', () => s.takeAvailable(i)),
                        _OutlineSmall('Change quantity', () => edit(i)),
                        _OutlineSmall('Remove', () => s.removeLine(i)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget group(String g, String title, String sub) {
    final idx = g == 'parcel' ? groups.parcel : groups.bulk;
    if (idx.isEmpty) return const SizedBox.shrink();
    final lines = idx.map((i) => s.cart[i]).toList();
    final t = AppState.groupTotals(lines);
    final shortTot = lines.fold<double>(0, (a, x) => a + (x.qty - s.logic.lineAvail(x)));
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink),
                      ),
                      Text('$sub · ${idx.length} item${idx.length == 1 ? '' : 's'}', style: TextStyle(fontSize: 12, color: c.ink2)),
                    ],
                  ),
                ),
                if (s.showPrice)
                  Text(
                    money(t.v),
                    style: TextStyle(fontWeight: FontWeight.w700, color: c.ink, fontFeatures: kTabular),
                  ),
              ],
            ),
          ),
          Gap([for (final i in idx) item(i)]),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tots([
              TotRow('${nfmt(t.n)} pair${t.n == 1 ? '' : 's'}', s.pr(t.v)),
              if (lines.any((x) => x.kind == 'rxreq')) const TotRow('RX requests', 'Price on call'),
            ]),
          ),
          if (shortTot > 0)
            NoteBox.text(
              'If you order now, short lines go with what is available and the remaining ${nfmt(shortTot)} pair${shortTot == 1 ? '' : 's'} ${shortTot == 1 ? 'is' : 'are'} cancelled.',
              kind: 'warn',
            ),
          if (both && view == 'all')
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Btn('Check out $g order · ${idx.length} item${idx.length == 1 ? '' : 's'}', onTap: () => s.toCheckout(g)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  final saved = [
    _SavedForLaterSection(s: s),
  ];

  final one = view != 'all'
      ? view
      : !both
          ? (groups.parcel.isNotEmpty ? 'parcel' : 'bulk')
          : null;
  return ScreenView(
    [
      Hd(
        'Your cart (${s.cart.length})',
        right: s.cart.isNotEmpty
            ? LinkBtn(
                'Clear all',
                onTap: () => _removeCartItemsFromApi(
                  context,
                  s,
                  indices: [for (var i = 0; i < s.cart.length; i++) i],
                  onLocalRemove: s.clearCart,
                ),
              )
            : null,
      ),
      if (s.cart.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Seg(
            items: [('all', 'All ${s.cart.length}'), ('parcel', 'Parcel ${groups.parcel.length}'), ('bulk', 'Bulk ${groups.bulk.length}')],
            value: view,
            onTap: s.setCview,
            disabled: (v) => v == 'parcel' ? groups.parcel.isEmpty : v == 'bulk' && groups.bulk.isEmpty,
          ),
        ),
        if (both && view == 'all')
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
            child: Text('Parcel and bulk orders are placed separately. Check out the one you want; the other stays in the cart.', style: AppText.small(c)),
          ),
        if (view != 'bulk') group('parcel', 'Parcel order', 'By courier, small quantities'),
        if (view != 'parcel') group('bulk', 'Bulk order', 'Stock order, box quantities'),
      ] else
        _CartApiItemsSection(s: s, savedNotEmpty: s.saved.isNotEmpty),
      ...saved,
    ],
    foot: s.cart.isNotEmpty
        ? Expanded(
            child: Row(
              children: [
                Btn('Add more', ghost: true, onTap: s.addMore),
                if (one != null) ...[const SizedBox(width: 10), Btn('Check out $one order', onTap: () => s.toCheckout(one))],
              ],
            ),
          )
        : Btn('Go to Shop', onTap: s.shopTab),
  );
}

class _CartApiItemsSection extends ConsumerStatefulWidget {
  final AppState s;
  final bool savedNotEmpty;
  const _CartApiItemsSection({required this.s, required this.savedNotEmpty});

  @override
  ConsumerState<_CartApiItemsSection> createState() => _CartApiItemsSectionState();
}

class _CartApiItemsSectionState extends ConsumerState<_CartApiItemsSection> {
  bool _synced = false;

  void _syncToLocalCart(List<cart_api.Item> items) {
    if (_synced || items.isEmpty) return;
    _synced = true;
    final s = widget.s;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || s.cart.isNotEmpty) return;
      final bulkGroups = <String, List<cart_api.Item>>{};
      final parcelItems = <cart_api.Item>[];
      for (final item in items) {
        if (item.orderType.toLowerCase() == 'bulk') {
          final eye = item.eye?.toString().toUpperCase();
          final eyeKey = (eye == 'R' || eye == 'L') ? eye! : 'P';
          final key = '${item.productId.id}|$eyeKey';
          bulkGroups.putIfAbsent(key, () => []).add(item);
        } else {
          parcelItems.add(item);
        }
      }

      for (final groupItems in bulkGroups.values) {
        final first = groupItems.first;
        final eye = first.eye?.toString().toUpperCase();
        final gridEye = (eye == 'R' || eye == 'L') ? eye! : 'P';
        final p = first.productId;
        final grid = <String, double>{};
        var totalLineAmount = 0.0;
        var totalGridQty = 0.0;
        final isSv = p.lensType.toLowerCase().contains('single');

        for (final item in groupItems) {
          final axisVal = item.axis is num ? (item.axis as num).toInt() : 0;
          final addVal = item.add is num ? (item.add as num).toDouble() : 0.0;
          final cellKey = isSv
              ? '${item.sph}|${item.cyl}'
              : '${item.sph}/${item.cyl}${axisVal > 0 ? '@$axisVal' : ''}|$addVal';
          final double qty;
          if (gridEye == 'R' || gridEye == 'L') {
            qty = item.quantity.toDouble();
          } else if (item.unit.toLowerCase() == 'piece') {
            qty = item.quantity / 2.0;
          } else {
            qty = item.quantity.toDouble();
          }
          grid[cellKey] = (grid[cellKey] ?? 0) + qty;
          totalGridQty += qty;
          totalLineAmount += item.lineTotal.toDouble();
        }

        final totalPairs = (gridEye == 'R' || gridEye == 'L') ? totalGridQty / 2.0 : totalGridQty;
        final apiCustomerPrice = (totalLineAmount > 0 && totalPairs > 0)
            ? (totalLineAmount / totalPairs)
            : (first.unit.toLowerCase() == 'piece'
                ? (first.unitPrice * 2).toDouble()
                : first.unitPrice.toDouble());

        final el = catalog_res.ListElement(
          id: p.id,
          brand: p.brand,
          brandImage: first.brandImage.isNotEmpty ? first.brandImage : p.brandImage,
          index: p.index,
          base: p.base,
          coating: p.coating,
          lensType: p.lensType,
          diameter: p.diameter,
          productCode: p.productCode,
          customerPrice: apiCustomerPrice,
          available: first.stock.status.toLowerCase() != 'out',
        );
        final prod = s.registerApiProduct(el, fallbackLensType: LensType.sv);
        final line = s.logic.makeGridLine(prod.id, 0, grid, eye: gridEye);
        if (line != null) {
          line.grp = 'bulk';
          _apiCartItemIds[line] = groupItems.map((e) => e.id).where((id) => id.isNotEmpty).toList();
          s.cart.add(line);
        }
      }

      for (final item in parcelItems) {
        final eye = item.eye?.toString().toUpperCase();
        final double qR;
        final double qL;
        if (eye == 'R') {
          qR = item.quantity.toDouble();
          qL = 0;
        } else if (eye == 'L') {
          qR = 0;
          qL = item.quantity.toDouble();
        } else if (item.unit.toLowerCase() == 'piece') {
          qR = item.quantity / 2.0;
          qL = item.quantity / 2.0;
        } else {
          qR = item.quantity.toDouble();
          qL = item.quantity.toDouble();
        }
        final totalPairs = (qR + qL) / 2.0;
        final apiCustomerPrice = (item.lineTotal > 0 && totalPairs > 0)
            ? (item.lineTotal / totalPairs).toDouble()
            : (item.unit.toLowerCase() == 'piece'
                ? (item.unitPrice * 2).toDouble()
                : item.unitPrice.toDouble());
        final p = item.productId;
        final el = catalog_res.ListElement(
          id: p.id,
          brand: p.brand,
          brandImage: item.brandImage.isNotEmpty ? item.brandImage : p.brandImage,
          index: p.index,
          base: p.base,
          coating: p.coating,
          lensType: p.lensType,
          diameter: p.diameter,
          productCode: p.productCode,
          customerPrice: apiCustomerPrice,
          available: item.stock.status.toLowerCase() != 'out',
        );
        final prod = s.registerApiProduct(el, fallbackLensType: LensType.sv);
        final axisVal = item.axis is num ? (item.axis as num).toInt() : 0;
        final addVal = item.add is num ? (item.add as num).toDouble() : 0.0;
        final rx = Rx(sph: item.sph, cyl: item.cyl, axis: axisVal, add: addVal);
        final match = Match(p: prod, li: 0, liL: 0, uR: rx, uL: null, mto: prod.rx);
        final line = s.logic.makeLine(match, qR, qL, asked: rx, askedL: null)..grp = 'parcel';
        _apiCartItemIds[line] = [item.id];
        s.cart.add(line);
      }
      s.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final cartAsync = ref.watch(cartListProvider);

    return cartAsync.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoaderLens(size: 72),
              const SizedBox(height: 12),
              Text('Loading cart...', style: TextStyle(fontSize: 13.5, color: c.ink2)),
            ],
          ),
        ),
      ),
      error: (e, st) {
        log(st.toString());
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load cart items',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
              ),
              const SizedBox(height: 6),
              Text(
                e.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: c.ink2),
              ),
              const SizedBox(height: 12),
              SBtn('Retry', onTap: () {
                _synced = false;
                ref.invalidate(cartListProvider);
              }),
            ],
          ),
        );
      },
      data: (res) {
        final items = res.data.items;
        if (items.isEmpty) {
          return EmptyState(
            'Your cart is empty',
            widget.savedNotEmpty ? 'Your saved lines are below.' : 'Start a parcel or bulk order from Shop.',
          );
        }
        _syncToLocalCart(items);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LoaderLens(size: 72),
                const SizedBox(height: 12),
                Text('Loading cart...', style: TextStyle(fontSize: 13.5, color: c.ink2)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CheckoutSelection {
  static bool useNewAddress = false;
  static String shipName = '';
  static String shipPhone = '';
  static String shipAddress = '';
  static String shipCity = '';
  static String shipState = '';
  static String shipPincode = '';
  static String courier = '';
  static String courierMode = '';

  static void reset() {
    useNewAddress = false;
    shipName = '';
    shipPhone = '';
    shipAddress = '';
    shipCity = '';
    shipState = '';
    shipPincode = '';
    courier = '';
    courierMode = '';
  }
}

class _CheckoutDeliverySection extends ConsumerStatefulWidget {
  final bool stock;
  const _CheckoutDeliverySection({required this.stock});

  @override
  ConsumerState<_CheckoutDeliverySection> createState() => _CheckoutDeliverySectionState();
}

class _CheckoutDeliverySectionState extends ConsumerState<_CheckoutDeliverySection> {
  bool _useNewAddress = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Widget _field(
    AppColors c,
    String label,
    String hint,
    TextEditingController ctrl, {
    TextInputType? type,
    int? maxLen,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink2)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          maxLength: maxLen,
          onChanged: onChanged,
          style: TextStyle(fontSize: 13.5, color: c.ink),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: c.mute),
            filled: true,
            fillColor: c.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: c.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: c.ink, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final optsAsync = ref.watch(checkoutOptionsProvider);
    final reg = optsAsync.valueOrNull?.data?.registeredAddress;
    final isLoading = optsAsync.isLoading;
    final shopName = (reg?.name?.trim().isNotEmpty == true) ? reg!.name!.trim() : '';
    final fullAddress = (reg?.text?.trim().isNotEmpty == true)
        ? reg!.text!.trim()
        : [
            reg?.address?.trim(),
            reg?.city?.trim(),
            reg?.state?.trim(),
            reg?.pincode?.trim(),
          ].where((x) => x != null && x.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() {
            _useNewAddress = false;
            _CheckoutSelection.useNewAddress = false;
          }),
          child: RadioCard(
            on: !_useNewAddress,
            trailing: Pill(widget.stock ? 'Bulk order' : 'Parcel order'),
            child: isLoading && shopName.isEmpty
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Loading address...',
                        style: TextStyle(fontSize: 12.5, color: c.ink2),
                      ),
                    ],
                  )
                : Text.rich(
                    TextSpan(
                      children: [
                        if (shopName.isNotEmpty)
                          TextSpan(
                            text: '$shopName\n',
                            style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                          ),
                        TextSpan(
                          text: fullAddress.isNotEmpty ? fullAddress : 'By courier, from Vishal Optical Co.',
                          style: TextStyle(fontSize: 12, color: c.ink2),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => setState(() {
            _useNewAddress = true;
            _CheckoutSelection.useNewAddress = true;
          }),
          child: RadioCard(
            on: _useNewAddress,
            trailing: const Pill('Dispatch to'),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'New address (this order only)\n',
                    style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                  ),
                  TextSpan(
                    text: 'Enter a different recipient or shop dispatch address for this order.',
                    style: TextStyle(fontSize: 12, color: c.ink2),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_useNewAddress) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'The invoice keeps your registered shop name and GSTIN. A new address is printed under '),
                  TextSpan(text: 'Dispatch to', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                  const TextSpan(text: '.'),
                ],
              ),
              style: TextStyle(fontSize: 12, color: c.ink2),
            ),
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        c,
                        'Recipient / Shop name *',
                        'e.g. Ravi Opticals',
                        _nameCtrl,
                        onChanged: (v) => _CheckoutSelection.shipName = v.trim(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(
                        c,
                        'Phone *',
                        '10-digit mobile number',
                        _phoneCtrl,
                        type: TextInputType.phone,
                        maxLen: 10,
                        onChanged: (v) => _CheckoutSelection.shipPhone = v.trim(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  c,
                  'Street address *',
                  'e.g. 22 MI Road',
                  _streetCtrl,
                  onChanged: (v) => _CheckoutSelection.shipAddress = v.trim(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        c,
                        'City *',
                        'e.g. Jaipur',
                        _cityCtrl,
                        onChanged: (v) => _CheckoutSelection.shipCity = v.trim(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(
                        c,
                        'State *',
                        'e.g. Rajasthan',
                        _stateCtrl,
                        onChanged: (v) => _CheckoutSelection.shipState = v.trim(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  c,
                  '6-digit PIN code *',
                  'e.g. 302001',
                  _pinCtrl,
                  type: TextInputType.number,
                  maxLen: 6,
                  onChanged: (v) => _CheckoutSelection.shipPincode = v.trim(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CheckoutCourierSection extends ConsumerStatefulWidget {
  const _CheckoutCourierSection();

  @override
  ConsumerState<_CheckoutCourierSection> createState() => _CheckoutCourierSectionState();
}

class _CheckoutCourierSectionState extends ConsumerState<_CheckoutCourierSection> {
  String? _selectedCourier;
  String? _selectedMode;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final optsAsync = ref.watch(checkoutOptionsProvider);

    return optsAsync.when(
      loading: () => const CardBox(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 10),
              Text('Loading courier options...'),
            ],
          ),
        ),
      ),
      error: (e, _) => CardBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(child: Text('Could not load couriers', style: TextStyle(fontSize: 12.5, color: c.ink2))),
              SBtn('Retry', onTap: () => ref.invalidate(checkoutOptionsProvider)),
            ],
          ),
        ),
      ),
      data: (res) {
        final courier = res.data?.courier;
        final list = courier?.list ?? const <String>[];
        final modes = res.data?.courierModes ?? const <String>[];
        final currentCourier = (_selectedCourier != null && list.contains(_selectedCourier))
            ? _selectedCourier!
            : (courier?.defaultCourier != null && list.contains(courier!.defaultCourier))
                ? courier.defaultCourier!
                : (list.isNotEmpty ? list.first : '');
        final currentMode = (_selectedMode != null && modes.contains(_selectedMode))
            ? _selectedMode!
            : (courier?.mode != null && modes.contains(courier!.mode))
                ? courier.mode!
                : (modes.isNotEmpty ? modes.first : '');
        _CheckoutSelection.courier = currentCourier;
        _CheckoutSelection.courierMode = currentMode;
        final canChoose = courier?.canChoose ?? true;

        Widget typeChip(String mode) {
          final on = currentMode == mode;
          return GestureDetector(
            onTap: () => setState(() {
              _selectedMode = mode;
              _CheckoutSelection.courierMode = mode;
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: on ? c.navy : c.card,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: on ? c.navy : c.line),
              ),
              child: Text(
                'By $mode',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: on ? c.onNavy : c.ink,
                ),
              ),
            ),
          );
        }

        return CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Courier', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink2)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.line),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentCourier.isNotEmpty ? currentCourier : null,
                    isExpanded: true,
                    dropdownColor: c.card,
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.ink),
                    style: TextStyle(fontSize: 13.5, color: c.ink),
                    items: [
                      for (final name in list)
                        DropdownMenuItem(value: name, child: Text(name)),
                    ],
                    onChanged: canChoose
                        ? (v) {
                            if (v != null) {
                              setState(() {
                                _selectedCourier = v;
                                _CheckoutSelection.courier = v;
                              });
                            }
                          }
                        : null,
                  ),
                ),
              ),
              if (modes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('Courier type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink2)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mode in modes) typeChip(mode),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OutlineSmall extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _OutlineSmall(this.text, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(color: context.c.warn),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(text, style: TextStyle(fontSize: 12, color: context.c.warn)),
        ),
      );
}

// ---------------------------------------------------------------- checkout

ScreenView checkoutScreen(BuildContext context, AppState s) {
  final c = context.c;
  // 5 Nov: only the group being checked out is placed; the other stays in the cart
  final g = s.checkoutGroup;
  final lines = s.cart.where((x) => x.group == g).toList();
  final others = s.cart.length - lines.length;
  final t = AppState.groupTotals(lines);
  final head = s.cust.limit - s.cust.outstanding;
  final over = t.v > head;
  final stock = g == 'bulk';
  return ScreenView([
    Hd(stock ? 'Checkout · bulk order' : 'Checkout · parcel order'),
    if (others > 0)
      NoteBox.text(
        'Only the $g order is placed now. Your $others ${stock ? 'parcel' : 'bulk'} item${others == 1 ? ' stays' : 's stay'} in the cart.',
        margin: EdgeInsets.zero,
      ),
    const HeadRow('Your order in words', top: 4),
    Gap([
      for (final x in lines)
        NoteBox(
          kind: 'card',
          margin: EdgeInsets.zero,
          child: Text(s.logic.sentence(x), style: TextStyle(color: c.ink)),
        ),
    ]),
    const HeadRow('Delivery'),
    _CheckoutDeliverySection(stock: stock),
    const HeadRow('Courier & transport'),
    const _CheckoutCourierSection(),
    const HeadRow('Note for Vishal (optional)'),
    StateField(initial: s.remark, hint: "e.g. send with tomorrow's parcel", onChanged: s.setRemark, label: 'Note for Vishal'),
    if (s.showPrice)
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Tots([
          TotRow('${jsNum(t.n)} pair${t.n == 1 ? '' : 's'}', money(t.v)),
          TotRow('Credit available after this order', money(head - t.v), valueColor: over ? c.bad : c.good),
        ]),
      ),
    if (over && s.showPrice) NoteBox.text('This order is more than your available credit. It can be placed; billing waits for a payment.', kind: 'bad'),
    s.canOrder
        ? NoteBox.text('You can change or cancel the order for one hour after placing it.')
        : NoteBox.text(
            s.persona == 'staff'
                ? 'Your login can build the order but not place it. It is saved in the shop cart for the owner to place.'
                : 'Your account orders through your distributor. This cart goes to them as a request.',
          ),
  ], foot: PlaceOrderBtn(s: s));
}

/// Checkout's button. The owner's order goes to POST /customer/order/checkout, which places what
/// add-to-cart put in the server's cart; on success Order placed opens with the server's number.
/// Staff and sub-customer (prototype personas from the debug menu) keep the simulated flow.
class PlaceOrderBtn extends ConsumerWidget {
  final AppState s;
  const PlaceOrderBtn({super.key, required this.s});

  Future<void> _place(WidgetRef ref) async {
    if (s.persona != 'owner') {
      s.place();
      return;
    }
    if (s.loader != null) return; // already placing
    final useNew = _CheckoutSelection.useNewAddress;
    CheckoutShipAddress? ship;
    if (useNew) {
      if (_CheckoutSelection.shipName.isEmpty ||
          _CheckoutSelection.shipPhone.length < 10 ||
          _CheckoutSelection.shipAddress.isEmpty ||
          _CheckoutSelection.shipCity.isEmpty ||
          _CheckoutSelection.shipState.isEmpty ||
          _CheckoutSelection.shipPincode.length < 6) {
        s.toast('Please fill all new address details.');
        return;
      }
      ship = CheckoutShipAddress(
        name: _CheckoutSelection.shipName,
        phone: _CheckoutSelection.shipPhone,
        address: _CheckoutSelection.shipAddress,
        city: _CheckoutSelection.shipCity,
        state: _CheckoutSelection.shipState,
        pincode: _CheckoutSelection.shipPincode,
      );
    }
    s.showLoader('Placing your order', null);
    try {
      final number = await postCheckout(
        ref.read(authServiceProvider),
        orderType: s.checkoutGroup,
        deliveryPartner: _CheckoutSelection.courier,
        courierMode: _CheckoutSelection.courierMode.isNotEmpty ? _CheckoutSelection.courierMode : null,
        address: useNew ? 'new' : null,
        ship: ship,
        note: s.remark,
      );
      _CheckoutSelection.reset();
      s.hideLoader();
      s.finishPlaced(number: number);
    } catch (e) {
      s.hideLoader();
      if (e is CheckoutException && e.savedForLater) {
        s.moveGroupToSaved(s.checkoutGroup);
      }
      s.toast(checkoutErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Btn(
        s.isSaveToShopCart ? 'Save to shop cart' : Persona.all[s.persona]!.send,
        onTap: () => _place(ref),
      );
}

// ---------------------------------------------------------------- placed

int orderCoat(AppState s) {
  final lo = s.lastOrder;
  final x = lo?.cart.where((c) => c.pid != null).firstOrNull;
  if (x == null) return 1;
  final k = coatKey(s.product(x.pid!));
  return coatIndex[k] ?? coatIndex[k.split(' ').first] ?? 1;
}

ScreenView placedScreen(BuildContext context, AppState s) {
  final c = context.c;
  final lo = s.lastOrder;
  final as = lo?.as ?? 'owner';
  final open = lo != null && lo.open;
  final title = as == 'staff'
      ? 'Saved to the shop cart'
      : as == 'sub'
          ? 'Sent to your distributor'
          : lo != null && lo.cancelled
              ? 'Order cancelled'
              : 'Order placed';
  final n = lo?.n ?? 0;
  return ScreenView(
    [
      Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Column(
          children: [
            Transform.translate(
              offset: const Offset(0, -30),
              child: EnvelopeDrop(
                key: ValueKey('drop-${lo.hashCode}'),
                endIdx: orderCoat(s),
                onWhoosh: s.sound.whoosh,
                onThud: s.sound.thud,
                onCelebrate: s.sound.celebrate,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w600, fontSize: 32, color: c.ink),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Text(
                      as == 'owner'
                          ? 'Thank you for ordering from Vishal Optical.'
                          : as == 'staff'
                              ? 'The owner can place it from the cart.'
                              : 'Your distributor will confirm the order.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.ink2),
                    ),
                  ),
                  if (as == 'owner') ...[
                    CardBox(
                      margin: const EdgeInsets.only(top: 22),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Tots([
                            TotRow('Order number', lo?.number ?? s.content.nextOrderNumber),
                            TotRow('${jsNum(n)} ${n == 1 ? 'pair' : 'pairs'}', lo != null ? money(lo.v) : ''),
                          ]),
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              children: [
                                SvgIcon(Ic.truck, size: 22, color: c.ink),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Received\n',
                                          style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                                        ),
                                        TextSpan(
                                          text: 'Stock is reserved at Confirmed. You get the courier receipt photo when it is handed to the courier.',
                                          style: TextStyle(color: c.ink2),
                                        ),
                                      ],
                                    ),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Stages(count: 6, upTo: 0),
                        ],
                      ),
                    ),
                    if (s.dropped > 0)
                      NoteBox.text(
                        '${jsNum(s.dropped)} pair${s.dropped == 1 ? ' was' : 's were'} not available and ${s.dropped == 1 ? 'was' : 'were'} cancelled.',
                        kind: 'warn',
                      ),
                    if (open)
                      NoteBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: 'You can change or cancel this order until '),
                                  TextSpan(
                                    text: hhmm(lo.until),
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                SBtn('Change order', onTap: s.changeOrder),
                                SBtn('Cancel order', onTap: s.cancelOrder),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ],
    foot: Expanded(
      child: Column(
        children: [
          Row(children: [Btn('Continue shopping', onTap: s.goHome)]),
          const SizedBox(height: 10),
          Row(children: [Btn('View orders', ghost: true, onTap: s.goOrders)]),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- orders

const Set<String> _cancellableOrderStatuses = {
  'PLACED',
  'RECEIVED',
  'AWAITING_STOCK',
  'AVAILABILITY_CHECKED',
  'CONFIRMED',
  'PICKING',
};

/// Orders can only be cancelled up to `PICKING`; from `PACKING` onwards
/// (`PACKING`, `DISPATCHED`, `DELIVERED`, `CANCELLED`), cancellation is disallowed.
bool canCancelOrderStatus(String? status, {bool isDeleted = false, int? createdAt}) {
  if (isDeleted) return false;
  final normalized = (status ?? '').trim().toUpperCase().replaceAll(' ', '_');
  if (!_cancellableOrderStatuses.contains(normalized)) return false;
  if (createdAt != null && createdAt > 0) {
    final ms = createdAt < 1000000000000 ? createdAt * 1000 : createdAt;
    final localCreated = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
    final cutoff = DateTime(localCreated.year, localCreated.month, localCreated.day, 17);
    if (DateTime.now().isAfter(cutoff)) return false;
  }
  return true;
}

ScreenView ordersScreen(BuildContext context, AppState s) => ScreenView([
      OrdersScreenWidget(s: s),
    ]);

class OrdersScreenWidget extends ConsumerStatefulWidget {
  final AppState s;
  static bool startOnRx = false;
  const OrdersScreenWidget({super.key, required this.s});

  @override
  ConsumerState<OrdersScreenWidget> createState() => _OrdersScreenWidgetState();
}

class _OrdersScreenWidgetState extends ConsumerState<OrdersScreenWidget> {
  bool _showRx = false;

  @override
  void initState() {
    super.initState();
    if (OrdersScreenWidget.startOnRx) {
      _showRx = true;
      OrdersScreenWidget.startOnRx = false;
    }
  }

  AppState get s => widget.s;

  Widget _buildTabBar(AppColors c) {
    Widget tab(String label, bool active, VoidCallback onTap) => Expanded(
          child: Pressable(
            onTap: onTap,
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? c.ink : c.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: active ? c.ink : c.line),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: active ? c.card : c.ink2,
                ),
              ),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          tab('Orders', !_showRx, () => setState(() => _showRx = false)),
          const SizedBox(width: 8),
          tab('RX Orders', _showRx, () => setState(() => _showRx = true)),
        ],
      ),
    );
  }

  String _rxLineText(rx_res.Line l) {
    final parts = <String>[
      if (l.eye != null && l.eye!.isNotEmpty) l.eye!.toUpperCase(),
      if (l.sph != null) 'SPH ${fmt(l.sph!)}',
      if (l.cyl != null) 'CYL ${fmt(l.cyl!)}',
      if (l.axis != null) 'AXIS ${l.axis}°',
      if (l.add != null) 'ADD +${l.add}',
      if (l.pairs != null) '${l.pairs} pair${l.pairs == 1 ? '' : 's'}',
    ];
    return parts.join(' · ');
  }

  String _rxDateText(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.toLocal();
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _rxPillKind(String? statusKey) {
    final k = (statusKey ?? '').toLowerCase();
    if (k.contains('complete') || k.contains('deliver') || k.contains('confirm') || k.contains('approv')) return 'ok';
    if (k.contains('cancel') || k.contains('reject')) return 'bad';
    return 'warn';
  }

  Widget _buildRxOrders(BuildContext context, AppColors c) {
    final rxAsync = ref.watch(rxOrdersProvider);
    return rxAsync.when(
      loading: () => SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoaderLens(),
              const SizedBox(height: 16),
              Text(
                'Loading RX orders...',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.ink2),
              ),
            ],
          ),
        ),
      ),
      error: (e, st) {
        log(st.toString());
        return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
              const SizedBox(height: 16),
              Text(
                'Failed to load RX orders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.ink),
              ),
              const SizedBox(height: 8),
              Text(
                e.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: c.ink2),
              ),
              const SizedBox(height: 20),
              SBtn('Retry', onTap: () => ref.invalidate(rxOrdersProvider)),
            ],
          ),
        ),
      );
      },
      data: (res) {
        final requests = res.data?.requests ?? const <rx_res.Request>[];
        if (requests.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Column(
              children: [
                const EmptyState('No RX orders yet', 'Your RX orders will appear here.'),
                const SizedBox(height: 20),
                SBtn('Refresh', onTap: () => ref.invalidate(rxOrdersProvider)),
              ],
            ),
          );
        }
        return Gap([
          for (final req in requests)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (req.requestNumber?.trim().isNotEmpty == true) ? req.requestNumber! : (req.id ?? 'RX Order'),
                          style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                        ),
                      ),
                      if (req.status != null && req.status!.trim().isNotEmpty)
                        Pill(req.status!, kind: _rxPillKind(req.statusKey)),
                    ],
                  ),
                  if (req.createdAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _rxDateText(req.createdAt),
                        style: TextStyle(fontSize: 11.5, color: c.mute),
                      ),
                    ),
                  if (req.lines != null && req.lines!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final line in req.lines!)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                _rxLineText(line),
                                style: TextStyle(fontSize: 12.5, color: c.ink, fontFeatures: kTabular),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (req.reference != null && req.reference!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Ref: ${req.reference!.trim()}',
                        style: TextStyle(fontSize: 12, color: c.ink2),
                      ),
                    ),
                  if (req.note != null && req.note!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        'Note: ${req.note!.trim()}',
                        style: TextStyle(fontSize: 12, color: c.ink2),
                      ),
                    ),
                ],
              ),
            ),
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final headerAndTabs = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Hd('Orders', right: BagBtn(), noBack: true),
        _buildTabBar(c),
      ],
    );

    if (_showRx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerAndTabs,
          _buildRxOrders(context, c),
        ],
      );
    }

    final orderListAsync = ref.watch(orderListProvider);

    return orderListAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerAndTabs,
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading orders...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: c.ink2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      error: (e, st) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerAndTabs,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load orders',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: c.ink2),
                  ),
                  const SizedBox(height: 20),
                  SBtn('Retry', onTap: () => ref.refresh(orderListProvider)),
                ],
              ),
            ),
          ),
        ],
      ),
      data: (page) => _buildOrdersList(context, ref, page, headerAndTabs),
    );
  }

  Widget _buildOrdersList(
    BuildContext context,
    WidgetRef ref,
    PagedList<OrderListResModel, ListElement> page,
    Widget headerAndTabs,
  ) {
    final c = context.c;
    final orders = page.items;

    if (orders.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerAndTabs,
          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Column(
              children: [
                const EmptyState('No orders yet', 'When you place an order, it will appear here.'),
                const SizedBox(height: 20),
                SBtn('Refresh', onTap: () => ref.refresh(orderListProvider)),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        headerAndTabs,
        Gap([
          for (final o in orders) _buildApiOrderCard(context, ref, o, c),
        ]),
        PageEndLoader(
          hasMore: page.hasMore,
          loading: page.loadingMore,
          onLoadMore: () => ref.read(orderListProvider.notifier).loadMore(),
        ),
      ],
    );
  }

  Widget _buildApiOrderCard(BuildContext context, WidgetRef ref, ListElement o, AppColors c) {
    final isDark = c.dark;
    final orderNum = (o.orderNumber != null && o.orderNumber!.isNotEmpty)
        ? o.orderNumber!
        : (o.id != null && o.id!.length >= 8 ? '#${o.id!.substring(o.id!.length - 8)}' : '#Order');
    final displayOrderNum = orderNum.startsWith('#') ? orderNum : '#$orderNum';

    final dateStr = _formatDate(o);
    final statusStr = _statusText(o.status);
    final statusK = _statusKind(o.status);
    final isCancelled = (o.status?.toUpperCase() == 'CANCELLED') || (o.isDeleted == true);
    final isStockWait = !isCancelled && (o.isStockWait == true || o.status?.toUpperCase() == 'AWAITING_STOCK');
    final isUrgent = !isCancelled && o.isUrgent == true;
    final orderType = (!isCancelled && o.orderType != null && o.orderType!.isNotEmpty) ? titlecase(o.orderType!) : null;
    final paymentMode = (!isCancelled && o.paymentMode != null && o.paymentMode!.isNotEmpty) ? titlecase(o.paymentMode!) : null;

    final items = o.items ?? [];
    var totalPcs = 0;
    if (items.isNotEmpty) {
      for (final it in items) {
        totalPcs += (it.requestedQuantity ?? it.allocatedQuantity ?? it.unitQuantity ?? 1);
      }
    } else if (o.cartonsCount != null && o.cartonsCount! > 0) {
      totalPcs = o.cartonsCount! * 2;
    }
    final totalPairs = (totalPcs / 2);
    final pairsText =
        totalPairs > 0 ? '${totalPairs % 1 == 0 ? totalPairs.toInt() : totalPairs} pair${totalPairs == 1 ? '' : 's'}' : (totalPcs > 0 ? '$totalPcs pcs' : '');

    // Product preview string
    String? productPreview;
    if (items.isNotEmpty) {
      final first = items.first;
      final brand = first.productId?.brand?.trim() ?? '';
      final lensType = first.productId?.lensType?.trim() ?? '';
      final coating = first.productId?.coating?.trim() ?? '';
      final parts = [if (brand.isNotEmpty) brand, if (lensType.isNotEmpty) lensType, if (coating.isNotEmpty) coating];
      if (parts.isNotEmpty) {
        productPreview = parts.join(' · ');
        if (items.length > 1) {
          productPreview += ' (+${items.length - 1} more)';
        }
      }
    }

    // Courier info
    final courier = o.deliveryPartner?.trim();
    final tracking = o.trackingNumber?.trim();
    final courierInfo = (courier != null && courier.isNotEmpty)
        ? '$courier${tracking != null && tracking.isNotEmpty ? ' · $tracking' : ''}'
        : (tracking != null && tracking.isNotEmpty ? 'Tracking: $tracking' : null);

    void openDetailScreen() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OrderDetailViewScreen(
            order: o,
            orderId: (o.id != null && o.id!.isNotEmpty) ? o.id! : (o.orderNumber ?? ''),
            mockId: displayOrderNum,
            mockDate: dateStr,
            mockStatus: statusStr,
            mockStatusKind: statusK,
            mockText: pairsText.isNotEmpty ? pairsText : (orderType ?? 'Order'),
            mockCourier: courierInfo,
            s: s,
          ),
        ),
      );
    }

    return CardBox(
      child: InkWell(
        onTap: openDetailScreen,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Row 1: Order Number + Placed Date + Status Pill
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: displayOrderNum,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink),
                        ),
                        if (dateStr.isNotEmpty)
                          TextSpan(
                            text: ' · $dateStr',
                            style: TextStyle(fontSize: 13, color: c.ink2),
                          ),
                      ],
                    ),
                  ),
                ),
                Pill(statusStr, kind: statusK),
              ],
            ),

            // Row 2: Badges (Order type, Urgent, Stock wait, Payment)
            if (orderType != null || isUrgent || isStockWait || paymentMode != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (orderType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2430) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        orderType,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.ink),
                      ),
                    ),
                  if (isUrgent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF381E1E) : const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '⚡ Urgent',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.bad),
                      ),
                    ),
                  if (isStockWait)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF382A14) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '⏳ Awaiting stock',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309)),
                      ),
                    ),
                  if (paymentMode != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1B2332) : const Color(0xFFEEF2F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '💳 $paymentMode',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.ink2),
                      ),
                    ),
                ],
              ),
            ],

            // Row 3: Items summary & product preview
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pairsText.isNotEmpty)
                        Text(
                          pairsText,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                        ),
                      if (productPreview != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          productPreview,
                          style: TextStyle(fontSize: 12, color: c.ink2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (courierInfo != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '🚚 $courierInfo',
                          style: TextStyle(fontSize: 11.5, color: c.ink2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (s.showPrice && o.totalAmount != null)
                  Text(
                    money(o.totalAmount!),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.ink,
                    ),
                  ),
              ],
            ),

            if (isStockWait) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => _showDispatchAvailableDialog(context, ref, o),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8.5),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF382A14) : const Color(0xFFFAF5EE),
                    border: Border.all(
                      color: isDark ? const Color(0xFF6B4E1B) : const Color(0xFFB47E35),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Dispatch available',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFE5A93C) : const Color(0xFF966016),
                    ),
                  ),
                ),
              ),
            ],

            // Row 4: Action buttons
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SBtn(
                  'View details',
                  onTap: openDetailScreen,
                ),
                SBtn(
                  'Tracking photo',
                  onTap: () {
                    final img = o.receiptImageUrl?.trim();
                    if (img != null && img.isNotEmpty) {
                      _showReceiptDialog(context, img);
                    } else {
                      s.info('Courier receipt photo with the tracking number opens here');
                    }
                  },
                ),
                SBtn(
                  'Invoice PDF',
                  onTap: () => s.info('Invoice PDF opens here, ready to share'),
                ),
                if (canCancelOrderStatus(o.status, isDeleted: o.isDeleted == true, createdAt: o.createdAt))
                  GestureDetector(
                    onTap: () => _showCancelOrderDialog(context, ref, o),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF381E24) : const Color(0xFFFFF1F2),
                        border: Border.all(
                          color: isDark ? const Color(0xFF7F2330) : const Color(0xFFFDA4AF),
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Cancel order',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, String url) {
    final c = context.c;
    final isDark = c.dark;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: isDark ? const Color(0xFF161922) : Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Courier Receipt', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: isDark ? Colors.white70 : Colors.black87),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InteractiveViewer(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Unable to load receipt image'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDispatchAvailableDialog(BuildContext context, WidgetRef ref, ListElement o) {
    final c = context.c;
    final isDark = c.dark;
    final orderNum = (o.orderNumber != null && o.orderNumber!.isNotEmpty)
        ? (o.orderNumber!.startsWith('#') ? o.orderNumber! : '#${o.orderNumber}')
        : (o.id != null && o.id!.length >= 8 ? '#${o.id!.substring(o.id!.length - 8)}' : '#Order');

    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: isDark ? const Color(0xFF161922) : Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header: Title + Subtitle + Close button
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dispatch Available Items?',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Order $orderNum',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(height: 1, color: isDark ? const Color(0xFF262D3D) : const Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'Unavailable or out-of-stock lens powers will be removed from this order, and all currently available lenses will be processed immediately for dispatch:',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: isDark ? Colors.white70 : const Color(0xFF374151),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Bullets box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2430) : const Color(0xFFFAF8F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFF0ECE4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bullet 1
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFB47E35),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Drop Out-of-Stock Powers: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            'Lenses not currently in stock will be removed from this order (partial stock will be adjusted to available quantities).',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Bullet 2
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFB47E35),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Invoice Recalculation: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(
                                        text: 'Subtotal, GST, and final billing will be automatically recalculated based on the available items.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Bullet 3
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFB47E35),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Instant Ledger Credit: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            'The full amount corresponding to any dropped lenses will be immediately credited back to your account ledger balance.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Bullet 4
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF16A34A),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Status Updated to Placed: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(text: 'Order status will change from '),
                                      TextSpan(
                                        text: 'AWAITING_STOCK',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(text: ' to '),
                                      TextSpan(
                                        text: 'PLACED',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(text: ' so warehouse fulfillment can begin immediately.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF381E1E) : const Color(0xFFFDE8E8),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFF8B4B4),
                          ),
                        ),
                        child: Text(
                          errorMessage!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF9B1C1C),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Divider(height: 1, color: isDark ? const Color(0xFF262D3D) : const Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),

                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E2430) : Colors.white,
                              border: Border.all(
                                color: isDark ? const Color(0xFF475569) : const Color(0xFFD1D5DB),
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: GestureDetector(
                            onTap: isSubmitting
                                ? null
                                : () async {
                                    final orderId = (o.id != null && o.id!.isNotEmpty) ? o.id! : (o.orderNumber ?? '');
                                    if (orderId.isEmpty) {
                                      setModalState(() {
                                        errorMessage = 'Invalid order ID';
                                      });
                                      return;
                                    }

                                    setModalState(() {
                                      isSubmitting = true;
                                      errorMessage = null;
                                    });

                                    try {
                                      final authService = ref.read(authServiceProvider);
                                      final res = await authService.orderStockDecisionData(
                                        id: orderId,
                                        action: 'continue_available',
                                      );

                                      if (res.error == true) {
                                        setModalState(() {
                                          isSubmitting = false;
                                          errorMessage = res.message ?? 'Unable to process available stock';
                                        });
                                        return;
                                      }

                                      if (context.mounted) {
                                        Navigator.of(ctx).pop();
                                        ref.invalidate(orderListProvider);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(res.message ?? 'Order updated to Placed for available items'),
                                            backgroundColor: const Color(0xFF16A34A),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      setModalState(() {
                                        isSubmitting = false;
                                        errorMessage = e.toString().replaceFirst('Exception: ', '');
                                      });
                                    }
                                  },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFF966016),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Confirm & Dispatch Available',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                        maxLines: 1,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCancelOrderDialog(BuildContext context, WidgetRef ref, ListElement o) {
    if (!canCancelOrderStatus(o.status, isDeleted: o.isDeleted == true)) return;
    final c = context.c;
    final isDark = c.dark;
    final orderNum = (o.orderNumber != null && o.orderNumber!.isNotEmpty)
        ? (o.orderNumber!.startsWith('#') ? o.orderNumber! : '#${o.orderNumber}')
        : (o.id != null && o.id!.length >= 8 ? '#${o.id!.substring(o.id!.length - 8)}' : '#Order');

    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: isDark ? const Color(0xFF161922) : Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header: Title + Subtitle + Close button
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Cancel Order?',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFE53935),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Order $orderNum',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(height: 1, color: isDark ? const Color(0xFF262D3D) : const Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'Are you sure you want to cancel this order? This action cannot be undone.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: isDark ? Colors.white70 : const Color(0xFF374151),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Bullets box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2430) : const Color(0xFFFAF8F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFF0ECE4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bullet 1
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE53935),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Order Status: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(text: 'The order will be immediately marked as '),
                                      TextSpan(
                                        text: 'Cancelled.',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Bullet 2
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF16A34A),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Instant Credit Release: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(
                                        text: 'Any credit blocked for this order will be released and returned to your ledger balance immediately.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Bullet 3
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF16A34A),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Stock Restoration: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      const TextSpan(
                                        text: 'Any allocated items will be restored back to warehouse stock.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF381E1E) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFCA5A5),
                          ),
                        ),
                        child: Text(
                          errorMessage!,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Divider(height: 1, color: isDark ? const Color(0xFF262D3D) : const Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),

                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E2430) : Colors.white,
                              border: Border.all(
                                color: isDark ? const Color(0xFF475569) : const Color(0xFFD1D5DB),
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Keep order',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: isSubmitting
                              ? null
                              : () async {
                                  final orderId = (o.id != null && o.id!.isNotEmpty) ? o.id! : (o.orderNumber ?? '');
                                  if (orderId.isEmpty) {
                                    setModalState(() {
                                      errorMessage = 'Invalid order ID';
                                    });
                                    return;
                                  }

                                  setModalState(() {
                                    isSubmitting = true;
                                    errorMessage = null;
                                  });

                                  try {
                                    final authService = ref.read(authServiceProvider);
                                    final res = await authService.orderCancelledData(id: orderId);

                                    if (context.mounted) {
                                      Navigator.of(ctx).pop();
                                      ref.invalidate(orderListProvider);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(res.message ?? 'Order cancelled successfully'),
                                          backgroundColor: const Color(0xFF16A34A),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    setModalState(() {
                                      isSubmitting = false;
                                      errorMessage = e.toString().replaceFirst('Exception: ', '');
                                    });
                                  }
                                },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE53935),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Yes, Cancel Order',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(ListElement o) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (o.createdAt != null) {
      final ms = o.createdAt! > 1000000000000 ? o.createdAt! : o.createdAt! * 1000;
      final dt = DateTime.fromMillisecondsSinceEpoch(ms);
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }
    if (o.date != null) {
      if (o.date! > 1000000000000) {
        final dt = DateTime.fromMillisecondsSinceEpoch(o.date!);
        return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      } else if (o.month != null && o.month! >= 1 && o.month! <= 12) {
        final y = o.year != null ? ' ${o.year}' : '';
        return '${o.date} ${months[o.month! - 1]}$y';
      }
    }
    return '';
  }

  String _statusKind(String? status) {
    switch (status?.toUpperCase()) {
      case 'DELIVERED':
      case 'COMPLETED':
      case 'DISPATCHED':
      case 'HANDED TO COURIER':
        return 'good';
      case 'PENDING':
      case 'PROCESSING':
      case 'PICKING':
      case 'IN_TRANSIT':
      case 'CONFIRMED':
        return 'warn';
      case 'CANCELLED':
      case 'REJECTED':
      case 'FAILED':
        return 'bad';
      case 'AWAITING_STOCK':
        return 'warn';
      default:
        return 'n';
    }
  }

  String _statusText(String? status) {
    if (status == null || status.isEmpty) return 'Pending';
    return titlecase(status.replaceAll('_', ' '));
  }
}
