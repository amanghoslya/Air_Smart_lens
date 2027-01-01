/// Simulated stock, exactly as in the HTML prototype (30 Oct).
///
/// Four states per power, and the customer never sees a quantity:
/// Available · Low stock (still orderable) · Sold out (kept, but none now: can be pre-ordered) · N/A (not kept:
/// demand too low). For testing about 6% N/A, 9% sold out and 12% low stock.
///
/// The real app must take stock status from the ERP. Replace [StockService] with an API-backed version; the
/// quantity is used only for the cart's shortfall check and should come from the server at checkout.
library;

import 'js_compat.dart';
import 'models.dart';

enum StockMode {
  /// The prototype's per-power simulation (default).
  simulated,

  /// Every power in stock (the 24 Oct testing mode); only the RX progressive keeps "Made to order".
  allInStock,
}

class StockService {
  StockMode mode;
  StockService({this.mode = StockMode.simulated});

  /// The stock of every power of an API lens, by the lens's `_id` and then the power (see [cellOf]). Filled from
  /// GET /customer/product/{id}/powers and from the power search.
  final Map<String, Map<String, StockStatus>> _powers = {};

  /// The lenses whose list of powers is complete: a power that is not in it is not kept.
  final Set<String> _complete = {};

  /// A grid key without its axis: an API lens has one axis, so the rest names the power.
  static String cellOf(String key) => key.replaceFirst(_axis, '');
  static final _axis = RegExp(r'@\d+');

  /// The key of a power of an API lens, as the grid has it.
  static String powerKey(String ptype, {required num sph, required num cyl, num add = 0}) {
    String n(num v) => jsNum(v == 0 ? 0 : double.parse(v.toStringAsFixed(2))); // -0.0 and 0.0 are one power
    return ptype == LensType.sv ? '${n(sph)}|${n(cyl)}' : '${n(sph)}/${n(cyl)}|${n(add)}';
  }

  /// The words of the API for the stock of a power. Null when it says nothing about it.
  static StockStatus? readStatus({String? status, bool? inStock, num? quantity, num lowAt = 15}) {
    final w = (status ?? '').trim().toLowerCase().replaceAll(' ', '_');
    if (w == 'not_kept' || w == 'na' || w == 'n/a') return const StockStatus('na');
    if (w == 'made_to_order' || w == 'mto') return const StockStatus('mto');
    if (w == 'coming_soon') return const StockStatus('soon');
    if (w == 'out_of_stock' || w == 'sold_out' || w == 'out' || inStock == false || (quantity != null && quantity <= 0)) {
      return const StockStatus('zero', qty: 0);
    }
    if (w.isEmpty && inStock == null && quantity == null) return null;
    return StockStatus('in', low: w == 'low' || w == 'low_stock' || (quantity != null && quantity <= lowAt), qty: quantity?.floor() ?? 999);
  }

  /// Keeps the powers of the lens [apiId]. [complete]: a power that is missing here is not kept (N/A).
  void setPowers(String apiId, Map<String, StockStatus> powers, {bool complete = false}) {
    _powers[apiId] = powers;
    complete ? _complete.add(apiId) : _complete.remove(apiId);
    _readAt[apiId] = DateTime.now();
  }

  final Map<String, DateTime> _readAt = {};

  /// The powers of this lens were read less than half a minute ago.
  bool powersFresh(String apiId) {
    final at = _readAt[apiId];
    return at != null && DateTime.now().difference(at) < const Duration(seconds: 30);
  }

  /// Keeps the stock of one power, as the power search sent it.
  void setPower(String apiId, String key, StockStatus st) => (_powers[apiId] ??= {})[cellOf(key)] = st;

  void clearPowers() {
    _powers.clear();
    _complete.clear();
    _readAt.clear();
  }

  /// The stock of one power of an API lens; null when the server has not said it yet.
  StockStatus? powerOf(Product p, String key) {
    final all = _powers[p.apiId];
    if (all == null) return null;
    return all[cellOf(key)] ?? (_complete.contains(p.apiId) ? const StockStatus('na') : null);
  }

  /// A range's status: made to order for the RX progressive, otherwise in stock (statuses are per power).
  StockStatus stockOf(Product p, int li) {
    if (p.rx) return const StockStatus('mto');
    if (p.apiId != null) {
      if (p.apiNa) return const StockStatus('na');
      if (p.apiAvailable == false) return const StockStatus('zero', qty: 0);
      return const StockStatus('in', qty: 999);
    }
    return const StockStatus('in', qty: 999);
  }

  /// One power of a range, by its grid key (see `LensLogic.cellKey`).
  StockStatus cellStock(Product p, int li, String key) {
    if (p.rx) return const StockStatus('mto');
    if (p.apiId != null) return powerOf(p, key) ?? stockOf(p, li);
    if (mode == StockMode.allInStock) return const StockStatus('in', qty: 999);
    final r = jsHash('so:${p.id}:$li:$key');
    if (r < 0.06) return const StockStatus('na');
    if (r < 0.15) return StockStatus('zero', qty: 0, eta: '~${5 + (r * 120).floor()} days');
    final r2 = jsHash('q:${p.id}:$li:$key');
    return r < 0.27 ? StockStatus('in', low: true, qty: 2 + (r2 * 10).floor()) : StockStatus('in', qty: 30 + (r2 * 220).floor());
  }
}
