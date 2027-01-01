// The phone's cart kept the same as the server's cart (GET /customer/order/cart).
//
// Rule for every cart action: call the API -> on success change the screen at once ->
// `refreshCart` reads the server's cart again in the background -> AppShell passes the answer to
// [syncCartFromApi]. So the cart, the bag count and checkout always show what the server has.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/UpdateCartQuantityBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart' as cart_api;
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;
import 'package:air_smart_lens/core/js_compat.dart';
import 'package:air_smart_lens/core/models.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'addToCartProvider.dart';
import 'cartListProvider.dart';
import 'getSaveLetterProvider.dart';

/// The server's `_id`(s) of each cart line on this phone (a bulk grid is one line here, one item per power there).
final Map<CartLine, List<String>> _apiCartItemIds = {};

/// The server's items of each cart line, to change a quantity in the unit the item was added with.
final Map<CartLine, List<cart_api.Item>> _apiItems = {};

/// A bulk line opened again from the cart with Edit: its old items leave the server's cart when the
/// changed grid is added. [bulk] tells that grid from any other grid opened later.
({BulkState bulk, List<String> ids})? _gridEdit;

class CartException implements Exception {
  final String message;
  const CartException(this.message);
  @override
  String toString() => message;
}

String cartErrorText(Object e, String fallback) {
  if (e is CartException) return e.message;
  if (e is AddToCartException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return fallback;
}

void _check(bool? error, String? message, String fallback) {
  if (error == true) throw CartException(message?.trim().isNotEmpty == true ? message!.trim() : fallback);
}

/// Reads the server's cart again. The old cart stays on screen until the answer comes (no loader).
void refreshCart(ProviderContainer container) => container.invalidate(cartListProvider);

/// Forgets everything about the cart of the customer who signed out.
void clearCartSync() {
  _apiCartItemIds.clear();
  _apiItems.clear();
  _gridEdit = null;
}

// ---------------------------------------------------------------- server cart -> phone cart

double _zero(double v) => v == 0 ? 0 : v; // -0.0 and 0.0 are one power

/// A power as text, without what the server does not keep for the lens type.
String _powerKey(String lensType, Rx x) {
  final sph = jsNum(_zero(x.sph)), cyl = jsNum(_zero(x.cyl));
  if (lensType == LensType.sv) return '$sph/$cyl';
  return '$sph/$cyl/${x.cyl == 0 ? 0 : x.axis}/${jsNum(_zero(x.add))}';
}

/// The lens and power(s) of a line, without its quantity.
String _lensKey(AppState s, CartLine c) {
  final p = s.product(c.pid!);
  if (c.kind == 'grid') return 'grid|${p.apiId}|${c.group}';
  return 'one|${p.apiId}|${c.group}|${_powerKey(p.ptype, c.rx)}|${c.rxL == null ? '' : _powerKey(p.ptype, c.rxL!)}';
}

/// [_lensKey] with the quantity: two lines with the same key are the same line.
String _lineKey(AppState s, CartLine c) {
  if (c.kind != 'grid') return '${_lensKey(s, c)}|${jsNum(c.qR + c.qL)}';
  final p = s.product(c.pid!);
  final mul = c.eye == 'R' || c.eye == 'L' ? 1 : 2; // counted in lenses
  final cells = [
    for (final e in c.grid.entries)
      if (e.value > 0) '${_powerKey(p.ptype, s.logic.cellPower(p, e.key))}=${jsNum(e.value * mul)}',
  ]..sort();
  return '${_lensKey(s, c)}|${cells.join(',')}';
}

/// The eye of a line: 'R', 'L', or 'P' for both.
String _eyeOfLine(CartLine c) {
  if (c.kind == 'grid') return c.eye == 'R' || c.eye == 'L' ? c.eye : 'P';
  if (c.qR > 0 && c.qL == 0) return 'R';
  if (c.qL > 0 && c.qR == 0) return 'L';
  return 'P';
}

/// The lens of a server item. A lens the app already knows is kept as it is: the cart sends only a few of its
/// details, and must not overwrite the ranges and prices the catalog sent.
Product _productOf(AppState s, cart_api.Item item) {
  final p = item.productId;
  final known = s.productByApiId(p.id);
  if (known != null) return known;
  return s.registerApiProduct(
    catalog_res.ListElement(
      id: p.id,
      brand: p.brand,
      brandImage: item.brandImage.isNotEmpty ? item.brandImage : p.brandImage,
      index: p.index,
      base: p.base,
      coating: p.coating,
      lensType: p.lensType,
      diameter: p.diameter,
      productCode: p.productCode,
      customerPrice: item.unit.toLowerCase() == 'piece' ? item.unitPrice * 2 : item.unitPrice,
      available: true,
    ),
    fallbackLensType: LensType.sv,
  );
}

String _eyeOf(cart_api.Item item) {
  final eye = item.eye?.toString().toUpperCase();
  return eye == 'R' || eye == 'L' ? eye! : 'P';
}

bool _isOut(cart_api.Item item) => item.stock.status.toLowerCase() == 'out';
int _axisOf(cart_api.Item item) => item.axis is num ? (item.axis as num).toInt() : 0;
double _addOf(cart_api.Item item) => item.add is num ? (item.add as num).toDouble() : 0.0;

/// One cart line for every bulk item of the same lens and eye.
CartLine? _bulkLine(AppState s, List<cart_api.Item> items) {
  final prod = _productOf(s, items.first);
  final eye = _eyeOf(items.first);
  final isSv = prod.ptype == LensType.sv;

  // The box a power has in the grid of range [li], so Edit opens the grid with its quantities filled in.
  String keyIn(cart_api.Item item, Set<String> cells) {
    final sph = jsNum(_zero(item.sph)), cyl = jsNum(_zero(item.cyl)), ax = _axisOf(item);
    if (isSv) return '$sph|$cyl';
    final add = jsNum(_zero(_addOf(item)));
    final withAxis = '$sph/$cyl@$ax|$add';
    return ax > 0 && cells.contains(withAxis) ? withAxis : '$sph/$cyl|$add';
  }

  var li = 0;
  var cells = s.logic.lineGrid(prod, 0).cells;
  for (var i = 0; i < prod.lines.length; i++) {
    final own = s.logic.lineGrid(prod, i).cells;
    if (items.every((x) => own.contains(keyIn(x, own)))) {
      li = i;
      cells = own;
      break;
    }
  }

  final grid = <String, double>{};
  var amount = 0.0, qty = 0.0;
  for (final item in items) {
    final q = eye == 'P' && item.unit.toLowerCase() == 'piece' ? item.quantity / 2.0 : item.quantity.toDouble();
    final k = keyIn(item, cells);
    grid[k] = (grid[k] ?? 0) + q;
    qty += q;
    amount += item.lineTotal.toDouble();
  }
  final line = s.logic.makeGridLine(prod.id, li, grid, eye: eye);
  if (line == null) return null;
  final pairs = eye == 'P' ? qty : qty / 2.0;
  final first = items.first;
  final price = amount > 0 && pairs > 0 ? amount / pairs : (first.unit.toLowerCase() == 'piece' ? first.unitPrice * 2 : first.unitPrice).toDouble();
  if (price > 0) line.price = price;
  line
    ..grp = 'bulk'
    ..apiOut = items.every(_isOut);
  return line;
}

CartLine? _parcelLine(AppState s, cart_api.Item item) {
  final prod = _productOf(s, item);
  final eye = _eyeOf(item), q = item.quantity.toDouble();
  final double qR, qL;
  if (eye == 'R') {
    qR = q;
    qL = 0;
  } else if (eye == 'L') {
    qR = 0;
    qL = q;
  } else {
    qR = qL = item.unit.toLowerCase() == 'piece' ? q / 2.0 : q;
  }
  final pairs = (qR + qL) / 2.0;
  if (pairs <= 0) return null;
  final rx = Rx(sph: item.sph, cyl: item.cyl, axis: _axisOf(item), add: _addOf(item));
  final at = s.logic.exactLine(prod, rx);
  final li = at < 0 ? 0 : at;
  final line = s.logic.makeLine(Match(p: prod, li: li, liL: li, uR: rx, uL: null, mto: prod.rx), qR, qL, asked: rx, askedL: null);
  final price = item.lineTotal > 0 ? item.lineTotal / pairs : (item.unit.toLowerCase() == 'piece' ? item.unitPrice * 2 : item.unitPrice).toDouble();
  if (price > 0) line.price = price;
  line
    ..grp = 'parcel'
    ..apiOut = _isOut(item);
  return line;
}

/// Makes the phone's cart the same as the server's cart. A line that did not change stays the same line
/// (so nothing jumps or blinks); lines the server does not have go, new ones are added at the end.
void syncCartFromApi(AppState s, List<cart_api.Item> items) {
  final bulk = <String, List<cart_api.Item>>{};
  final fresh = <(CartLine, List<String>)>[];
  void add(CartLine? line, List<cart_api.Item> from) {
    if (line != null)
      fresh.add((
        line,
        [
          for (final x in from)
            if (x.id.isNotEmpty) x.id
        ]
      ));
  }

  for (final item in items) {
    if (item.orderType.toLowerCase() == 'bulk') {
      bulk.putIfAbsent('${item.productId.id}|${_eyeOf(item)}', () => []).add(item);
    }
  }
  for (final group in bulk.values) {
    add(_bulkLine(s, group), group);
  }
  for (final item in items) {
    if (item.orderType.toLowerCase() != 'bulk') add(_parcelLine(s, item), [item]);
  }

  final shown = [
    for (final c in s.cart)
      if (s.isApiLine(c)) c
  ];
  final ids = <CartLine, List<String>>{};
  final itemsOf = <CartLine, List<cart_api.Item>>{};
  final byId = {for (final x in items) x.id: x};
  final added = <CartLine>[];
  // The same lens and quantity for the right and for the left eye are two lines: each finds its own first.
  final places = List<int>.filled(fresh.length, -1);
  final taken = <int>{};
  for (final sameEye in const [true, false]) {
    for (var i = 0; i < fresh.length; i++) {
      if (places[i] >= 0) continue;
      final line = fresh[i].$1, key = _lineKey(s, line), eye = _eyeOfLine(line);
      // an item the server keeps without its eye may still be the one-eye line on the phone
      if (!sameEye && eye != 'P') continue;
      final at = List<int>.generate(shown.length, (j) => j)
          .firstWhere((j) => !taken.contains(j) && _lineKey(s, shown[j]) == key && (!sameEye || _eyeOfLine(shown[j]) == eye), orElse: () => -1);
      if (at >= 0 && taken.add(at)) places[i] = at;
    }
  }
  for (var i = 0; i < fresh.length; i++) {
    final (line, lineIds) = fresh[i];
    final at = places[i];
    if (at < 0) {
      added.add(line);
      ids[line] = lineIds;
      itemsOf[line] = [for (final x in lineIds) byId[x]!];
    } else {
      final old = shown[at]
        ..price = line.price
        ..apiOut = line.apiOut;
      ids[old] = lineIds;
      itemsOf[old] = [for (final x in lineIds) byId[x]!];
    }
  }
  _apiCartItemIds
    ..clear()
    ..addAll(ids);
  _apiItems
    ..clear()
    ..addAll(itemsOf);
  s.replaceCart([
    for (final c in s.cart)
      if (!s.isApiLine(c) || ids.containsKey(c)) c,
    ...added,
  ]);
}

// ---------------------------------------------------------------- cart actions

/// The line and its server ids. A line added a moment ago has no ids yet: the server's cart is read first.
/// No ids means the server does not have the line.
Future<(CartLine, List<String>)> _idsOf(ProviderContainer container, AppState s, CartLine line) async {
  if (!s.isApiLine(line)) return (line, const <String>[]);
  final known = _apiCartItemIds[line];
  if (known != null && known.isNotEmpty) return (line, known);
  final key = _lensKey(s, line);
  for (var i = 0; i < 2; i++) {
    if (i > 0) refreshCart(container);
    final res = await container.read(cartListProvider.future);
    _check(res.error, res.message, 'Could not read your cart. Try again.');
    syncCartFromApi(s, res.data.items);
    final own = _apiCartItemIds[line];
    if (own != null && own.isNotEmpty) return (line, own);
    for (final c in s.cart) {
      if (s.isApiLine(c) && _lensKey(s, c) == key && (_apiCartItemIds[c]?.isNotEmpty ?? false)) return (c, _apiCartItemIds[c]!);
    }
  }
  return (line, const <String>[]);
}

Future<String?> _removeIds(AuthService service, List<String> ids) async {
  if (ids.isEmpty) return null;
  final res = await service.removeFromCartData(itemIds: ids);
  _check(res.error, res.message, 'Could not remove this item. Try again.');
  return res.message;
}

/// Remove / Clear all: only the lines being removed show the small loader.
Future<void> removeCartLines(ProviderContainer container, AppState s, List<CartLine> lines) async {
  final todo = [
    for (final x in lines)
      if (!s.isBusy(x)) x
  ];
  if (todo.isEmpty) return;
  s.setBusy(todo, true);
  try {
    final ids = <String>{};
    final gone = <CartLine>{};
    for (final x in todo) {
      final (now, own) = await _idsOf(container, s, x);
      ids.addAll(own);
      gone
        ..add(x)
        ..add(now);
    }
    final msg = await _removeIds(container.read(authServiceProvider), ids.toList());
    s.sound.remove();
    s.dropCartLines(gone);
    s.toast(msg?.trim().isNotEmpty == true ? msg! : 'Removed from cart');
  } catch (e) {
    s.toast(cartErrorText(e, 'Could not remove this item. Try again.'));
  } finally {
    s.setBusy(todo, false);
    refreshCart(container);
  }
}

/// Save for later: the line shows the small loader, then goes to the Saved for later list below.
Future<void> saveCartLineForLater(ProviderContainer container, AppState s, CartLine line) async {
  if (s.isBusy(line)) return;
  if (!s.isApiLine(line)) {
    s.saveForLater(s.cart.indexOf(line));
    return;
  }
  s.setBusy([line], true);
  try {
    final (now, ids) = await _idsOf(container, s, line);
    if (ids.isEmpty) throw const CartException('This item is no longer in your cart.');
    final service = container.read(authServiceProvider);
    String? msg;
    // A bulk line has one item per power: every one of them is saved, not only the first.
    for (final id in ids) {
      final res = await service.saveForLaterData(itemId: id, choice: 'save_for_later');
      _check(res.error, res.message, 'Could not save this item for later. Try again.');
      msg = res.message;
    }
    s.dropCartLines({line, now});
    s.toast(msg?.trim().isNotEmpty == true ? msg! : 'Saved for later');
  } catch (e) {
    s.toast(cartErrorText(e, 'Could not save this item for later. Try again.'));
  } finally {
    s.setBusy([line], false);
    refreshCart(container);
    container.invalidate(getSaveLetterProvider);
  }
}

/// The add-to-cart items of a cart line.
({List<AddToCartBodyItem> items, String unit}) cartItemsOf(AppState s, CartLine c) {
  final p = s.product(c.pid!);
  final id = p.apiId!.trim();
  final hasAxisAdd = p.ptype != LensType.sv;
  num whole(double v) {
    final n = double.parse(v.toStringAsFixed(1));
    return n == n.roundToDouble() ? n.toInt() : n;
  }

  AddToCartBodyItem item(Rx x, double q, String unit, [String? eye]) => AddToCartBodyItem(
        productId: id,
        sph: x.sph,
        cyl: x.cyl,
        axis: hasAxisAdd && x.cyl != 0 && x.axis != 0 ? x.axis : null,
        add: hasAxisAdd && x.add != 0 ? x.add : null,
        quantity: whole(q),
        unit: unit,
        eye: eye,
      );

  if (c.kind == 'grid') {
    final unit = c.eye == 'R' || c.eye == 'L' ? 'piece' : 'pair';
    return (
      items: [
        for (final e in c.grid.entries)
          if (e.value > 0) item(s.logic.cellPower(p, e.key), e.value, unit, c.eye),
      ],
      unit: unit,
    );
  }
  if (c.rxL != null) {
    return (items: [if (c.qR > 0) item(c.rx, c.qR, 'piece', 'R'), if (c.qL > 0) item(c.rxL!, c.qL, 'piece', 'L')], unit: 'piece');
  }
  if (c.qR == c.qL) return (items: [item(c.rx, c.qR, 'pair')], unit: 'pair');
  return (items: [item(c.rx, c.qR + c.qL, 'piece', _eyeOfLine(c))], unit: 'piece');
}

Future<void> _postLine(AuthService service, AppState s, CartLine c) {
  final b = cartItemsOf(s, c);
  return postCartItems(service, items: b.items, unit: b.unit, orderType: c.group);
}

/// The server's item of a line whose quantity can be changed in place; null when it cannot: the update call names
/// the lens and power only, so it must be the only item with them (not also in the bulk order or for the other eye).
cart_api.Item? _soleItem(CartLine now, CartLine next) {
  final own = _apiItems[now];
  if (now.kind != 'one' || now.rxL != null || own == null || own.length != 1) return null;
  if (next.group != now.group || _eyeOfLine(next) != _eyeOfLine(now)) return null;
  final x = own.single;
  final same = _apiItems.values.expand((l) => l).where((o) =>
      o.productId.id == x.productId.id && _zero(o.sph) == _zero(x.sph) && _zero(o.cyl) == _zero(x.cyl) && _axisOf(o) == _axisOf(x) && _addOf(o) == _addOf(x));
  return same.length == 1 ? x : null;
}

/// POST /customer/order/update-cart-quantity for the item [x], now ordered as in [next].
Future<void> _updateQty(AuthService service, cart_api.Item x, CartLine next) async {
  final piece = x.unit.toLowerCase().startsWith('p') && !x.unit.toLowerCase().startsWith('pa');
  final q = piece ? next.qR + next.qL : (next.qR + next.qL) / 2;
  final res = await service.updateCartQuantity(
    UpdateCartQuantityBodyModel(
      productId: x.productId.id,
      sph: x.sph,
      cyl: x.cyl == 0 ? null : x.cyl,
      axis: x.cyl == 0 || _axisOf(x) == 0 ? null : _axisOf(x),
      add: _addOf(x) == 0 ? null : _addOf(x),
      quantity: q == q.roundToDouble() ? q.toInt() : q,
      unit: piece ? 'piece' : 'pair',
    ),
  );
  _check(res.error, res.message, 'Could not change the quantity. Try again.');
}

/// Changes a line that is already in the cart (its quantity, or Parcel / Bulk) on the server too. A quantity is
/// changed in place; for the rest the old item is removed and the changed one added, and if adding fails the old
/// one is put back.
Future<void> changeCartLine(ProviderContainer container, AppState s, CartLine line, void Function(CartLine c) change, {required String done}) async {
  if (s.isBusy(line)) return;
  if (!s.isApiLine(line)) {
    change(line);
    s.refresh();
    s.toast(done);
    return;
  }
  s.setBusy([line], true);
  try {
    final service = container.read(authServiceProvider);
    final (now, ids) = await _idsOf(container, s, line);
    if (ids.isEmpty) throw const CartException('This item is no longer in your cart.');
    final next = now.copy();
    change(next);
    final sole = _soleItem(now, next);
    if (sole != null) {
      await _updateQty(service, sole, next);
    } else {
      await _removeIds(service, ids);
      try {
        await _postLine(service, s, next);
      } catch (_) {
        try {
          await _postLine(service, s, now);
        } catch (_) {}
        rethrow;
      }
    }
    change(now);
    s.refresh();
    s.toast(done);
  } catch (e) {
    s.toast(cartErrorText(e, 'Could not change this item. Try again.'));
  } finally {
    s.setBusy([line], false);
    refreshCart(container);
  }
}

/// Save for later on a sold-out lens: it is added to the server's cart with [post] and moved from there to Saved
/// for later. If the server cannot move it, it stays in the cart, where it can be saved too.
Future<void> saveSoldOutForLater(ProviderContainer container, AppState s, Match m, Future<void> Function() post) async {
  if (s.adding || s.loader != null) return;
  if (!s.allowCart) {
    s.toast('Add to cart is off for your login. Ask the shop owner to turn it on.');
    return;
  }
  s.setAdding(true);
  try {
    await post();
    var saved = false;
    try {
      refreshCart(container);
      final res = await container.read(cartListProvider.future);
      final service = container.read(authServiceProvider);
      final want = {_powerKey(m.p.ptype, m.uR), if (m.uL != null) _powerKey(m.p.ptype, m.uL!)};
      for (final x in res.data.items) {
        if (x.productId.id != m.p.apiId || x.orderType.toLowerCase() == 'bulk') continue;
        final rx = Rx(sph: x.sph, cyl: x.cyl, axis: _axisOf(x), add: _addOf(x));
        final st = x.stock;
        if (!want.contains(_powerKey(m.p.ptype, rx)) || !(st.status.toLowerCase() != 'in' || st.choices.contains('save_for_later'))) continue;
        final r = await service.saveForLaterData(itemId: x.id, choice: 'save_for_later');
        _check(r.error, r.message, 'Could not save this item for later. Try again.');
        saved = true;
      }
    } catch (_) {}
    s.toast(saved ? 'Saved for later. See it in your cart.' : 'Added to your cart.');
  } catch (e) {
    s.toast(cartErrorText(e, 'Could not save this lens for later. Try again.'));
  } finally {
    s.setAdding(false);
    refreshCart(container);
    container.invalidate(getSaveLetterProvider);
  }
}

/// Edit on a bulk line: opens its grid. The old items stay on the server until the changed grid is added.
Future<void> editCartGrid(ProviderContainer container, AppState s, CartLine line) async {
  if (s.isBusy(line)) return;
  s.setBusy([line], true);
  try {
    final (now, ids) = await _idsOf(container, s, line);
    final i = s.cart.indexOf(now);
    if (i < 0 || s.screen != 'cart') return;
    s.editGridLine(i);
    _gridEdit = ids.isEmpty ? null : (bulk: s.bulk, ids: ids);
  } catch (e) {
    s.toast(cartErrorText(e, 'Could not open this item. Try again.'));
  } finally {
    s.setBusy([line], false);
  }
}

/// Called before a grid is added: takes the items of the line being edited off the server's cart.
Future<void> removeEditedGrid(AuthService service, AppState s) async {
  final e = _gridEdit;
  if (e == null || !identical(e.bulk, s.bulk)) return;
  await _removeIds(service, e.ids);
  _gridEdit = null;
}

/// Change order on the Order placed screen: the lines of the cancelled order go back to the server's cart.
Future<void> putLinesBack(AuthService service, AppState s, List<CartLine> lines) async {
  for (final c in lines) {
    if (s.isApiLine(c)) await _postLine(service, s, c);
  }
}
