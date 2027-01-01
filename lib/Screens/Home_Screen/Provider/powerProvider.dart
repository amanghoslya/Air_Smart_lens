import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/SearchPowerBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/SearchPowerResModel.dart';
import 'package:air_smart_lens/core/models.dart';
import 'package:air_smart_lens/core/stock.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'productDetailsProvider.dart';

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

// ---------------------------------------------------------------- lenses that have a power

typedef PowerEye = ({double sph, double cyl, int axis, double add});

/// What the parcel results list asks for: the lens type and the power (the left eye only when it is ordered
/// with a power of its own, or when one eye of a progressive is ordered).
typedef PowerSearchQuery = ({String lensType, PowerEye right, PowerEye? left});

PowerSearchQuery powerSearchOf(AppState s) {
  PowerEye eye(Rx r) => (
        sph: s.fOff('sph') ? 0 : r.sph,
        cyl: s.fOff('cyl') ? 0 : r.cyl,
        axis: r.axis,
        add: r.add,
      );
  final left = s.rxL ?? (s.lens == LensType.prog && s.peye != 'P' ? s.rx : null);
  return (lensType: s.lens, right: eye(s.rx), left: left == null ? null : eye(left));
}

/// POST /customer/search/power: every lens that has the power, with its price and stock. One call, no pages.
final powerSearchProvider = FutureProvider.autoDispose.family<List<SearchPowerMatch>, PowerSearchQuery>((ref, q) async {
  // Opening a lens closes the list: it is kept for a few minutes, so Back shows it at the same place at once.
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());

  SearchPowerBodyRx rx(PowerEye e) => SearchPowerBodyRx(
        sph: e.sph,
        cyl: e.cyl,
        axis: e.axis == 0 ? 180 : e.axis,
        add: q.lensType == LensType.sv ? null : e.add,
      );
  try {
    final res = await ref.read(authServiceProvider).searchPower(
          SearchPowerBodyModel(lensType: q.lensType, rx: rx(q.right), rxL: q.left == null ? null : rx(q.left!)),
        );
    if (res.error == true || res.data == null) throw StateError(res.message ?? 'No answer');
    return res.data!.matches ?? const [];
  } catch (_) {
    link.close(); // a failed answer is not kept
    rethrow;
  }
});

// ---------------------------------------------------------------- stock of every power of a lens

final Set<String> _loading = {};

/// Reads the stock of every power of the API lens [p] and puts it on the screens (Low stock, Sold out, N/A in the
/// grid's boxes). Asked again only after half a minute. If it fails the lens keeps the status it had.
Future<void> loadPowerStock(ProviderContainer container, AppState s, Product p) async {
  final id = p.apiId?.trim() ?? '';
  if (id.isEmpty || id.contains('|') || p.rx || s.stock.powersFresh(id) || !_loading.add(id)) return;
  // the lens's details may hold the powers too; the product page has often read them already
  final details = container.listen(productDetailsProvider(id).future, (_, __) {}, onError: (_, __) {});
  try {
    final (powers, detail) = await (
      container.read(authServiceProvider).productPowers(id: id).then<dynamic>((r) => r.error == true ? null : r.data).catchError((_) => null),
      details.read().then((r) => r.data).catchError((_) => null),
    ).wait;
    final own = detail?.powers ?? const [];
    final dynamic sent = powers is Map ? powers['powers'] : powers;
    final list = own.isNotEmpty ? own : (sent is List ? sent : const []);
    if (list.isEmpty) return;
    final stock = readPowers(p.ptype, list, lowAt: _num(detail?.lowStockThreshold) ?? 15);
    // The details list every power the lens is kept in, so the others are N/A. Only when the list fits the lens's
    // grid: otherwise a lens could not be ordered at all.
    final cells = s.logic.lineGrid(s.product(p.id), 0).cells;
    final fits = cells.any((k) => stock.containsKey(StockService.cellOf(k)));
    s.putPowers(id, stock, complete: own.isNotEmpty && fits);
  } catch (e) {
    debugPrint('powers of $id: $e');
  } finally {
    _loading.remove(id);
    details.close();
  }
}

/// The API's list of powers as the stock of each grid box.
Map<String, StockStatus> readPowers(String ptype, List<dynamic> list, {num lowAt = 15}) {
  final out = <String, StockStatus>{};
  for (final x in list) {
    if (x is! Map) continue;
    final sph = _num(x['sph']);
    if (sph == null) continue;
    final st = StockService.readStatus(
      status: x['status']?.toString(),
      inStock: x['in_stock'] is bool ? x['in_stock'] as bool : null,
      quantity: _num(x['quantity']),
      lowAt: lowAt <= 0 ? 15 : lowAt,
    );
    if (st != null) out[StockService.powerKey(ptype, sph: sph, cyl: _num(x['cyl']) ?? 0, add: _num(x['add']) ?? 0)] = st;
  }
  return out;
}

// ---------------------------------------------------------------- lab lens of an RX power

/// The lab lens that covers one eye's RX power. [productId] is null when the power has to go as an RX request.
typedef RxLens = ({String? productId, String name, num? pricePerPair});

/// GET /customer/rx/find for one eye. Kept for half a minute.
final rxLensProvider = FutureProvider.autoDispose.family<RxLens, PowerEye>((ref, eye) async {
  final link = ref.keepAlive(); // also while it loads: the screen may be left before the answer comes
  Timer? timer;
  ref.onDispose(() => timer?.cancel());
  try {
    final res = await ref.read(authServiceProvider).findRxLens(sph: eye.sph, cyl: eye.cyl, axis: eye.axis, add: eye.add);
    if (res.error == true) throw StateError(res.message ?? 'No answer');
    timer = Timer(const Duration(seconds: 30), link.close);
    return readRxLens(res.data);
  } catch (_) {
    link.close(); // a failed answer is not kept
    rethrow;
  }
});

RxLens readRxLens(dynamic data) {
  final d = data is Map ? data : const {};
  final p = d['product'] is Map ? d['product'] as Map : const {};
  String text(List<dynamic> from) => from.map((v) => '${v ?? ''}'.trim()).firstWhere((v) => v.isNotEmpty, orElse: () => '');
  final id = text([d['product_id'] is Map ? d['product_id']['_id'] : d['product_id'], d['productId'], p['_id'], p['id']]);
  final request = d['rx_request'] is bool ? d['rx_request'] as bool : id.isEmpty;
  if (request || id.isEmpty) return (productId: null, name: '', pricePerPair: null);
  num? price;
  for (final v in [d['price_per_pair'], d['price'], d['customer_price'], p['customer_price'], p['price']]) {
    price ??= _num(v);
  }
  return (
    productId: id,
    name: text([p['product_name'], p['name'], d['product_name'], d['name']]),
    pricePerPair: price != null && price > 0 ? price : null,
  );
}

PowerEye rxEye(Rx r) => (sph: r.sph, cyl: r.cyl, axis: r.cyl == 0 ? 0 : r.axis, add: r.add);
