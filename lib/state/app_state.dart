// import 'dart:async';
// import 'dart:collection';
// import 'dart:convert';
// import 'dart:math' as math;

// import 'package:flutter/foundation.dart';
// import 'package:hive_flutter/hive_flutter.dart';

// import '../core/brands.dart';
// import '../core/Data/responseModel/brandsResModel.dart';
// import '../core/Data/responseModel/catalogResModel.dart' as catalog_res;
// import '../core/Data/responseModel/productDetailsResModel.dart';
// import '../core/catalog_data.dart';
// import '../core/format.dart';
// import '../core/js_compat.dart';
// import '../core/logic.dart';
// import '../core/models.dart';
// import '../core/quantity.dart';
// import '../core/stock.dart';
// import '../data/content.dart';
// import '../data/ordering_api.dart';
// import '../services/device_store.dart';
// import '../services/sound_service.dart';

// /// Who is using the app. Vishal sets four switches per account and staff login:
// /// show prices, show availability, add to cart, place order.
// class Persona {
//   final bool price;
//   final bool order;
//   final String send;
//   const Persona(this.price, this.order, this.send);
//   static const all = {
//     'owner': Persona(true, true, 'Place order'),
//     'staff': Persona(true, false, 'Save to shop cart'),
//     'sub': Persona(false, false, 'Send to my distributor'),
//   };
// }

// class ProdView {
//   int? mi; // index into matches (product opened from a power)
//   int? pid; // product opened from a brand, search or favorites
//   double n; // quantity
//   bool scan; // opened from a scanned QR code
//   ProdView({this.mi, this.pid, this.n = 1, this.scan = false});
// }

// class BulkState {
//   int? pid;
//   int li;
//   Map<String, double> grid; // pairs, or lenses for a one-eye progressive grid
//   String? sel;
//   String eye; // progressive grids: 'P' pair, 'R' / 'L' one eye

//   /// 5 Nov: every range of the product keeps its own grid while the customer moves between range tabs.
//   /// `grids` holds one grid per range index; `grid` is the grid of the open range.
//   Map<int, Map<String, double>> grids;

//   /// Set when a cart line is reopened on the grid: it goes back into the same order.
//   String? grp;
//   BulkState({this.pid, this.li = 0, Map<String, double>? grid, this.sel, this.eye = 'P', this.grp})
//       : grid = grid ?? {},
//         grids = {};
// }

// class RxDetails {
//   String ref, idx, coat, note;
//   int? pick;
//   RxDetails({this.ref = '', this.idx = '', this.coat = '', this.note = '', this.pick});
// }

// class LastOrder {
//   final double n;
//   final double v;
//   final List<CartLine> cart;
//   final DateTime until;
//   bool cancelled;
//   final String as;
//   final String number;
//   String? id; // the order's `_id` on the server, for Cancel order
//   final String group; // 'parcel' or 'bulk' (5 Nov: each is placed on its own)
//   LastOrder({required this.n, required this.v, required this.cart, required this.until, required this.as, required this.number, this.group = 'parcel'})
//       : cancelled = false;
//   bool get open => as == 'owner' && !cancelled && DateTime.now().isBefore(until);
// }

// /// A pre-order: a sold-out power held and sent as soon as stock arrives (not charged until then), or a whole
// /// range pre-ordered from the price list.
// class PreOrder {
//   final String kind; // 'power' or 'range'
//   final int pid, li;
//   final Rx? rx, rxL;
//   final double qR, qL, qty; // qty in pairs
//   final String eye; // 'H' single vision / KT, 'P' pair, 'R' / 'L' one eye
//   final String eta;
//   const PreOrder({
//     this.kind = 'power',
//     required this.pid,
//     required this.li,
//     this.rx,
//     this.rxL,
//     this.qR = 0,
//     this.qL = 0,
//     required this.qty,
//     this.eye = 'P',
//     this.eta = '',
//   });
// }

// /// The lock of a parcel order to one range of one lens.
// typedef RangeLock = ({int pid, int li});

// /// What a VOC1 code holds, in words (`qrInfo`).
// class QrInfo {
//   final String code;
//   final Product p;
//   final String eye;
//   final int li;
//   final String eyeTxt;
//   final List<String> pw;
//   final String range;
//   final String name;
//   const QrInfo({
//     required this.code,
//     required this.p,
//     required this.eye,
//     required this.li,
//     required this.eyeTxt,
//     required this.pw,
//     required this.range,
//     required this.name,
//   });
// }

// /// `lockInfo()`: the lens (and range) a parcel order is limited to.
// class LockInfo {
//   final Product p;
//   final int? li;
//   final List<PowerBlock> bx;
//   final bool cyl;
//   const LockInfo(this.p, this.li, this.bx, this.cyl);
// }

// class LoaderState {
//   final String text;
//   const LoaderState(this.text);
// }

// /// The whole app state, mirroring `S` in the HTML prototype, with its actions.
// class AppState extends ChangeNotifier {
//   final OrderingApi api;
//   final SoundService sound;
//   final DeviceStore store;
//   late final CatalogData data;
//   late final AccountContent content;
//   late final LensLogic logic;
//   late final List<String> brands;
//   final ValueNotifier<({String eye, String f, double v})?> wheelLive = ValueNotifier(null);
//   String loginMobile = '';
//   String loginCode = '';
//   bool loginOtpSent = false;

//   void setLoginOtpSent(bool v) {
//     loginOtpSent = v;
//     notifyListeners();
//   }

//   AppState({required this.api, required this.sound, DeviceStore? store}) : store = store ?? MemoryStore();

//   Future<void> init() async {
//     final d = await api.load();
//     data = d.catalog;
//     content = d.content;
//     logic = LensLogic(catalog: data.catalog, superMasters: data.superMasters, stock: api.stock, customer: data.customer);
//     brands = brandOrder(data.catalog);
//     wish = LinkedHashSet.of([data.meta.favs[0], data.meta.favs[3]]);
//     staffLogins = content.staffLogins;
//     // settings kept on the phone
//     final w = int.tryParse(store.getString('asl.welcome') ?? '') ?? -1;
//     welcomeI = (w + 1) % data.welcome.length; // a different welcome poster every time the app opens
//     store.setString('asl.welcome', '$welcomeI');
//     if (store.getString('asl.unit') == 'pcs') unit = 'pcs';
//     if (store.getString('asl.qrmake') == '0') qrMake = false;
//     final t = store.getString('asl.theme');
//     if (t == 'dark' || t == 'light') darkN.value = t == 'dark';
//     if (store.getString('vo_fb') == '0') sound.enabled = false;
//     try {
//       final v = jsonDecode(store.getString('asl.wishp') ?? '[]');
//       if (v is List) {
//         wishP = [
//           for (final x in v)
//             if (x is String && qrInfo(x) != null) x,
//         ];
//       }
//     } catch (_) {}
//     loginMobile = api.demoMobile ?? '';
//     loginCode = api.demoCode ?? '';

//     // Check saved session / token (auto-login):
//     String? token;
//     try {
//       if (Hive.isBoxOpen('userdata')) {
//         token = Hive.box('userdata').get('token')?.toString();
//       }
//     } catch (_) {}
//     token ??= store.getString('asl.token');

//     if (token != null && token.trim().isNotEmpty) {
//       screen = 'home';
//       // the login's role is kept too, so a sub-customer is still a sub-customer after the app is opened again
//       try {
//         if (Hive.isBoxOpen('userdata') && Hive.box('userdata').get('isSubCustomer') == true) persona = 'sub';
//       } catch (_) {}
//     }
//   }

//   List<Product> get catalog => data.catalog;

//   /// The customer from GET /customer/profile; the sample account only until the profile has arrived.
//   Customer get cust => apiCustomer ?? data.customer;
//   Customer? apiCustomer;

//   /// Puts the profile's name, tier, credit limit and outstanding everywhere the app shows them.
//   void applyProfileCustomer({String? name, String? tier, num? limit, num? outstanding}) {
//     final n = name?.trim() ?? '', t = tier?.trim() ?? '';
//     final next = Customer(
//       name: n,
//       tier: t,
//       tierFactor: data.customer.tierFactor,
//       limit: (limit ?? 0).round(),
//       outstanding: (outstanding ?? 0).round(),
//     );
//     final old = apiCustomer;
//     if (old != null && old.name == next.name && old.tier == next.tier && old.limit == next.limit && old.outstanding == next.outstanding) return;
//     apiCustomer = next;
//     notifyListeners();
//   }

//   /// True when a customer is signed in (a token is saved on this phone).
//   bool get signedIn {
//     try {
//       if (Hive.isBoxOpen('userdata') && (Hive.box('userdata').get('token')?.toString().trim() ?? '').isNotEmpty) return true;
//     } catch (_) {}
//     return (store.getString('asl.token') ?? '').trim().isNotEmpty;
//   }

//   StockService get stock => api.stock;
//   Product product(int pid) => logic.product(pid);

//   final Map<String, int> _apiPidByKey = {};
//   int _nextApiPid = 100000;

//   /// The lens the app already knows by its API `_id`, or null.
//   Product? productByApiId(String id) {
//     final pid = _apiPidByKey[id.trim()];
//     return pid == null ? null : logic.extraProducts[pid];
//   }

//   /// True for a cart line of an API lens: the server's cart has it too.
//   bool isApiLine(CartLine c) {
//     if (c.pid == null) return false;
//     final id = product(c.pid!).apiId?.trim() ?? '';
//     return id.isNotEmpty && !id.contains('|');
//   }

//   static String _resolveAppLensType(String? raw, String fallback) {
//     final clean = (raw ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
//     if (clean.contains('single') || clean == 'sv') return LensType.sv;
//     if (clean.contains('kt') || clean.contains('bifocal')) return LensType.kt;
//     if (clean.contains('prog')) return LensType.prog;
//     return fallback;
//   }

//   /// Registers (or updates) an API catalog item as a [Product] so results, details,
//   /// favorites, cart and checkout work identically to catalog products.
//   Product registerApiProduct(catalog_res.ListElement el, {required String fallbackLensType}) {
//     final key = (el.id?.trim().isNotEmpty == true)
//         ? el.id!.trim()
//         : '${el.brand ?? ''}|${el.productName ?? ''}|${el.coating ?? ''}|${el.index ?? ''}|${el.rangeLabel ?? ''}|${el.productCode ?? ''}';
//     final pid = _apiPidByKey.putIfAbsent(key, () => _nextApiPid++);

//     final ptype = _resolveAppLensType(el.lensType, fallbackLensType);
//     final rawBrand = (el.brand?.trim().isNotEmpty == true) ? el.brand!.trim() : (el.productName?.trim().isNotEmpty == true ? el.productName!.trim() : 'LENS');
//     final brandUpper = rawBrand.toUpperCase();
//     final idxStr = el.index != null ? el.index!.toStringAsFixed(2) : '';
//     final coatingStr = (el.coating ?? '').trim();
//     final baseStr = (el.base ?? '').trim();
//     final nameStr = (el.productName?.trim().isNotEmpty == true)
//         ? el.productName!.trim()
//         : '${bname(brandUpper)} ${coatingStr.isNotEmpty ? coatingStr : 'HC'} $idxStr'.trim();

//     final isMto = (el.lensNature ?? '').toLowerCase().contains('rx') ||
//         (el.lensNature ?? '').toLowerCase().contains('made to order') ||
//         (el.lensType ?? '').toLowerCase().contains('rx');

//     var sMin = (el.minSph ?? -10).toDouble().clamp(-20.0, 10.0);
//     var sMax = (el.maxSph ?? 6).toDouble().clamp(-20.0, 10.0);
//     if (sMin > sMax) {
//       final tmp = sMin;
//       sMin = sMax;
//       sMax = tmp;
//     }
//     var cMin = (el.minCyl ?? -4).toDouble().clamp(-6.0, 6.0);
//     var cMax = (el.maxCyl ?? 4).toDouble().clamp(-6.0, 6.0);
//     if (cMin > cMax) {
//       final tmp = cMin;
//       cMin = cMax;
//       cMax = tmp;
//     }
//     final sStep = (el.stepSph != null && el.stepSph! >= 0.25) ? el.stepSph!.toDouble() : 0.25;
//     final cStep = (el.stepCyl != null && el.stepCyl! >= 0.25) ? el.stepCyl!.toDouble() : 0.25;
//     final ax = (el.axis != null && el.axis! > 0) ? el.axis!.round() : null;

//     final rangeStr = (el.rangeLabel?.trim().isNotEmpty == true)
//         ? el.rangeLabel!.trim()
//         : (el.minSph != null && el.maxSph != null ? '${fmt(el.minSph!)} to ${fmt(el.maxSph!)}' : 'Standard');

//     final addStr = (el.minAdd != null && el.maxAdd != null) ? 'ADD ${fmt(el.minAdd!)} to ${fmt(el.maxAdd!)}' : '';
//     final double? addMinVal =
//         (el.minAdd != null && el.maxAdd != null && el.minAdd! > 0 && el.maxAdd! > 0) ? math.min(el.minAdd!.toDouble(), el.maxAdd!.toDouble()) : null;
//     final double? addMaxVal =
//         (el.minAdd != null && el.maxAdd != null && el.minAdd! > 0 && el.maxAdd! > 0) ? math.max(el.minAdd!.toDouble(), el.maxAdd!.toDouble()) : null;
//     final priceInt = (el.customerPrice != null && el.customerPrice! > 0) ? el.customerPrice!.round() : null;
//     final imgUrl =
//         (el.productImage?.trim().isNotEmpty == true) ? el.productImage!.trim() : (el.brandImage?.trim().isNotEmpty == true ? el.brandImage!.trim() : null);

//     final line = PriceLine(
//       dia: el.diameter?.round(),
//       range: rangeStr,
//       add: addStr,
//       axis: ax != null ? '$ax' : '',
//       price: priceInt,
//       status: 'ok',
//       read: rangeStr,
//       boxes: [
//         PowerBlock(
//           s: [sMin, sMax],
//           c: [cMin, cMax],
//           ss: sStep,
//           cs: cStep,
//           cross: el.sphereSmallerThanCylinder == true,
//           ax: ax,
//           addMin: addMinVal,
//           addMax: addMaxVal,
//         ),
//       ],
//     );

//     final product = Product(
//       id: pid,
//       brand: brandUpper,
//       name: nameStr,
//       coating: coatingStr,
//       base: baseStr,
//       ptype: ptype,
//       rx: isMto,
//       index: idxStr,
//       material: (el.lensNature?.trim().isNotEmpty == true) ? el.lensNature!.trim() : indexNames[idxStr],
//       features: baseStr.isNotEmpty ? baseStr : null,
//       lines: [line],
//       apiId: key,
//       imageUrl: imgUrl,
//       apiAvailable: el.available,
//       apiNa: el.nAFlag == true,
//       apiWished: el.isWishlisted,
//     );

//     logic.extraProducts[pid] = product;
//     return product;
//   }

//   /// Updates or registers a [Product] using live Product Details API data (`Data`).
//   Product updateProductFromDetails(Data d, {Product? existing}) {
//     final key = d.id?.trim() ?? '';
//     final pid = existing?.id ?? (key.isNotEmpty ? _apiPidByKey.putIfAbsent(key, () => _nextApiPid++) : _nextApiPid++);
//     final fallbackLensType = existing?.ptype ?? lens;
//     final ptype = _resolveAppLensType(d.lensType, fallbackLensType);

//     final rawBrand =
//         (d.brandName?.trim().isNotEmpty == true) ? d.brandName!.trim() : ((d.brand?.trim().isNotEmpty == true) ? d.brand!.trim() : (existing?.brand ?? 'LENS'));
//     final brandUpper = rawBrand.toUpperCase();

//     final idxStr = d.index != null ? d.index!.toStringAsFixed(2) : (existing?.index ?? '');

//     final coatingStr = (d.coating?.trim().isNotEmpty == true) ? d.coating!.trim() : (existing?.coating ?? '');

//     final baseStr = (d.base?.trim().isNotEmpty == true) ? d.base!.trim() : (existing?.base ?? '');

//     final nameStr = (d.productName?.trim().isNotEmpty == true)
//         ? d.productName!.trim()
//         : (existing?.name ?? '${bname(brandUpper)} ${coatingStr.isNotEmpty ? coatingStr : 'HC'} $idxStr'.trim());

//     final isMto = (d.lensNature ?? '').toLowerCase().contains('rx') ||
//         (d.lensNature ?? '').toLowerCase().contains('made to order') ||
//         (d.lensType ?? '').toLowerCase().contains('rx') ||
//         (existing?.rx ?? false);

//     var sMin = (d.minSph ?? -10).toDouble().clamp(-20.0, 10.0);
//     var sMax = (d.maxSph ?? 6).toDouble().clamp(-20.0, 10.0);
//     if (sMin > sMax) {
//       final tmp = sMin;
//       sMin = sMax;
//       sMax = tmp;
//     }
//     var cMin = (d.minCyl ?? -4).toDouble().clamp(-6.0, 6.0);
//     var cMax = (d.maxCyl ?? 4).toDouble().clamp(-6.0, 6.0);
//     if (cMin > cMax) {
//       final tmp = cMin;
//       cMin = cMax;
//       cMax = tmp;
//     }
//     final sStep = (d.stepSph != null && d.stepSph! >= 0.25) ? d.stepSph!.toDouble() : 0.25;
//     final cStep = (d.stepCyl != null && d.stepCyl! >= 0.25) ? d.stepCyl!.toDouble() : 0.25;
//     final ax = (d.axis != null && d.axis! > 0) ? d.axis!.round() : null;

//     final rangeStr = (d.rangeLabel?.trim().isNotEmpty == true)
//         ? d.rangeLabel!.trim()
//         : (existing != null && existing.lines.isNotEmpty
//             ? existing.lines.first.range
//             : (d.minSph != null && d.maxSph != null ? '${fmt(d.minSph!.toDouble())} to ${fmt(d.maxSph!.toDouble())}' : 'Standard'));

//     final addStr = (d.minAdd != null && d.maxAdd != null) ? 'ADD ${fmt(d.minAdd!.toDouble())} to ${fmt(d.maxAdd!.toDouble())}' : '';
//     final existingBox = existing != null && existing.lines.isNotEmpty && existing.lines.first.boxes.isNotEmpty ? existing.lines.first.boxes.first : null;
//     final double? addMinVal =
//         (d.minAdd != null && d.maxAdd != null && d.minAdd! > 0 && d.maxAdd! > 0) ? math.min(d.minAdd!.toDouble(), d.maxAdd!.toDouble()) : existingBox?.addMin;
//     final double? addMaxVal =
//         (d.minAdd != null && d.maxAdd != null && d.minAdd! > 0 && d.maxAdd! > 0) ? math.max(d.minAdd!.toDouble(), d.maxAdd!.toDouble()) : existingBox?.addMax;
//     final rawPrice =
//         (d.pricePerPair != null && d.pricePerPair! > 0) ? d.pricePerPair : ((d.customerPrice != null && d.customerPrice! > 0) ? d.customerPrice : null);
//     final priceInt = rawPrice != null ? rawPrice.round() : (existing != null && existing.lines.isNotEmpty ? existing.lines.first.price : null);

//     final imgUrl = (d.productImage?.trim().isNotEmpty == true)
//         ? d.productImage!.trim()
//         : ((d.brandImage?.trim().isNotEmpty == true) ? d.brandImage!.trim() : existing?.imageUrl);

//     final line = PriceLine(
//       dia: d.diameter?.round() ?? (existing != null && existing.lines.isNotEmpty ? existing.lines.first.dia : null),
//       range: rangeStr,
//       add: addStr,
//       axis: ax != null ? '$ax' : (existing != null && existing.lines.isNotEmpty ? existing.lines.first.axis : ''),
//       price: priceInt,
//       status: 'ok',
//       read: rangeStr,
//       boxes: [
//         PowerBlock(
//           s: [sMin, sMax],
//           c: [cMin, cMax],
//           ss: sStep,
//           cs: cStep,
//           cross: d.sphereSmallerThanCylinder == true,
//           ax: ax,
//           addMin: addMinVal,
//           addMax: addMaxVal,
//         ),
//       ],
//     );

//     final updated = Product(
//       id: pid,
//       brand: brandUpper,
//       name: nameStr,
//       coating: coatingStr,
//       base: baseStr,
//       ptype: ptype,
//       rx: isMto,
//       index: idxStr,
//       material: (d.lensNature?.trim().isNotEmpty == true) ? d.lensNature!.trim() : (existing?.material ?? indexNames[idxStr]),
//       features: baseStr.isNotEmpty ? baseStr : existing?.features,
//       lines: [line],
//       apiId: key.isNotEmpty ? key : existing?.apiId,
//       imageUrl: imgUrl,
//       apiAvailable: d.available ?? existing?.apiAvailable,
//       apiNa: d.nAFlag ?? (existing?.apiNa ?? false),
//       apiWished: existing?.apiWished,
//     );

//     logic.extraProducts[pid] = updated;

//     if (prod != null && prod!.mi != null && prod!.mi! < matches.length) {
//       final currentMatch = matches[prod!.mi!];
//       if (currentMatch.p.id == pid || currentMatch.p.apiId == key) {
//         final re = logic.matchProduct(updated, currentMatch.uR, currentMatch.uL);
//         matches[prod!.mi!] = re != null
//             ? re.withIndex(prod!.mi!)
//             : Match(
//                 p: updated,
//                 li: 0,
//                 liL: 0,
//                 uR: currentMatch.uR,
//                 uL: currentMatch.uL,
//                 mto: updated.rx,
//                 mi: prod!.mi!,
//               );
//       }
//     }

//     return updated;
//   }

//   /// Matches an API catalog item against the currently dialled power; returns null when the
//   /// product's range does not cover it.
//   Match? apiMatchFor(catalog_res.ListElement el) {
//     final p = registerApiProduct(el, fallbackLensType: lens);
//     return logic.matchProduct(p, rx, rxL);
//   }

//   /// Opens the product page for a lens from the parcel results list. [n] is the quantity it starts
//   /// with: the one set on the power screen.
//   void openApiMatch(Match m, {double n = 1}) {
//     _resultsEpoch = screen == 'results' ? viewEpoch : null;
//     final indexed = m.withIndex(0);
//     matches = [indexed];
//     prod = ProdView(mi: 0, n: n);
//     go('product');
//   }

//   // ---------------- navigation ----------------
//   String screen = 'welcome';
//   List<String> hist = [];

//   /// Changes whenever the screen should start again at the top.
//   int viewEpoch = 0;

//   /// The last epoch handed out; epochs only grow, so a restored one is never reused by another screen.
//   int _epochSeq = 0;

//   /// The results list's epoch while one of its lenses' product page is open: Back restores it, so
//   /// the list comes back at the same scroll place.
//   int? _resultsEpoch;
//   bool _keepScroll = false;

//   // ---------------- parcel order ----------------
//   String lens = LensType.sv;
//   Rx rx = const Rx(sph: -2, cyl: -0.5, axis: 90, add: 2);
//   Rx? rxL;
//   String eye = 'R';
//   String field = 'sph';
//   final Set<String> optIdx = {};
//   final Set<String> optCoat = {};
//   int? only;
//   List<Match> matches = [];
//   ProdView? prod;
//   String peye = 'P';
//   double aq = 1;
//   double pickSign = -1;
//   bool rxMode = false;
//   RxDetails rxd = RxDetails();

//   // ---------------- stock order ----------------
//   BulkState bulk = BulkState();
//   String? stype;
//   String q = '';

//   // ---------------- browsing ----------------
//   String? brand;

//   /// The brand as the API sent it (picture, name, description, product count) for the brand page; null when the
//   /// page was opened without it.
//   BrandItem? brandInfo;
//   String btab = 'All';
//   String? plBrand;

//   // ---------------- session ----------------
//   final List<CartLine> cart = [];

//   /// 5 Nov: lines saved for later (never ordered; stock is checked again when moved back).
//   final List<CartLine> saved = [];

//   /// The group being checked out ('parcel' / 'bulk'), the cart view ('all' / 'parcel' / 'bulk') and the cart lines
//   /// whose power table is opened in full.
//   String? coGroup;
//   String cview = 'all';
//   final Set<int> cexp = {};

//   /// Where the order being built started (5 Nov): 'parcel' (the parcel flow), 'bulk' (the bulk flow) or 'free'
//   /// (brands, search, favourites, Shop by range, a product page). Free lines get Order as: Parcel / Bulk in the cart.
//   String via = 'free';
//   LastOrder? lastOrder;
//   double dropped = 0;
//   String persona = 'owner';
//   late LinkedHashSet<int> wish;
//   final LinkedHashSet<String> wishR = LinkedHashSet(); // saved ranges, 'pid:li'
//   List<String> wishP = []; // saved powers, as VOC1 codes
//   final Set<int> bopen = {}; // brand cards with their range details open
//   String remark = '';
//   final List<PreOrder> pre = [];

//   // ---------------- 29 Oct – 3 Nov ----------------
//   String unit = 'pairs'; // 'pairs' or 'pcs' (single vision and KT)
//   Map<String, bool> off = {'sph': false, 'cyl': false}; // SPH / CYL switched off on the wheels (3 Nov)
//   RangeLock? lockR; // parcel order inside one range
//   String pview = 'wheel'; // inside a range: 'wheel' or 'chart'
//   Map<String, double> pq = {}; // power chart quantities, grid key -> pairs (or lenses for one eye)
//   Map<int, Map<String, double>> pqs = {}; // 6 Nov: power chart quantities of the other ranges (Order by power)
//   int? pcLi; // 6 Nov: the range the power chart shows
//   /// 6 Nov: Order by power for a whole lens (free wheels over every range, range strip, chart with range tabs).
//   /// A range chosen on the product page works as before: that range only, no strip, no tabs.
//   bool byPow = false;
//   String? pcSel; // power chart: selected box
//   bool qrMake = true; // side menu › button beside each power: QR code (true) or Favorite (false)
//   bool? get dark => darkN.value; // null = follow the phone
//   final ValueNotifier<bool?> darkN = ValueNotifier(null);
//   String rgType = LensType.sv; // Shop by range
//   int rgI = 0;
//   String rgCode = '';
//   String rgRead = '';
//   String rgGroup = '';
//   int bulkPre = 0; // sold-out boxes pre-ordered by the last Add of a grid
//   List<String> myQR = []; // QR labels made on this phone
//   int welcomeI = -1;
//   String lang = 'en';
//   late List<StaffLogin> staffLogins;
//   bool get fb => sound.enabled;

//   // transient UI
//   String? toastMsg;
//   int toastId = 0;
//   Timer? _toastT;
//   LoaderState? loader;
//   Timer? _loaderT;
//   bool drawerOpen = false;

//   /// Cart lines with an API call running: only these show the small loader.
//   final Set<Object> _busy = {};
//   bool isBusy(Object x) => _busy.contains(x);
//   bool get anyBusy => _busy.isNotEmpty;
//   void setBusy(Iterable<Object> xs, bool on) {
//     on ? _busy.addAll(xs) : _busy.removeAll(xs);
//     notifyListeners();
//   }

//   /// Add to cart is running: the button shows a small loader and the screen takes no taps until it ends.
//   bool adding = false;
//   void setAdding(bool on) {
//     adding = on;
//     notifyListeners();
//   }

//   bool? apiAllowOrder;
//   bool? apiAllowCart;
//   bool? apiShowQuantity;
//   bool? apiHidePrice;
//   String? apiCheckoutAs;

//   void applyProfilePermissions({
//     bool? allowOrder,
//     bool? allowCart,
//     bool? showQuantity,
//     bool? hidePrice,
//     String? checkoutAs,
//   }) {
//     final changed =
//         apiAllowOrder != allowOrder || apiAllowCart != allowCart || apiShowQuantity != showQuantity || apiHidePrice != hidePrice || apiCheckoutAs != checkoutAs;
//     if (!changed) return;
//     apiAllowOrder = allowOrder;
//     apiAllowCart = allowCart;
//     apiShowQuantity = showQuantity;
//     apiHidePrice = hidePrice;
//     apiCheckoutAs = checkoutAs;
//     refresh();
//   }

//   bool get canOrder => apiAllowOrder ?? Persona.all[persona]!.order;
//   bool get showPrice => apiHidePrice != null ? !apiHidePrice! : Persona.all[persona]!.price;
//   bool get allowCart => apiAllowCart ?? true;
//   bool get showQuantity => apiShowQuantity ?? true;
//   bool get isSaveToShopCart => !canOrder || apiCheckoutAs == 'cart';
//   String pr(num v) => showPrice ? money(v) : '';
//   String tr(String s) => lang == 'hi' && hindi.containsKey(s) ? hindi[s]! : s;

//   // ---------------- core helpers ----------------

//   String? _lastScreen;

//   void _render({bool keep = false}) {
//     if (!(keep || _keepScroll)) viewEpoch = ++_epochSeq;
//     _keepScroll = false;
//     // every redraw closes the toast and the side menu, as render() did
//     _toastT?.cancel();
//     toastMsg = null;
//     drawerOpen = false;
//     _normalize();
//     if (screen == 'cart') cview = cartView; // a chosen group that is now empty shows All again
//     // a gentle heads-up when the cart opens with a line that cannot be supplied in full
//     if (screen == 'cart' && _lastScreen != 'cart' && cart.any((c) => logic.lineAvail(c) < c.qty)) {
//       Timer(const Duration(milliseconds: 220), sound.warn);
//     }
//     _lastScreen = screen;
//     // the cart nudge runs only while there is something in the cart (3 Nov)
//     if (cart.isEmpty) {
//       _nudgeT?.cancel();
//       nudge = false;
//     } else if (_nudgeT == null || !_nudgeT!.isActive) {
//       _armNudge();
//     }
//     notifyListeners();
//   }

//   /// Keep the current scroll position on the next render (`S.keepScroll = true`).
//   void refresh() => _render(keep: true);

//   /// The state fix-ups the HTML app did while drawing a screen.
//   void _normalize() {
//     if (screen == 'rx') {
//       if (lens != LensType.sv) {
//         rx = rx.copyWith(axis: nearestAx(rx.axis, lens));
//         if (rxL != null) rxL = rxL!.copyWith(axis: nearestAx(rxL!.axis, lens));
//       }
//       fitLock();
//       offFix();
//       if ((qKind(lens, peye) != 'P' || !rxMode) && rxL != null) {
//         // 30 Oct: a parcel pair is one power for both eyes; a different eye is ordered with Right / Left eye only
//         rxL = null;
//         eye = 'R';
//       }
//       if (!rxCols.contains(field)) field = 'sph';
//     }
//     if (screen == 'options' || screen == 'results') filtered();
//     if (screen == 'product') {
//       prod ??= ProdView(pid: data.meta.favs[0]);
//     }
//     if (screen == 'rxdetails') {
//       final m = logic.matchProducts(lens, rx, rxL).where((x) => x.mto).toList();
//       matches = [for (var i = 0; i < m.length; i++) m[i].withIndex(i)];
//       if (rxd.pick == null || rxd.pick! >= m.length) rxd.pick = m.isNotEmpty ? 0 : -1;
//     }
//   }

//   /// Screens where a new order is not yet parcel or bulk (5 Nov): lines added after them are 'free'.
//   static const freeScreens = {'home', 'shop', 'brands', 'brand', 'search', 'wishlist', 'rangetype', 'ranges', 'rangelist', 'favorites'};

//   void go(String sc, {bool push = true}) {
//     if (freeScreens.contains(sc)) via = 'free';
//     if (push && screen != sc) hist.add(screen);
//     screen = sc;
//     drawerOpen = false;
//     _render();
//   }

//   void back() {
//     if (screen == 'options') {
//       optIdx.clear();
//       optCoat.clear();
//     }
//     final from = screen;
//     screen = hist.isNotEmpty ? hist.removeLast() : 'home';
//     drawerOpen = false;
//     final restore = from == 'product' && screen == 'results' ? _resultsEpoch : null;
//     _resultsEpoch = null;
//     if (restore != null) {
//       viewEpoch = restore;
//       _render(keep: true);
//     } else {
//       _render();
//     }
//   }

//   void toast(String msg) {
//     _toastT?.cancel();
//     toastMsg = msg;
//     toastId++;
//     notifyListeners();
//     _toastT = Timer(const Duration(milliseconds: 2800), () {
//       toastMsg = null;
//       notifyListeners();
//     });
//   }

//   void showLoader(String text, int? ms, [VoidCallback? then]) {
//     _loaderT?.cancel();
//     loader = LoaderState(text);
//     notifyListeners();
//     if (ms != null) {
//       _loaderT = Timer(Duration(milliseconds: ms), () {
//         loader = null;
//         notifyListeners();
//         then?.call();
//       });
//     }
//   }

//   void hideLoader() {
//     _loaderT?.cancel();
//     loader = null;
//     notifyListeners();
//   }

//   void resetOrder() {
//     byPow = false;
//     off = {'sph': false, 'cyl': false};
//     rxMode = false;
//     pq = {};
//     pqs = {};
//     pcLi = null;
//     pcSel = null;
//     rxL = null;
//     eye = 'R';
//     only = null;
//     lockR = null;
//     peye = 'P';
//     aq = 1;
//     optIdx.clear();
//     optCoat.clear();
//   }

//   ({double n, double v}) get cartTotals {
//     var n = 0.0, v = 0.0;
//     for (final c in cart) {
//       n += c.qty;
//       v += c.qty * c.price;
//     }
//     return (n: n, v: v);
//   }

//   /// `rxCols()`: no CYL or AXIS wheel inside a lens or range made without cylinder.
//   List<String> get rxCols {
//     final base = lens == LensType.sv ? const ['sph', 'cyl'] : const ['sph', 'cyl', 'axis', 'add'];
//     final l = lockInfo;
//     return l != null && !l.cyl ? base.where((c) => c != 'cyl' && c != 'axis').toList() : base;
//   }

//   // ---------------- ordering inside one product or range (29 Oct) ----------------

//   LockInfo? get lockInfo {
//     if (rxMode || only == null) return null;
//     final p = product(only!);
//     if (p.rx) return null;
//     final li = lockR != null && lockR!.pid == p.id ? lockR!.li : null;
//     final bx = [
//       for (final i in li != null ? [li] : List.generate(p.lines.length, (i) => i)) ...p.lines[i].boxes,
//     ];
//     if (bx.isEmpty) return null;
//     return LockInfo(p, li, bx, bx.any((b) => b.c[0] != 0 || b.c[1] != 0));
//   }

//   static List<double> _uniqS(Iterable<double> a) => ({for (final v in a) toFixedNum(v)}.toList()..sort());

//   /// `lockVals(f, T)`: the values a field can take inside the lock, or null for any.
//   List<double>? lockVals(String f, Rx t) {
//     final l = lockInfo;
//     if (l == null) return null;
//     switch (f) {
//       case 'sph':
//         return _uniqS(l.bx.expand((b) => spanVals(b.s, b.ss ?? 0.25)));
//       case 'cyl':
//         final v = _uniqS(
//           l.bx.expand(
//             (b) => inSpan(t.sph, b.s, b.ss ?? 0.25) ? spanVals(b.c, b.cs ?? 0.25).where((c) => !b.cross || t.sph.abs() < c.abs() - eps) : const <double>[],
//           ),
//         );
//         return v.isNotEmpty ? v : const [0.0];
//       case 'axis':
//         if (t.cyl == 0) return null;
//         final a = {
//           for (final b in l.bx)
//             if (b.ax != null && b.ax != 0 && blockHas(b, t.sph, t.cyl)) b.ax!.toDouble(),
//         }.toList()
//           ..sort();
//         return a.isNotEmpty ? a : null;
//       case 'add':
//         if (l.p.ptype == LensType.sv) return null;
//         final hasLimits = l.bx.any((b) => b.addMin != null || b.addMax != null);
//         if (!hasLimits) return List.of(adds);
//         final out = _uniqS(l.bx.expand((b) => adds.where((a) => a >= (b.addMin ?? 1.0) - eps && a <= (b.addMax ?? 3.0) + eps)));
//         return out.isNotEmpty ? out : List.of(adds);
//     }
//     return null;
//   }

//   int? axisFixed(Rx t) {
//     final a = lockVals('axis', t);
//     return a != null && a.length == 1 ? a[0].round() : null;
//   }

//   static double nearestIn(double v, List<double> list) => list.reduce((b, x) => (x - v).abs() < (b - v).abs() ? x : b);

//   /// `fitLock()`: every input snaps into the lock.
//   void fitLock() {
//     if (lockInfo == null) return;
//     Rx fit(Rx t) {
//       for (final f in const ['sph', 'cyl', 'axis', 'add']) {
//         final v = lockVals(f, t);
//         if (v != null && v.isNotEmpty) t = t.withField(f, nearestIn(t.field(f), v));
//       }
//       return t;
//     }

//     rx = fit(rx);
//     if (rxL != null) rxL = fit(rxL!);
//     if (!rxCols.contains(field)) field = 'sph';
//   }

//   /// `fxMatch(m)`: the chosen lens's match for the dialled power; inside a locked range it is always that range.
//   Match? fxMatch(List<Match> m) {
//     if (only == null) return null;
//     final fx = product(only!);
//     final l = lockInfo;
//     if (l != null && l.li != null) {
//       final ok = logic.lineMatches(fx, l.li!, rx) && (rxL == null || logic.lineMatches(fx, l.li!, rxL!));
//       return ok ? Match(p: fx, li: l.li!, liL: l.li!, uR: rx, uL: rxL) : null;
//     }
//     return m.where((x) => x.p.id == fx.id).firstOrNull ?? (fx.ptype == lens ? logic.matchProduct(fx, rx, rxL) : null);
//   }

//   // ---------------- SPH / CYL switches (3 Nov) ----------------
//   /// Off = that power is 0 and its wheel is greyed out. CYL off also greys out AXIS. One of the two stays on.
//   bool fOff(String f) => f == 'axis' ? off['cyl']! : (off[f] ?? false);

//   void offFix() {
//     Rx fx(Rx t) => t.copyWith(sph: fOff('sph') ? 0 : t.sph, cyl: fOff('cyl') ? 0 : t.cyl);
//     rx = fx(rx);
//     if (rxL != null) rxL = fx(rxL!);
//   }

//   bool canTog(String f, List<String> cols) {
//     if (f != 'sph' && f != 'cyl') return false;
//     if (!cols.contains('sph') || !cols.contains('cyl')) return false;
//     if (fOff(f)) return true;
//     final lv = lockVals(f, padTarget);
//     return lv == null || (lv.length > 1 && lv.any((v) => v.abs() < 1e-6));
//   }

//   /// Sphere off and no cylinder set yet: the power is not complete.
//   bool get needCyl => fOff('sph') && [rx, if (rxL != null) rxL!].any((t) => t.cyl == 0);

//   void toggleField(String f) {
//     final other = f == 'sph' ? 'cyl' : 'sph';
//     if (!off[f]! && off[other]!) off[other] = false; // one of the two is always on
//     off[f] = !off[f]!;
//     if (off[f]! && field == f) field = f == 'sph' ? 'cyl' : 'sph';
//     offFix();
//     sound.toggle();
//     final msg = !off[f]!
//         ? '${f == 'sph' ? 'Sphere' : 'Cylinder'} on: set it on its wheel.'
//         : f == 'cyl'
//             ? 'Cylinder off${lens != LensType.sv ? ' (and axis)' : ''}: sphere only.'
//             : 'Sphere off: cylinder only.';
//     refresh();
//     toast(msg);
//   }

//   /// The power being set: the right eye, or the left when it is entered separately.
//   Rx get padTarget => (eye == 'L' && rxL != null) ? rxL! : rx;
//   set padTarget(Rx v) {
//     if (eye == 'L' && rxL != null) {
//       rxL = v;
//     } else {
//       rx = v;
//     }
//   }

//   String get eyeLab {
//     if (lens != LensType.prog) return 'BE · both eyes';
//     if (peye == 'R') return 'Right eye (OD)';
//     if (peye == 'L') return 'Left eye (OS)';
//     if (!rxMode) return 'BE';
//     return eye == 'L' && rxL != null ? 'Left eye (OS)' : 'Right eye (OD)';
//   }

//   ({List<Match> m, int nEx, int nNear, int nMto, String mode}) rxModeInfo(String lt) {
//     final m = logic.matchProducts(lt, rx, rxL);
//     final nEx = m.where((x) => !x.mto && !x.diff && logic.orderable(x)).length;
//     final nNear = m.where((x) => x.diff && logic.orderable(x)).length;
//     final nMto = m.where((x) => x.mto).length;
//     final nList = m.where((x) => !x.mto && !x.diff).length;
//     final mode = nEx > 0
//         ? 'ok'
//         : nNear > 0
//             ? 'near'
//             : nMto > 0
//                 ? 'mto'
//                 : nList > 0
//                     ? 'listed'
//                     : 'rx';
//     return (m: m, nEx: nEx, nNear: nNear, nMto: nMto, mode: mode);
//   }

//   ({List<Match> all, List<Match> list}) filtered() {
//     final m = logic.matchProducts(lens, rx, rxL);
//     final all = [for (var i = 0; i < m.length; i++) m[i].withIndex(i)];
//     matches = all;
//     var list = all;
//     if (only != null) list = list.where((x) => x.p.id == only).toList();
//     if (optIdx.isNotEmpty) list = list.where((x) => optIdx.contains(x.p.index)).toList();
//     if (optCoat.isNotEmpty) list = list.where((x) => optCoat.contains(coatKey(x.p))).toList();
//     return (all: all, list: list);
//   }

//   int? pairPrice(Product p, int li, [int? liL]) => logic.pairPrice(p, li, liL);

//   int? fromPrice(Product p) => logic.fromPrice(p);

//   String pwShort(Rx x, Rx asked, String lt) =>
//       fmt(x.sph) + (x.cyl != 0 ? ' / ${fmt(x.cyl)}' : '') + (lt != LensType.sv && x.add != asked.add ? ' · ADD ${fmt(x.add)}' : '');

//   String diffText(Match m, String lt) {
//     final l = rxL ?? rx;
//     if (m.uL == null) return 'supplied as ${pwShort(m.uR, rx, lt)}';
//     return 'supplied as ${[if (m.dR) 'R ${pwShort(m.uR, rx, lt)}', if (m.dL) 'L ${pwShort(m.uL!, l, lt)}'].join(' · ')}';
//   }

//   void _pushLine(Match m, double qR, double qL) {
//     cart.add(
//       logic.makeLine(m, qR, qL, asked: rx, askedL: rxL)
//         ..grp = via == 'bulk' ? 'bulk' : 'parcel'
//         ..free = via == 'free',
//     );
//   }

//   // ---------------- cart groups (5 Nov) ----------------

//   /// `cartGroups()`: the cart split into its two orders, with each line's index.
//   ({List<int> parcel, List<int> bulk}) get cartGroups {
//     final p = <int>[], b = <int>[];
//     for (var i = 0; i < cart.length; i++) {
//       (cart[i].group == 'bulk' ? b : p).add(i);
//     }
//     return (parcel: p, bulk: b);
//   }

//   /// The cart as the server has it (see `syncCartFromApi`). Unlike [refresh] it leaves the toast and the side
//   /// menu open, since it runs in the background.
//   void replaceCart(List<CartLine> lines) {
//     if (lines.length != cart.length || Iterable<int>.generate(lines.length).any((i) => !identical(lines[i], cart[i]))) cexp.clear();
//     cart
//       ..clear()
//       ..addAll(lines);
//     _cartChanged();
//   }

//   /// Takes these lines off the phone's cart, once the server has done so.
//   void dropCartLines(Set<CartLine> lines) {
//     cart.removeWhere(lines.contains);
//     cexp.clear();
//     _cartChanged();
//   }

//   void _cartChanged() {
//     if (screen == 'cart') cview = cartView;
//     if (cart.isEmpty) {
//       _nudgeT?.cancel();
//       nudge = false;
//     } else if (_nudgeT == null || !_nudgeT!.isActive) {
//       _armNudge();
//     }
//     notifyListeners();
//   }

//   static ({double n, double v}) groupTotals(Iterable<CartLine> l) {
//     var n = 0.0, v = 0.0;
//     for (final c in l) {
//       n += c.qty;
//       v += c.qty * c.price;
//     }
//     return (n: n, v: v);
//   }

//   /// `coGroup()`: the group being checked out.
//   String get checkoutGroup {
//     final g = cartGroups;
//     if (coGroup == 'parcel' && g.parcel.isNotEmpty) return 'parcel';
//     if (coGroup == 'bulk' && g.bulk.isNotEmpty) return 'bulk';
//     return g.parcel.isNotEmpty ? 'parcel' : 'bulk';
//   }

//   /// Order as: Parcel / Bulk on a free line.
//   void setLineGroup(int i, String g) {
//     if (i < 0 || i >= cart.length) return;
//     sound.toggle();
//     cart[i].grp = g;
//     refresh();
//     toast('Moved to the $g order');
//   }

//   /// The group of the cart's main Check out button: the shown group, the only group, or parcel first.
//   String get cartCheckoutDefault {
//     final g = cartGroups;
//     final v = cartView;
//     if (v != 'all') return v;
//     return g.parcel.isNotEmpty ? 'parcel' : 'bulk';
//   }

//   /// The cart view, back to 'all' when the chosen group is empty.
//   String get cartView {
//     final g = cartGroups;
//     if (cview == 'parcel' && g.parcel.isEmpty) return 'all';
//     if (cview == 'bulk' && g.bulk.isEmpty) return 'all';
//     return cview;
//   }

//   void setCview(String v) {
//     cview = v;
//     refresh();
//   }

//   void toggleCexp(int i) {
//     if (!cexp.remove(i)) cexp.add(i);
//     refresh();
//   }

//   void saveForLater(int i) {
//     if (i < 0 || i >= cart.length) return;
//     saved.insert(0, cart.removeAt(i));
//     refresh();
//     toast('Saved for later. It will not be ordered.');
//   }

//   void moveToCart(int i) {
//     if (i < 0 || i >= saved.length) return;
//     final c = saved.removeAt(i);
//     cart.add(c);
//     refresh();
//     toast('Moved back to the ${c.group == 'bulk' ? 'bulk' : 'parcel'} order');
//   }

//   void removeSaved(int i) {
//     if (i < 0 || i >= saved.length) return;
//     sound.remove();
//     saved.removeAt(i);
//     refresh();
//   }

//   // ---------------- actions (data-a) ----------------

//   void toLogin() {
//     loginOtpSent = false;
//     go('login');
//   }

//   void signIn() {
//     showLoader('Signing you in', null);
//     api.verifyOtp(loginMobile, loginCode).then((ok) {
//       hideLoader();
//       if (!ok) {
//         toast('That code did not match. Try again.');
//         return;
//       }
//       hist = [];
//       go('home', push: false);
//     });
//   }

//   void openCart() => go('cart');
//   void toSearch() {
//     q = '';
//     go('search');
//   }

//   void openBrand(String b, {BrandItem? info}) {
//     brand = b;
//     brandInfo = info;
//     btab = 'All';
//     go('brand');
//   }

//   void setBrandTab(String v) {
//     btab = v;
//     _render();
//   }

//   void openDrawer() {
//     drawerOpen = true;
//     notifyListeners();
//   }

//   void closeDrawer() {
//     drawerOpen = false;
//     notifyListeners();
//   }

//   /// A side-menu item.
//   void menuGo(String m) {
//     drawerOpen = false;
//     if (m == 'signout') {
//       signOut();
//       return;
//     }
//     hist = ['home'];
//     if (m == 'orders' || m == 'account') {
//       hist = [];
//       go(m, push: false);
//       return;
//     }
//     go(m, push: false);
//   }

//   void toParcel() {
//     resetOrder();
//     rxMode = false;
//     via = 'parcel';
//     go('lenstype');
//   }

//   void toStock() {
//     resetOrder();
//     rxMode = false;
//     via = 'bulk';
//     q = '';
//     stype = null;
//     go('stocktype');
//   }

//   void pickStockType(String v) {
//     stype = v;
//     q = '';
//     go('stockpick');
//   }

//   void switchStockType(String v) {
//     stype = v;
//     refresh();
//   }

//   void stockSearch() {
//     stype = null;
//     q = '';
//     go('stockpick');
//   }

//   void shopTab() {
//     hist = [];
//     go('shop', push: false);
//   }

//   void chooseLens(String v) {
//     lens = v;
//     rxL = null;
//     eye = 'R';
//     only = null;
//     peye = 'P';
//     aq = 1;
//     optIdx.clear();
//     optCoat.clear();
//     go('rx');
//   }

//   void segLens(String v) {
//     sound.toggle();
//     lens = v;
//     aq = 1;
//     if (v != LensType.prog) {
//       rxL = null;
//       eye = 'R';
//     }
//     optIdx.clear();
//     optCoat.clear();
//     _render();
//   }

//   void tapCell(String e, String f) {
//     sound.toggle();
//     if (e == 'L' && rxL == null) rxL = rx;
//     eye = e;
//     field = f;
//     refresh();
//   }

//   void leftSameAsRight() {
//     rxL = null;
//     eye = 'R';
//     _render();
//   }

//   /// "Left eye different ›" on the wheels.
//   void leftDifferent() {
//     rxL ??= rx;
//     eye = 'L';
//     field = 'sph';
//     refresh();
//   }

//   void switchEye(String e) => tapCell(e, field);

//   /// A scroll wheel settled on a value.
//   void setField(String f, double v) {
//     final t = padTarget;
//     if ((t.field(f) - v).abs() < 1e-6) return;
//     padTarget = t.withField(f, v);
//     refresh();
//   }

//   /// The Type sheet's Done.
//   void applyTyped(Map<String, double> values, Map<String, int> signs) {
//     var t = padTarget;
//     values.forEach((c, v0) {
//       var v = v0;
//       if (c == 'sph' || c == 'cyl') {
//         v = signs[c]! * v.abs();
//         pickSign = signs[c]!.toDouble();
//       }
//       t = switch (c) {
//         'axis' => t.copyWith(axis: nearestAx(v.round().clamp(1, 180), lens)),
//         'sph' => t.copyWith(sph: snapTo(v, 0.25, -20, 10)),
//         'cyl' => t.copyWith(cyl: snapTo(v, 0.25, -6, 6)),
//         _ => t.copyWith(add: snapTo(v.abs(), 0.25, 0.75, 4)),
//       };
//     });
//     padTarget = t;
//     fitLock();
//     qtyFocusReq++; // 5 Nov: after Done in the Type sheet the quantity box takes the focus
//     refresh();
//   }

//   /// Bumped when the quantity box on the power screen should take the keyboard focus.
//   int qtyFocusReq = 0;

//   /// Continue on the power screen: straight to the lenses for this power (from /customer/catalog).
//   void rxContinue() {
//     optIdx.clear();
//     optCoat.clear();
//     go('results');
//   }

//   void toggleIdx(String v) {
//     sound.toggle();
//     optIdx.contains(v) ? optIdx.remove(v) : optIdx.add(v);
//     refresh();
//   }

//   void toggleCoat(String v) {
//     sound.toggle();
//     optCoat.contains(v) ? optCoat.remove(v) : optCoat.add(v);
//     refresh();
//   }

//   void toResults() => showLoader('Finding lenses', 650, () => go('results'));

//   void toOptions() {
//     if (hist.isNotEmpty && hist.last == 'options') {
//       back();
//     } else {
//       go('options');
//     }
//   }

//   void clearFilters() {
//     optIdx.clear();
//     optCoat.clear();
//     only = null;
//     _render();
//   }

//   void openMatch(int mi) {
//     prod = ProdView(mi: mi, n: 1);
//     go('product');
//   }

//   void openProduct(int pid) {
//     prod = ProdView(pid: pid);
//     go('product');
//   }

//   void prodQty(int d) {
//     final m = matches[prod!.mi!];
//     prod!.n = qStepN(qKind(m.p.ptype, peye), prod!.n, d);
//     refresh();
//   }

//   /// A typed quantity (pairs, or lenses for one eye), rounded to what can be ordered.
//   double _roundQty(String k, double v) {
//     final st = k == 'H' ? 0.5 : 1.0;
//     return toFixedNum(math.max(qMin(k), jsRound(v / st) * st));
//   }

//   void setAq(double v) {
//     aq = _roundQty(qKind(lens, peye), v);
//     refresh();
//   }

//   void setProdN(double v) {
//     final m = prod?.mi != null ? matches[prod!.mi!] : null;
//     if (m == null) return;
//     prod!.n = _roundQty(qKind(m.p.ptype, peye), v);
//     refresh();
//   }

//   void aqStep(int d) {
//     aq = qStepN(qKind(lens, peye), aq, d);
//     refresh();
//   }

//   void setPeye(String v) {
//     peye = v;
//     if (v != 'P') {
//       rxL = null;
//       eye = 'R';
//     }
//     aq = 1;
//     refresh();
//   }

//   void quickAdd() {
//     final x = fxMatch(rxModeInfo(lens).m);
//     if (x == null || x.mto || needCyl) return;
//     final k = qKind(lens, peye);
//     final t = toLR(k, aq);
//     _pushLine(x, t.r, t.l);
//     sound.add();
//     final txt = x.uL != null ? 'R ${powerTxt(x.uR, lens)} · L ${powerTxt(x.uL!, lens)}' : powerTxt(x.uR, lens);
//     final word = qWord(k, aq, unit: unit);
//     aq = 1;
//     refresh();
//     toast('Added $txt · $word');
//   }

//   void otherLenses() {
//     only = null;
//     optIdx.clear();
//     optCoat.clear();
//     final m = rxModeInfo(lens).m;
//     if (m.isEmpty) {
//       go('results');
//       return;
//     }
//     go('options');
//   }

//   void toggleWish(int id) {
//     final on = !wish.contains(id);
//     sound.heart(on);
//     if (on) {
//       wish.add(id);
//     } else {
//       wish.remove(id);
//     }
//     refresh();
//     toast(on ? 'Saved to favorites' : 'Removed from favorites');
//   }

//   /// Hearts of API lenses tapped in this session, by API `_id`: true saved, false removed. They
//   /// win over what the server last said (the list's `is_wishlisted`, GET /customer/wishlist), so a
//   /// heart changes at once and stays right while those are fetched again.
//   final Map<String, bool> wishApi = {};

//   /// Sets the heart of the API lens [id] at the tap (with its sound), before the server answers;
//   /// [unsetWishApi] puts back what it was when the call fails.
//   void setWishApi(String id, bool on) {
//     sound.heart(on);
//     wishApi[id] = on;
//     refresh();
//   }

//   void unsetWishApi(String id, bool? before) {
//     if (before == null) {
//       wishApi.remove(id);
//     } else {
//       wishApi[id] = before;
//     }
//     refresh();
//   }

//   /// The heart beside a range.
//   void toggleWishRange(int pid, int li) {
//     final k = '$pid:$li', r = rg(product(pid).lines[li].range);
//     final on = !wishR.contains(k);
//     sound.heart(on);
//     if (on) {
//       wishR.add(k);
//     } else {
//       wishR.remove(k);
//     }
//     refresh();
//     toast(on ? 'Range $r saved to favorites' : 'Range $r removed from favorites');
//   }

//   /// The heart beside a power (when the side menu's button beside each power is Favorite).
//   void togglePowerFav(String code) {
//     final i = qrInfo(code);
//     if (i == null) return;
//     final on = !wishP.contains(code);
//     sound.heart(on);
//     if (on) {
//       wishP.insert(0, code);
//     } else {
//       wishP.remove(code);
//     }
//     store.setString('asl.wishp', jsonEncode(wishP));
//     refresh();
//     toast('${on ? 'Saved to' : 'Removed from'} favorites: ${i.pw.join(' · ')}');
//   }

//   /// Saved ranges that still point at a lens and range the app knows (catalog or API), as (pid, li).
//   /// Favorites lists these, and Home's heart counts them.
//   List<(int, int)> get favRanges {
//     final out = <(int, int)>[];
//     for (final k in wishR) {
//       final parts = k.split(':');
//       if (parts.length != 2) continue;
//       final pid = int.tryParse(parts[0]), li = int.tryParse(parts[1]);
//       if (pid == null || li == null) continue;
//       final known = logic.extraProducts.containsKey(pid) || (pid >= 1 && pid <= catalog.length);
//       if (known && li >= 0 && li < product(pid).lines.length) out.add((pid, li));
//     }
//     return out;
//   }

//   /// Saved powers whose codes still read. Favorites lists these, and Home's heart counts them.
//   List<QrInfo> get favPowers => [
//         for (final code in wishP)
//           if (qrInfo(code) != null) qrInfo(code)!,
//       ];

//   /// `favSub()`: what Favorites holds, for the account page and the side menu.
//   String get favSub => favSubFor(wish.length);

//   /// Dynamic Favorites summary using the live API lens count alongside saved ranges and powers,
//   /// matching Home's heart and the Favorites screen.
//   String favSubFor(int lenses) {
//     final r = favRanges.length, w = favPowers.length;
//     final t = [
//       if (lenses > 0) '$lenses lens${lenses == 1 ? '' : 'es'}',
//       if (r > 0) '$r range${r == 1 ? '' : 's'}',
//       if (w > 0) '$w power${w == 1 ? '' : 's'}',
//     ].join(' · ');
//     return t.isEmpty ? 'Nothing saved yet' : t;
//   }

//   void toggleBrandCard(int pid) {
//     bopen.contains(pid) ? bopen.remove(pid) : bopen.add(pid);
//     refresh();
//   }

//   void addToCart() {
//     final m = matches[prod!.mi!];
//     final k = qKind(m.p.ptype, peye);
//     final t = toLR(k, prod!.n);
//     _pushLine(m, t.r, t.l);
//     sound.add();
//     if (prod!.scan) {
//       final n = prod!.n;
//       hist = ['home'];
//       screen = 'scan';
//       _render();
//       toast('Added ${qWord(k, n, unit: unit)}. Scan the next envelope, or check out.');
//       return;
//     }
//     only = m.p.id;
//     // 3 Nov: the range stays chosen, so the next power can be set on the wheels or the power chart
//     final keepR = !m.mto && m.li == m.liL;
//     lockR = keepR ? (pid: m.p.id, li: m.li) : null;
//     pview = 'wheel';
//     aq = 1;
//     hist = ['shop', 'lenstype'];
//     screen = 'rx';
//     _render();
//     toast(keepR ? 'Added to cart. Next power in this range: wheels or the power chart.' : 'Added to cart. Dial the next power for this lens, or check out.');
//   }

//   /// A lens tapped in the parcel product list, once POST /customer/order/add-to-cart has taken it:
//   /// the power and quantity from the power screen go into the cart, and the power screen opens
//   /// again for the next power in this lens.
//   void addListMatch(Match m) {
//     final k = qKind(m.p.ptype, peye);
//     final t = toLR(k, aq);
//     _pushLine(m, t.r, t.l);
//     sound.add();
//     final word = qWord(k, aq, unit: unit);
//     only = m.p.id;
//     lockR = null;
//     pview = 'wheel';
//     aq = 1;
//     hist = ['shop', 'lenstype'];
//     screen = 'rx';
//     _render();
//     toast('Added $word to the cart. Dial the next power for this lens, or check out.');
//   }

//   /// Sold-out power on the product page: Pre-order.
//   void addPreFromProduct() {
//     final m = matches[prod!.mi!];
//     final k = qKind(m.p.ptype, peye);
//     final t = toLR(k, prod!.n);
//     _pushPre(m, t.r, t.l, k);
//     sound.add();
//     final n = prod!.n;
//     prod!.n = 1;
//     refresh();
//     toast('Pre-ordered ${qWord(k, n, unit: unit)}. See Pre-orders in the menu.');
//   }

//   /// Sold-out power on the power screen: Pre-order.
//   void preAdd() {
//     final x = fxMatch(rxModeInfo(lens).m);
//     if (x == null) return;
//     final k = qKind(lens, peye);
//     final t = toLR(k, aq);
//     _pushPre(x, t.r, t.l, k);
//     sound.add();
//     final txt = x.uL != null ? 'R ${powerTxt(x.uR, lens)} · L ${powerTxt(x.uL!, lens)}' : powerTxt(x.uR, lens);
//     final word = qWord(k, aq, unit: unit);
//     aq = 1;
//     refresh();
//     toast('Pre-ordered $txt · $word. See Pre-orders in the menu.');
//   }

//   void _pushPre(Match m, double qR, double qL, String eye) {
//     pre.add(PreOrder(pid: m.p.id, li: m.li, rx: m.uR, rxL: m.uL, qR: qR, qL: qL, qty: (qR + qL) / 2, eye: eye, eta: logic.powStock(m).eta ?? ''));
//   }

//   void removePre(int i) {
//     sound.remove();
//     pre.removeAt(i);
//     refresh();
//     toast('Pre-order cancelled');
//   }

//   /// `preTxt(x)`: a pre-order in words.
//   String preTxt(PreOrder x) {
//     final p = product(x.pid);
//     if (x.kind != 'power') return '${rg(p.lines[x.li].range)} · ${jsNum(x.qty)} pairs';
//     final pw = x.rxL != null ? 'R ${powerTxt(x.rx!, p.ptype)} · L ${powerTxt(x.rxL!, p.ptype)}' : powerTxt(x.rx!, p.ptype);
//     final q = x.qR != 0 && x.qL == 0
//         ? '${nfmt(x.qR)} right${x.qR == 1 ? '' : ' lenses'}'
//         : x.qR == 0 && x.qL != 0
//             ? '${nfmt(x.qL)} left${x.qL == 1 ? '' : ' lenses'}'
//             : qWord('P', x.qty);
//     return '$pw · ${rg(p.lines[x.li].range)} · $q';
//   }

//   /// N/A power: one step (0.25) on the sphere or the cylinder in the same range.
//   void naAlt(Rx alt, {required bool fromProduct}) {
//     if (fromProduct) {
//       final m = matches[prod!.mi!];
//       rx = m.uR.copyWith(sph: alt.sph, cyl: alt.cyl);
//       lens = m.p.ptype;
//       only = m.p.id;
//       go('rx');
//       return;
//     }
//     rx = rx.copyWith(sph: alt.sph, cyl: alt.cyl);
//     refresh();
//   }

//   /// N/A power: the same power in other brands.
//   void naOther() {
//     if (prod != null && prod!.mi != null && screen == 'product') {
//       final m = matches[prod!.mi!];
//       rx = m.uR;
//       lens = m.p.ptype;
//     }
//     otherLenses();
//   }

//   /// A range of a lens: Parcel order inside it (wheels or the power chart).
//   /// 6 Nov: no Parcel / Bulk question; the line gets Order as: Parcel / Bulk in the cart.
//   void parcelInRange(int pid, int li) {
//     final p = product(pid);
//     resetOrder();
//     via = 'free';
//     lens = p.ptype;
//     only = p.id;
//     lockR = (pid: p.id, li: li);
//     field = 'sph';
//     pview = 'wheel';
//     go('rx');
//   }

//   /// A range of a lens: Bulk order on its power grid.
//   void bulkInRange(int pid, int li) {
//     resetOrder();
//     bulk = BulkState(pid: pid, li: li);
//     go('grid');
//   }

//   void unlockRange() {
//     lockR = null;
//     byPow = true;
//     pcLi = null;
//     refresh();
//     toast('Scroll any range of this lens.');
//   }

//   void clearLens() {
//     only = null;
//     lockR = null;
//     refresh();
//     toast('Lens removed. Set the power and tap Continue to see every lens.');
//   }

//   /// Order by power (5 Nov): the wheels for this lens across all its ranges; the app finds the range.
//   void productParcel(int pid) {
//     final p = product(pid);
//     resetOrder();
//     via = 'free';
//     byPow = true;
//     lens = p.ptype;
//     only = p.id;
//     lockR = null;
//     pview = 'wheel';
//     go('rx');
//   }

//   /// `rjump`: a range in the range strip was tapped: the wheels move to the nearest power inside it.
//   void rangeJump(int li) {
//     final p = product(only!);
//     final l = lockInfo;
//     if (l != null && l.li != null) {
//       lockR = (pid: p.id, li: li);
//       fitLock();
//     } else {
//       final keep = lockR;
//       lockR = (pid: p.id, li: li);
//       fitLock();
//       lockR = keep;
//     }
//     refresh();
//     toast('Range ${rg(p.lines[li].range)}');
//   }

//   /// `stripOn(p)`: the range of the range strip that is highlighted.
//   int stripOn(Product p, [Rx? t]) {
//     final l = lockInfo;
//     if (l != null && l.li != null) return l.li!;
//     return logic.exactLine(p, t ?? padTarget);
//   }

//   void productStock(int pid) {
//     resetOrder();
//     bulk = BulkState(pid: pid);
//     go('stockrange');
//   }

//   void addRxRequest() {
//     cart.add(CartLine(kind: 'rxreq', lt: lens, qR: 1, qL: 1, qty: 1, price: 0, rx: rx, rxL: rxL, stock: 'rx'));
//     sound.add();
//     go('cart');
//   }

//   void removeLine(int i) {
//     sound.remove();
//     cart.removeAt(i);
//     refresh();
//   }

//   void clearCart() {
//     sound.remove();
//     cart.clear();
//     _render();
//   }

//   void takeAvailable(int i) {
//     sound.tick('major');
//     if (!logic.capLine(cart[i])) cart.removeAt(i);
//     _render();
//     toast('Set to what is available');
//   }

//   /// Pencil on a bulk line: reopen its grid (the line goes back into the same order).
//   void editGridLine(int i) {
//     final c = cart.removeAt(i);
//     via = c.free ? 'free' : 'bulk';
//     bulk = BulkState(pid: c.pid, li: c.li, grid: Map.of(c.grid), eye: c.eye, grp: c.grp);
//     go('grid');
//   }

//   /// Save from the Change quantity sheet.
//   void setLineQty(int i, String k, double n) {
//     applyLineQty(cart[i], k, n);
//     _render();
//   }

//   static void applyLineQty(CartLine c, String k, double n) {
//     final per = c.price * c.qty / ((c.qR + c.qL) == 0 ? 1 : (c.qR + c.qL));
//     final t = toLR(k, n);
//     c.qR = t.r;
//     c.qL = t.l;
//     c.qty = (t.r + t.l) / 2;
//     c.price = per * 2;
//   }

//   /// 3 Nov: Add more goes to Shop (Shop by brand, parcel, bulk, RX, Shop by range).
//   void addMore() {
//     resetOrder();
//     hist = [];
//     go('shop', push: false);
//   }

//   void toCheckout([String? g]) {
//     coGroup = g;
//     go('checkout');
//   }

//   void place() {
//     final as = persona;
//     final label = as == 'owner'
//         ? 'Placing your order'
//         : as == 'staff'
//             ? 'Saving to the shop cart'
//             : 'Sending to your distributor';
//     showLoader(label, null);
//     final g = checkoutGroup;
//     final lines = cart.where((c) => c.group == g).toList();
//     api.placeOrder(OrderDraft(lines: lines, remark: remark, persona: as, group: g)).then((placed) {
//       hideLoader();
//       _finish(as, number: placed.number, until: placed.changeableUntil);
//     });
//   }

//   /// The owner's order, once POST /customer/order/checkout has placed it: the checked-out group
//   /// leaves the cart and Order placed opens. [number] is the server's order number ('—' when none came).
//   void finishPlaced({String? number, String? id}) {
//     _finish('owner', number: number ?? '—');
//     lastOrder?.id = id;
//     remark = ''; // the note was for this order only
//   }

//   /// When POST /customer/order/checkout places no order and moves group [g] to `saved_for_later`:
//   /// mirror that move in the local cart and return to the Cart screen.
//   void moveGroupToSaved(String g) {
//     final mine = cart.where((c) => c.group == g).toList();
//     if (mine.isNotEmpty) {
//       cart.removeWhere((c) => c.group == g);
//       saved.insertAll(0, mine);
//     }
//     coGroup = null;
//     cexp.clear();
//     hist = ['home'];
//     go('cart', push: false);
//   }

//   /// `finish()`: only the group being checked out is placed; the other group stays in the cart.
//   void _finish(String sentAs, {String? number, DateTime? until}) {
//     final g = checkoutGroup;
//     final rest = cart.where((c) => c.group != g).toList();
//     final mine = cart.where((c) => c.group == g).toList();
//     dropped = sentAs == 'owner' ? logic.capCart(mine) : 0;
//     final t = groupTotals(mine);
//     lastOrder = LastOrder(
//       n: t.n,
//       v: t.v,
//       cart: mine.map((c) => c.copy()).toList(),
//       until: until ?? DateTime.now().add(const Duration(hours: 1)),
//       as: sentAs,
//       number: number ?? content.nextOrderNumber,
//       group: g,
//     );
//     cart
//       ..clear()
//       ..addAll(sentAs == 'owner' ? rest : [...mine, ...rest]);
//     coGroup = null;
//     cexp.clear();
//     hist = [];
//     go('placed', push: false);
//   }

//   void goHome() {
//     hist = [];
//     go('home', push: false);
//   }

//   void goOrders() {
//     hist = [];
//     go('orders', push: false);
//   }

//   void changeOrder() {
//     final lo = lastOrder;
//     if (lo == null || DateTime.now().isAfter(lo.until)) return;
//     final others = List.of(cart);
//     cart
//       ..clear()
//       ..addAll(lo.cart.map((c) => c.copy()))
//       ..addAll(others);
//     lo.cancelled = true;
//     hist = [];
//     go('cart', push: false);
//     toast('Order reopened: change it and place it again');
//   }

//   void cancelOrder() {
//     final lo = lastOrder;
//     if (lo == null) return;
//     sound.cancel();
//     lo.cancelled = true;
//     unawaited(api.cancelOrder(lo.number));
//     hist = [];
//     go('orders', push: false);
//     toast('Order ${lo.number} cancelled');
//   }

//   void reorder(int i) {
//     final o = data.pastOrders[i];
//     resetOrder();
//     cart.clear();
//     sound.add();
//     if (o.kind == 'grid') {
//       bulk = BulkState(pid: o.pid, li: o.li ?? 0, grid: logic.fillPast(o.seed!, o.pid!, o.li ?? 0));
//       _pushGrid();
//     } else {
//       lens = product(o.lines[0].$1).ptype;
//       for (final ln in o.lines) {
//         final p = product(ln.$1);
//         rx = ln.$2;
//         rxL = null;
//         final m = logic.matchProducts(p.ptype, rx, null).where((x) => x.p.id == p.id).firstOrNull;
//         if (m != null) _pushLine(m, 1, 1);
//       }
//     }
//     hist = ['orders'];
//     go('cart', push: false);
//     toast('Copied ${o.id} into the cart');
//   }

//   void signOut() {
//     try {
//       if (Hive.isBoxOpen('userdata')) {
//         Hive.box('userdata').delete('token');
//       }
//     } catch (_) {}
//     store.setString('asl.token', '');
//     // nothing of this customer stays for the next one who signs in on this phone
//     try {
//       if (Hive.isBoxOpen('userdata')) Hive.box('userdata').delete('isSubCustomer');
//     } catch (_) {}
//     cart.clear();
//     saved.clear();
//     pre.clear();
//     cexp.clear();
//     _busy.clear();
//     adding = false;
//     coGroup = null;
//     cview = 'all';
//     remark = '';
//     lastOrder = null;
//     wishApi.clear();
//     resetOrder();
//     bulk = BulkState();
//     prod = null;
//     matches = [];
//     logic.extraProducts.clear(); // their prices are this customer's
//     _apiPidByKey.clear();
//     apiCustomer = null;
//     apiAllowOrder = null;
//     apiAllowCart = null;
//     apiShowQuantity = null;
//     apiHidePrice = null;
//     apiCheckoutAs = null;
//     persona = 'owner';
//     loginMobile = '';
//     loginCode = '';
//     loginOtpSent = false;
//     welcomeI = (welcomeI + 1) % data.welcome.length;
//     hist = [];
//     go('welcome', push: false);
//   }

//   void pickProduct(int pid) {
//     bulk = BulkState(pid: pid);
//     go('stockrange');
//   }

//   void pickRange(int li) {
//     bulkTo(li);
//     go('grid');
//   }

//   void rangeTab(int li) {
//     bulkTo(li);
//     refresh();
//   }

//   /// `bulkTo(li)`: open another range of the product, keeping what was typed in each range.
//   void bulkTo(int li) {
//     bulk.grids[bulk.li] = bulk.grid;
//     bulk.li = li;
//     bulk.grid = bulk.grids[li] ?? {};
//     bulk.grids[li] = bulk.grid;
//     bulk.sel = null;
//   }

//   /// `bulkAll()`: every range with quantities, in range order.
//   List<(int, Map<String, double>)> get bulkAll {
//     final g = Map.of(bulk.grids)..[bulk.li] = bulk.grid;
//     final keys = g.keys.toList()..sort();
//     return [
//       for (final li in keys)
//         if (g[li]!.values.any((q) => q > 0)) (li, g[li]!),
//     ];
//   }

//   static double bulkTot(Map<String, double>? g) => (g ?? const {}).values.fold<double>(0, (a, b) => a + b);

//   // grid typing: the keyboard stays open, so only the footer and the cell change
//   void gridSelect(String k) {
//     bulk.sel = k;
//     notifyListeners();
//   }

//   /// `gEye()`: 'H' (single vision / KT, pairs or pieces), or 'P' / 'R' / 'L' for a progressive grid.
//   String get gEye {
//     final p = bulk.pid != null ? product(bulk.pid!) : null;
//     return p != null && p.ptype == LensType.prog ? bulk.eye : 'H';
//   }

//   /// Typed number in a grid box (pieces in pieces mode), stored as pairs (lenses for one eye).
//   void gridType(String k, double typed) {
//     final n = typed / (gEye == 'H' ? uMul('H', unit) : 1);
//     if (n > 0) {
//       bulk.grid[k] = n;
//     } else {
//       bulk.grid.remove(k);
//     }
//     notifyListeners();
//   }

//   void gridRemove(String k) {
//     sound.remove();
//     bulk.grid.remove(k);
//     refresh();
//   }

//   void gridClear() {
//     sound.remove();
//     bulk.grid = {};
//     refresh();
//   }

//   /// Progressive grid: Pair / Right eye only / Left eye only. Changing it clears the grid.
//   void setBulkEye(String v) {
//     if (bulk.eye == v) return;
//     sound.toggle();
//     final had = bulkAll.isNotEmpty;
//     bulk.eye = v;
//     bulk.grid = {};
//     bulk.grids = {};
//     bulk.sel = null;
//     refresh();
//     if (had) toast('Grid cleared: quantities now count ${v == 'P' ? 'pairs' : 'pieces for the ${v == 'R' ? 'right' : 'left'} eye'}');
//   }

//   void setUnit(String v) {
//     if (unit == v) return;
//     sound.toggle();
//     unit = v;
//     store.setString('asl.unit', v);
//     refresh();
//   }

//   /// `pushGrid()` (5 Nov): every range with quantities becomes its own cart line.
//   void _pushGrid() {
//     final cur = bulk.li;
//     final all = bulkAll;
//     var pre = 0;
//     if (all.isEmpty) {
//       bulk.grid = {};
//       bulk.grids = {};
//       bulk.sel = null;
//       return;
//     }
//     for (final (li, g) in all) {
//       bulk.li = li;
//       bulk.grid = g;
//       _pushGridOne();
//       pre += bulkPre;
//     }
//     bulkPre = pre;
//     bulk.li = cur;
//     bulk.grid = {};
//     bulk.grids = {};
//     bulk.sel = null;
//   }

//   /// `pushGridOne()`: sold-out boxes become pre-orders, the rest one cart line.
//   void _pushGridOne() {
//     final p = product(bulk.pid!);
//     final eye0 = p.ptype == LensType.prog ? bulk.eye : 'P';
//     final g = <String, double>{};
//     var np = 0;
//     bulk.grid.forEach((k, q) {
//       if (stock.cellStock(p, bulk.li, k).state == 'zero') {
//         final lr = eye0 == 'R'
//             ? (r: q, l: 0.0)
//             : eye0 == 'L'
//                 ? (r: 0.0, l: q)
//                 : (r: q, l: q);
//         _pushPre(Match(p: p, li: bulk.li, liL: bulk.li, uR: logic.cellPower(p, k)), lr.r, lr.l, eye0);
//         np++;
//       } else {
//         g[k] = q;
//       }
//     });
//     bulkPre = np;
//     final line = g.isEmpty ? null : logic.makeGridLine(bulk.pid!, bulk.li, g, eye: eye0);
//     if (line != null) {
//       cart.add(
//         line
//           ..grp = bulk.grp ?? (via == 'parcel' ? 'parcel' : 'bulk')
//           ..free = via == 'free',
//       );
//     }
//     bulk.grid = {};
//     bulk.sel = null;
//   }

//   void addGrid() {
//     if (bulkAll.isEmpty) return;
//     sound.add();
//     _pushGrid();
//     final np = bulkPre;
//     go('cart');
//     if (np > 0) toast('$np sold-out power${np == 1 ? ' was' : 's were'} pre-ordered. See Pre-orders in the menu.');
//   }

//   void setQuery(String v) {
//     q = v;
//     refresh();
//   }

//   void trySearch(String v) {
//     q = v;
//     _render();
//   }

//   void orderPower(double sph, double cyl) {
//     resetOrder();
//     lens = LensType.sv;
//     rx = Rx(sph: sph, cyl: cyl, axis: 90, add: 2);
//     go('rx');
//   }

//   void setRemark(String v) => remark = v;

//   // ---------------- actions (data-x) ----------------

//   void setPriceListBrand(String b) {
//     plBrand = b;
//     refresh();
//   }

//   void setLang(String v) {
//     sound.toggle();
//     lang = v;
//     _render();
//   }

//   void toggleStaffSwitch(int i, int j) {
//     sound.toggle();
//     staffLogins[i].switches[j] = !staffLogins[i].switches[j];
//     refresh();
//   }

//   void placePreOrder(int pid, int li, int qty) {
//     sound.add();
//     pre.add(PreOrder(kind: 'range', pid: pid, li: li, qty: qty.toDouble()));
//     refresh();
//     toast('Pre-order placed');
//   }

//   void toggleSound() {
//     sound.enabled = !sound.enabled;
//     store.setString('vo_fb', sound.enabled ? '1' : '0');
//     if (sound.enabled) sound.tick('major');
//     refresh();
//   }

//   // RX orders
//   void toRx() {
//     rxL = null;
//     eye = 'R';
//     only = null;
//     rxMode = true;
//     rxd = RxDetails();
//     go('rxhome');
//   }

//   void rxType(String v) {
//     rxMode = true;
//     lens = v;
//     rxL = null;
//     eye = 'R';
//     only = null;
//     field = 'sph';
//     rxd.pick = null;
//     go('rx');
//   }

//   void rxDetailsGo() {
//     rxd.pick = null;
//     go('rxdetails');
//   }

//   void rxPick(int v) {
//     rxd.pick = v;
//     refresh();
//   }

//   void rxAdd() {
//     final d = rxd, m = matches;
//     if (d.pick != null && d.pick! >= 0 && d.pick! < m.length) {
//       _pushLine(m[d.pick!], 1, 1);
//       final c = cart.last;
//       c.ref = d.ref;
//       c.note = d.note;
//     } else {
//       cart.add(
//         CartLine(
//           kind: 'rxreq',
//           lt: lens,
//           qR: 1,
//           qL: 1,
//           qty: 1,
//           price: 0,
//           rx: rx,
//           rxL: rxL,
//           stock: 'rx',
//           ref: d.ref,
//           note: d.note,
//           pref: [d.idx, d.coat].where((s) => s.isNotEmpty).join(' · '),
//         ),
//       );
//     }
//     sound.add();
//     rxd = RxDetails();
//     go('cart');
//   }

//   // ---------------- power chart inside a range (29 Oct) ----------------

//   void setPview(String v) {
//     sound.toggle();
//     final was = pview;
//     pview = v;
//     if (v == 'chart' && was != 'chart') {
//       pcLi = null;
//       chartLK;
//     }
//     if (v == 'wheel' && was == 'chart' && lockR != null && pcLi != null && !byPow) {
//       lockR = (pid: lockR!.pid, li: pcLi!);
//       fitLock();
//     }
//     refresh();
//   }

//   /// `chartLK()`: the lens and range the power chart shows. Order by power: any range (tabs); a range chosen on the
//   /// product page: that range only.
//   ({Product p, int li})? get chartLK {
//     final l = lockInfo;
//     if (l == null) return null;
//     if (!byPow && l.li != null) {
//       pcLi = l.li;
//       return (p: l.p, li: l.li!);
//     }
//     pcLi ??= l.li ?? math.max(0, logic.exactLine(l.p, padTarget));
//     return (p: l.p, li: pcLi!);
//   }

//   /// `pctab`: another range tab of the power chart (each range keeps its own quantities).
//   void chartTab(int li) {
//     if (pcLi != null) pqs[pcLi!] = pq;
//     pcLi = li;
//     pq = pqs[li] ?? {};
//     pcSel = null;
//     refresh();
//   }

//   /// `pqAll()`: every range of the chart with quantities.
//   List<(int, Map<String, double>)> get pqAll {
//     final lk = chartLK;
//     final g = Map.of(pqs);
//     if (lk != null) g[lk.li] = pq;
//     final keys = g.keys.toList()..sort();
//     return [
//       for (final li in keys)
//         if (g[li]!.values.any((v) => v > 0)) (li, g[li]!),
//     ];
//   }

//   /// The quantity kind on the power screen: 'H' single vision / KT, 'P' / 'R' / 'L' progressive.
//   String get pe => lens == LensType.prog ? peye : 'H';

//   /// A box of the power chart was focused.
//   void chartSelect(String k) {
//     pcSel = k;
//     notifyListeners();
//   }

//   /// Typed number in a power chart box (pieces in pieces mode); stored in pairs (lenses for one eye).
//   void chartType(String k, double typed, {bool round = false}) {
//     final st = pe == 'H' ? 0.5 : 1.0;
//     var n = typed / uMul(pe, unit);
//     if (round && n > 0) n = toFixedNum(math.max(qMin(pe), jsRound(n / st) * st));
//     if (n > 0) {
//       pq[k] = n;
//     } else {
//       pq.remove(k);
//     }
//     notifyListeners();
//   }

//   /// Rounds every box of the power chart to what can be ordered (halves, or whole lenses for one eye).
//   void roundChart() {
//     final st = pe == 'H' ? 0.5 : 1.0;
//     for (final (_, q) in pqAll) {
//       q.updateAll((_, n) => n > 0 ? toFixedNum(math.max(qMin(pe), jsRound(n / st) * st)) : n);
//     }
//   }

//   ({List<String> ks, double pairs, double value, String pe, int nr}) get pqTotals {
//     final lk = chartLK;
//     final all = pqAll;
//     final ks = <String>[];
//     var pairs = 0.0, value = 0.0;
//     for (final (li, q) in all) {
//       final unitPrice = lk != null ? (logic.pairPrice(lk.p, li, li) ?? 0) : 0;
//       q.forEach((k, v) {
//         if (!(v > 0)) return;
//         ks.add('$li:$k');
//         final pr = pairsOf(pe, v);
//         pairs += pr;
//         value += pr * unitPrice;
//       });
//     }
//     return (ks: ks, pairs: pairs, value: value, pe: pe, nr: all.length);
//   }

//   /// Add every typed power of the chart: sold-out boxes become pre-orders, the rest cart lines.
//   void chartAdd() {
//     final lk = chartLK;
//     if (lk == null) return;
//     final t = pqTotals;
//     if (t.ks.isEmpty) return;
//     var np = 0;
//     for (final (li, q0) in pqAll) {
//       q0.forEach((k, q) {
//         if (!(q > 0)) return;
//         final lr = toLR(t.pe, q);
//         final mm = Match(p: lk.p, li: li, liL: li, uR: logic.cellPower(lk.p, k));
//         if (stock.cellStock(lk.p, li, k).state == 'zero') {
//           _pushPre(mm, lr.r, lr.l, t.pe);
//           np++;
//         } else {
//           _pushLine(mm, lr.r, lr.l);
//         }
//       });
//     }
//     sound.add();
//     final n = t.ks.length - np;
//     pq = {};
//     pqs = {};
//     pcSel = null;
//     refresh();
//     toast('Added $n power${n == 1 ? '' : 's'} · ${t.pe == 'R' || t.pe == 'L' ? qWord(t.pe, t.pairs * 2) : qWord('P', t.pairs)}');
//     if (np > 0) {
//       Timer(const Duration(milliseconds: 1600), () => toast('$np sold-out power${np == 1 ? ' was' : 's were'} pre-ordered; the rest went to the cart.'));
//     }
//   }

//   // ---------------- QR codes (29 Oct) ----------------

//   /// `qrInfo(code)`: what a VOC1 code holds, in words, or null when it cannot be read.
//   QrInfo? qrInfo(String code) {
//     final r = logic.parseScan(code);
//     if (!r.ok) return null;
//     final p = r.p!;
//     final eyeTxt = p.ptype != LensType.prog
//         ? 'BE · both eyes (same lens for either eye)'
//         : r.eye == 'R'
//             ? 'Right eye only'
//             : r.eye == 'L'
//                 ? 'Left eye only'
//                 : 'BE · both eyes';
//     final pw = r.rxL != null ? ['R ${powerTxt(r.rx!, p.ptype)}', 'L ${powerTxt(r.rxL!, p.ptype)}'] : [powerTxt(r.rx!, p.ptype)];
//     final range = r.liL != r.li ? 'R ${rg(p.lines[r.li].range)} · L ${rg(p.lines[r.liL].range)}' : rg(p.lines[r.li].range);
//     return QrInfo(
//       code: code,
//       p: p,
//       eye: r.eye,
//       li: r.li,
//       eyeTxt: eyeTxt,
//       pw: pw,
//       range: range,
//       name: '${bname(p.brand)} ${coatShort(p)} ${p.index}${p.variant.isNotEmpty ? ' · ${p.variant}' : ''}',
//     );
//   }

//   /// The code of a cart line's power (`cartCode`).
//   String cartCode(CartLine c) {
//     final p = product(c.pid!);
//     final eye = p.ptype == LensType.prog
//         ? (c.qR != 0 && c.qL == 0
//             ? 'R'
//             : c.qR == 0 && c.qL != 0
//                 ? 'L'
//                 : 'P')
//         : 'P';
//     return logic.qrCodeFor(p, c.li, c.rx, eye, liL: c.liL ?? c.li, uL: c.rxL);
//   }

//   /// The code of a box of the bulk grid (`cellCode`).
//   String cellCode(String k) {
//     final p = product(bulk.pid!);
//     return logic.qrCodeFor(p, bulk.li, logic.cellPower(p, k), gEye == 'H' ? 'P' : gEye);
//   }

//   /// The code of the power on the product page or the power screen, or null.
//   String? productCode() {
//     final m = prod?.mi != null && prod!.mi! < matches.length ? matches[prod!.mi!] : null;
//     if (m == null || m.mto) return null;
//     return logic.qrCodeFor(m.p, m.li, m.uR, m.p.ptype == LensType.prog ? peye : 'P', liL: m.liL, uL: m.uL);
//   }

//   String? powerScreenCode() {
//     final x = fxMatch(rxModeInfo(lens).m);
//     if (x == null || x.mto) return null;
//     return logic.qrCodeFor(x.p, x.li, x.uR, lens == LensType.prog ? peye : 'P', liL: x.liL, uL: x.uL);
//   }

//   /// A QR label was shown: keep it in "QR codes you made".
//   void rememberQR(String code) {
//     if (!myQR.contains(code)) myQR.insert(0, code);
//   }

//   /// `openScan(code)`: a scanned (or typed) code opens the product page with lens, range and power filled in.
//   bool openScan(String code) {
//     final r = logic.parseScan(code);
//     if (!r.ok) {
//       sound.warn();
//       toast(r.err!);
//       return false;
//     }
//     final p = r.p!;
//     resetOrder();
//     lens = p.ptype;
//     peye = r.eye;
//     rx = r.rx!;
//     rxL = r.rxL;
//     matches = [Match(p: p, li: r.li, liL: r.liL, uR: r.rx!, uL: r.rxL)];
//     prod = ProdView(mi: 0, n: 1, scan: true);
//     showLoader('Reading the code', 550, () => go('product'));
//     return true;
//   }

//   /// Adds a scanned API QR [Match] directly to the local cart (after `POST /customer/order/add-to-cart`
//   /// succeeds) and navigates straight to the Cart screen so the user can place the order.
//   void addScannedMatchToCart(Match m, {required String eye, double qty = 1, String? label}) {
//     resetOrder();
//     via = 'free';
//     lens = m.p.ptype;
//     peye = m.p.ptype == LensType.prog ? eye : 'P';
//     rx = m.uR;
//     rxL = m.uL;
//     final k = qKind(m.p.ptype, peye);
//     final t = toLR(k, qty);
//     final line = logic.makeLine(m, t.r, t.l, asked: m.uR, askedL: m.uL)
//       ..grp = 'parcel'
//       ..free = true;
//     if (label != null && label.trim().isNotEmpty) {
//       line.ref = label.trim();
//     }
//     cart.add(line);
//     sound.add();
//     hist = ['home'];
//     go('cart', push: false);
//     toast('Added to cart from QR. Place your order.');
//   }

//   void openScanScreen() => go('scan');

//   // ---------------- side menu › Display (29 Oct) ----------------

//   void setDark(bool v) {
//     sound.toggle();
//     darkN.value = v;
//     store.setString('asl.theme', v ? 'dark' : 'light');
//     notifyListeners();
//   }

//   void setQrMake(bool v) {
//     if (qrMake == v) return;
//     qrMake = v;
//     store.setString('asl.qrmake', v ? '1' : '0');
//     sound.toggle();
//     refresh();
//     drawerOpen = true;
//     toast(v ? 'Each power you add now has a QR code button' : 'Each power you add now has a heart to save it. Scan QR still works.');
//   }

//   // ---------------- Shop by range (3 Nov) ----------------

//   void toRange() => go('rangetype');

//   void pickRangeType(String t, {bool stay = false}) {
//     rgType = t;
//     if (stay) {
//       _render();
//     } else {
//       go('rangelist');
//     }
//   }

//   void pickRangeCode(int i, {String? code, String? read, String? group}) {
//     rgI = i;
//     if (code != null) rgCode = code;
//     if (read != null) rgRead = read;
//     if (group != null) rgGroup = group;
//     go('rangeprods');
//   }

//   // ---------------- cart reminders (3 Nov) ----------------
//   // The cart icon shakes gently when there is something in the cart and nothing has been touched for 5 minutes;
//   // any touch stops it. When the app goes to the background with a cart, a local notification is scheduled for
//   // 10 minutes later and cancelled if the app comes back first (see ReminderService).

//   /// Debug menu › Reminders: short times to try the shake (10 s) and the notification (30 s).
//   bool fastReminders = false;
//   Duration get nudgeAfter => fastReminders ? const Duration(seconds: 10) : const Duration(minutes: 5);
//   Duration get remindAfter => fastReminders ? const Duration(seconds: 30) : const Duration(minutes: 10);

//   void setFastReminders(bool v) {
//     fastReminders = v;
//     activity();
//     notifyListeners();
//   }

//   DateTime lastActivity = DateTime.now();
//   bool nudge = false;
//   Timer? _nudgeT;

//   bool get cartWaiting => cart.isNotEmpty && !const ['checkout', 'placed', 'welcome', 'login'].contains(screen);

//   /// Any touch, scroll or key in the app.
//   void activity() {
//     lastActivity = DateTime.now();
//     if (nudge) {
//       nudge = false;
//       notifyListeners();
//     }
//     _nudgeT?.cancel();
//     if (cart.isNotEmpty) _armNudge();
//   }

//   void _armNudge() {
//     _nudgeT?.cancel();
//     _nudgeT = Timer(nudgeAfter, () {
//       if (cartWaiting) {
//         nudge = true;
//         notifyListeners();
//       }
//     });
//   }

//   /// The text of the cart reminder notification.
//   ({String title, String body})? get cartReminder {
//     if (cart.isEmpty) return null;
//     final n = cart.length, q = cart.fold<double>(0, (a, c) => a + c.qty);
//     return (
//       title: 'Your cart is waiting',
//       body: '$n line${n == 1 ? '' : 's'}${q > 0 ? ' · ${nfmt(q)} pair${q == 1 ? '' : 's'}' : ''} in your cart. Check out when you are ready.',
//     );
//   }

//   /// Opened from the reminder notification.
//   void openCartFromReminder() {
//     hist = ['home'];
//     go('cart', push: false);
//   }

//   /// A plain message for things the prototype only describes (downloads, sharing, calls).
//   void info(String msg) => toast(msg);

//   // ---------------- prototype tools (debug menu) ----------------

//   void setPersona(String p) {
//     persona = p;
//     refresh();
//   }

//   void setStockMode(StockMode m) {
//     stock.mode = m;
//     refresh();
//   }

//   /// "Jump to a screen", with the same set-up the prototype did.
//   void jump(String sc) {
//     if (sc == 'placed') {
//       // fbInit only
//     }
//     if (sc == 'rx') rxMode = false;
//     if (sc == 'rxhome' || sc == 'rxdetails') {
//       rxMode = true;
//       lens = LensType.prog;
//     }
//     if (sc == 'loading') {
//       showLoader('Finding lenses', 3600);
//       return;
//     }
//     if (const ['options', 'results', 'product'].contains(sc) && matches.isEmpty) filtered();
//     if (sc == 'product') {
//       final i = matches.indexWhere((x) => !x.diff && !x.mto && logic.orderable(x));
//       prod = ProdView(mi: i < 0 ? 0 : i, n: 1);
//     }
//     if ((sc == 'grid' || sc == 'stockrange') && bulk.pid == null) bulk = BulkState(pid: data.meta.repeat);
//     if (sc == 'welcome') welcomeI = (welcomeI + 1) % data.welcome.length;
//     if ((sc == 'cart' || sc == 'checkout') && cart.isEmpty) {
//       final m = logic.matchProducts(LensType.sv, rx, null).where((x) => !x.diff && !x.mto && logic.orderable(x)).firstOrNull;
//       if (m != null) _pushLine(m, 2, 2);
//     }
//     if (sc == 'placed' && lastOrder == null) {
//       final m = logic.matchProducts(LensType.sv, rx, null).where((x) => !x.diff && !x.mto && logic.orderable(x)).firstOrNull;
//       if (m != null && cart.isEmpty) _pushLine(m, 1, 1);
//       _finish('owner');
//       return;
//     }
//     hist = sc == 'welcome' || tabFor(sc) != null ? [] : ['home'];
//     go(sc, push: false);
//   }

//   /// Which tab is lit for a screen (`TABFOR`). Null hides the tab bar.
//   /// 'brand' (the brand detail page) is deliberately not listed: it opens as its own page, under no tab.
//   static String? tabFor(String sc) => switch (sc) {
//         'home' => 'home',
//         'shop' || 'brands' || 'stockpick' || 'stocktype' || 'search' || 'wishlist' || 'rxhome' || 'rangetype' || 'rangelist' || 'rangeprods' => 'shop',
//         'orders' => 'orders',
//         'account' ||
//         'preorder' ||
//         'certs' ||
//         'pricelist' ||
//         'ledger' ||
//         'transactions' ||
//         'invoices' ||
//         'salesreport' ||
//         'analysis' ||
//         'stafflogins' ||
//         'weblogin' ||
//         'language' ||
//         'contact' ||
//         'faq' ||
//         'about' ||
//         'terms' =>
//           'account',
//         _ => null,
//       };

//   /// The tab lit right now. A Shop-group screen (a brand, Brands, Search, Favorites, ...) that was opened from Home
//   /// or from the Account tab keeps that tab lit instead of jumping to Shop; opening it from the Shop tab keeps Shop lit.
//   String? get activeTab {
//     final t = tabFor(screen);
//     if (t == 'shop' && hist.isNotEmpty) {
//       final from = tabFor(hist.first);
//       if (from == 'home' || from == 'account') return from;
//     }
//     return t;
//   }

//   void tab(String t) {
//     hist = [];
//     go(t, push: false);
//   }

//   @override
//   void dispose() {
//     _nudgeT?.cancel();
//     _toastT?.cancel();
//     _loaderT?.cancel();
//     super.dispose();
//   }
// }

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:air_smart_lens/core/orderWindow.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/brands.dart';
import '../core/Data/responseModel/brandsResModel.dart';
import '../core/Data/responseModel/catalogResModel.dart' as catalog_res;
import '../core/Data/responseModel/SearchPowerResModel.dart' as power_res;

import '../core/Data/responseModel/productDetailsResModel.dart';
import '../core/catalog_data.dart';
import '../core/format.dart';
import '../core/js_compat.dart';
import '../core/logic.dart';
import '../core/models.dart';
import '../core/quantity.dart';
import '../core/stock.dart';
import '../data/content.dart';
import '../data/ordering_api.dart';
import '../services/device_store.dart';
import '../services/sound_service.dart';

/// Who is using the app. Vishal sets four switches per account and staff login:
/// show prices, show availability, add to cart, place order.
class Persona {
  final bool price;
  final bool order;
  final String send;
  const Persona(this.price, this.order, this.send);
  static const all = {
    'owner': Persona(true, true, 'Place order'),
    'staff': Persona(true, false, 'Save to shop cart'),
    'sub': Persona(false, false, 'Send to my distributor'),
  };
}

class ProdView {
  int? mi; // index into matches (product opened from a power)
  int? pid; // product opened from a brand, search or favorites
  double n; // quantity
  bool scan; // opened from a scanned QR code
  ProdView({this.mi, this.pid, this.n = 1, this.scan = false});
}

class BulkState {
  int? pid;
  int li;
  Map<String, double> grid; // pairs, or lenses for a one-eye progressive grid
  String? sel;
  String eye; // progressive grids: 'P' pair, 'R' / 'L' one eye

  /// 5 Nov: every range of the product keeps its own grid while the customer moves between range tabs.
  /// `grids` holds one grid per range index; `grid` is the grid of the open range.
  Map<int, Map<String, double>> grids;

  /// Set when a cart line is reopened on the grid: it goes back into the same order.
  String? grp;
  BulkState({this.pid, this.li = 0, Map<String, double>? grid, this.sel, this.eye = 'P', this.grp})
      : grid = grid ?? {},
        grids = {};
}

class RxDetails {
  String ref, idx, coat, note;
  int? pick;
  RxDetails({this.ref = '', this.idx = '', this.coat = '', this.note = '', this.pick});
}

class LastOrder {
  final double n;
  final double v;
  final List<CartLine> cart;
  final DateTime until;
  bool cancelled;
  final String as;
  final String number;
  String? id; // the order's `_id` on the server, for Cancel order
  final String group; // 'parcel' or 'bulk' (5 Nov: each is placed on its own)
  LastOrder({required this.n, required this.v, required this.cart, required this.until, required this.as, required this.number, this.group = 'parcel'})
      : cancelled = false;
  bool get open => as == 'owner' && !cancelled && DateTime.now().isBefore(until);
}

/// A pre-order: a sold-out power held and sent as soon as stock arrives (not charged until then), or a whole
/// range pre-ordered from the price list.
class PreOrder {
  final String kind; // 'power' or 'range'
  final int pid, li;
  final Rx? rx, rxL;
  final double qR, qL, qty; // qty in pairs
  final String eye; // 'H' single vision / KT, 'P' pair, 'R' / 'L' one eye
  final String eta;
  const PreOrder({
    this.kind = 'power',
    required this.pid,
    required this.li,
    this.rx,
    this.rxL,
    this.qR = 0,
    this.qL = 0,
    required this.qty,
    this.eye = 'P',
    this.eta = '',
  });
}

/// The lock of a parcel order to one range of one lens.
typedef RangeLock = ({int pid, int li});

/// What a VOC1 code holds, in words (`qrInfo`).
class QrInfo {
  final String code;
  final Product p;
  final String eye;
  final int li;
  final String eyeTxt;
  final List<String> pw;
  final String range;
  final String name;
  const QrInfo({
    required this.code,
    required this.p,
    required this.eye,
    required this.li,
    required this.eyeTxt,
    required this.pw,
    required this.range,
    required this.name,
  });
}

/// `lockInfo()`: the lens (and range) a parcel order is limited to.
class LockInfo {
  final Product p;
  final int? li;
  final List<PowerBlock> bx;
  final bool cyl;
  const LockInfo(this.p, this.li, this.bx, this.cyl);
}

class LoaderState {
  final String text;
  const LoaderState(this.text);
}

/// The whole app state, mirroring `S` in the HTML prototype, with its actions.
class AppState extends ChangeNotifier {
  final OrderingApi api;
  final SoundService sound;
  final DeviceStore store;
  late final CatalogData data;
  late final AccountContent content;
  late final LensLogic logic;
  late final List<String> brands;
  final ValueNotifier<({String eye, String f, double v})?> wheelLive = ValueNotifier(null);
  String loginMobile = '';
  String loginCode = '';
  bool loginOtpSent = false;

  void setLoginOtpSent(bool v) {
    loginOtpSent = v;
    notifyListeners();
  }

  AppState({required this.api, required this.sound, DeviceStore? store}) : store = store ?? MemoryStore();

  Future<void> init() async {
    final d = await api.load();
    data = d.catalog;
    content = d.content;
    logic = LensLogic(catalog: data.catalog, superMasters: data.superMasters, stock: api.stock, customer: data.customer);
    brands = brandOrder(data.catalog);
    wish = LinkedHashSet.of([data.meta.favs[0], data.meta.favs[3]]);
    staffLogins = content.staffLogins;
    // settings kept on the phone
    final w = int.tryParse(store.getString('asl.welcome') ?? '') ?? -1;
    welcomeI = (w + 1) % data.welcome.length; // a different welcome poster every time the app opens
    store.setString('asl.welcome', '$welcomeI');
    if (store.getString('asl.unit') == 'pcs') unit = 'pcs';
    if (store.getString('asl.qrmake') == '0') qrMake = false;
    final t = store.getString('asl.theme');
    if (t == 'dark' || t == 'light') darkN.value = t == 'dark';
    if (store.getString('vo_fb') == '0') sound.enabled = false;
    try {
      final v = jsonDecode(store.getString('asl.wishp') ?? '[]');
      if (v is List) {
        wishP = [
          for (final x in v)
            if (x is String && qrInfo(x) != null) x,
        ];
      }
    } catch (_) {}
    loginMobile = api.demoMobile ?? '';
    loginCode = api.demoCode ?? '';

    // Check saved session / token (auto-login):
    String? token;
    try {
      if (Hive.isBoxOpen('userdata')) {
        token = Hive.box('userdata').get('token')?.toString();
      }
    } catch (_) {}
    token ??= store.getString('asl.token');

    if (token != null && token.trim().isNotEmpty) {
      screen = 'home';
      // the login's role is kept too, so a sub-customer is still a sub-customer after the app is opened again
      try {
        if (Hive.isBoxOpen('userdata') && Hive.box('userdata').get('isSubCustomer') == true) persona = 'sub';
      } catch (_) {}
    }
  }

  List<Product> get catalog => data.catalog;

  /// The customer from GET /customer/profile; the sample account only until the profile has arrived.
  Customer get cust => apiCustomer ?? data.customer;
  Customer? apiCustomer;

  /// Puts the profile's name, tier, credit limit and outstanding everywhere the app shows them.
  void applyProfileCustomer({String? name, String? tier, num? limit, num? outstanding}) {
    final n = name?.trim() ?? '', t = tier?.trim() ?? '';
    final next = Customer(
      name: n,
      tier: t,
      tierFactor: data.customer.tierFactor,
      limit: (limit ?? 0).round(),
      outstanding: (outstanding ?? 0).round(),
    );
    final old = apiCustomer;
    if (old != null && old.name == next.name && old.tier == next.tier && old.limit == next.limit && old.outstanding == next.outstanding) return;
    apiCustomer = next;
    notifyListeners();
  }

  /// True when a customer is signed in (a token is saved on this phone).
  bool get signedIn {
    try {
      if (Hive.isBoxOpen('userdata') && (Hive.box('userdata').get('token')?.toString().trim() ?? '').isNotEmpty) return true;
    } catch (_) {}
    return (store.getString('asl.token') ?? '').trim().isNotEmpty;
  }

  StockService get stock => api.stock;
  Product product(int pid) => logic.product(pid);

  final Map<String, int> _apiPidByKey = {};
  int _nextApiPid = 100000;

  /// The lens the app already knows by its API `_id`, or null.
  Product? productByApiId(String id) {
    final pid = _apiPidByKey[id.trim()];
    return pid == null ? null : logic.extraProducts[pid];
  }

  /// True for a cart line of an API lens: the server's cart has it too.
  bool isApiLine(CartLine c) {
    if (c.pid == null) return false;
    final id = product(c.pid!).apiId?.trim() ?? '';
    return id.isNotEmpty && !id.contains('|');
  }

  static String _resolveAppLensType(String? raw, String fallback) {
    final clean = (raw ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    if (clean.contains('single') || clean == 'sv') return LensType.sv;
    if (clean.contains('kt') || clean.contains('bifocal')) return LensType.kt;
    if (clean.contains('prog')) return LensType.prog;
    return fallback;
  }

  /// Registers (or updates) an API catalog item as a [Product] so results, details,
  /// favorites, cart and checkout work identically to catalog products.
  Product registerApiProduct(catalog_res.ListElement el, {required String fallbackLensType}) {
    final key = (el.id?.trim().isNotEmpty == true)
        ? el.id!.trim()
        : '${el.brand ?? ''}|${el.productName ?? ''}|${el.coating ?? ''}|${el.index ?? ''}|${el.rangeLabel ?? ''}|${el.productCode ?? ''}';
    final pid = _apiPidByKey.putIfAbsent(key, () => _nextApiPid++);

    final ptype = _resolveAppLensType(el.lensType, fallbackLensType);
    final rawBrand = (el.brand?.trim().isNotEmpty == true) ? el.brand!.trim() : (el.productName?.trim().isNotEmpty == true ? el.productName!.trim() : 'LENS');
    final brandUpper = rawBrand.toUpperCase();
    final idxStr = el.index != null ? el.index!.toStringAsFixed(2) : '';
    final coatingStr = (el.coating ?? '').trim();
    final baseStr = (el.base ?? '').trim();
    final nameStr = (el.productName?.trim().isNotEmpty == true)
        ? el.productName!.trim()
        : '${bname(brandUpper)} ${coatingStr.isNotEmpty ? coatingStr : 'HC'} $idxStr'.trim();

    final isMto = (el.lensNature ?? '').toLowerCase().contains('rx') ||
        (el.lensNature ?? '').toLowerCase().contains('made to order') ||
        (el.lensType ?? '').toLowerCase().contains('rx');

    var sMin = (el.minSph ?? -10).toDouble().clamp(-20.0, 10.0);
    var sMax = (el.maxSph ?? 6).toDouble().clamp(-20.0, 10.0);
    if (sMin > sMax) {
      final tmp = sMin;
      sMin = sMax;
      sMax = tmp;
    }
    var cMin = (el.minCyl ?? -4).toDouble().clamp(-6.0, 6.0);
    var cMax = (el.maxCyl ?? 4).toDouble().clamp(-6.0, 6.0);
    if (cMin > cMax) {
      final tmp = cMin;
      cMin = cMax;
      cMax = tmp;
    }
    final sStep = (el.stepSph != null && el.stepSph! >= 0.25) ? el.stepSph!.toDouble() : 0.25;
    final cStep = (el.stepCyl != null && el.stepCyl! >= 0.25) ? el.stepCyl!.toDouble() : 0.25;
    final ax = (el.axis != null && el.axis! > 0) ? el.axis!.round() : null;

    final rangeStr = (el.rangeLabel?.trim().isNotEmpty == true)
        ? el.rangeLabel!.trim()
        : (el.minSph != null && el.maxSph != null ? '${fmt(el.minSph!)} to ${fmt(el.maxSph!)}' : 'Standard');

    final addStr = (el.minAdd != null && el.maxAdd != null) ? 'ADD ${fmt(el.minAdd!)} to ${fmt(el.maxAdd!)}' : '';
    final double? addMinVal =
        (el.minAdd != null && el.maxAdd != null && el.minAdd! > 0 && el.maxAdd! > 0) ? math.min(el.minAdd!.toDouble(), el.maxAdd!.toDouble()) : null;
    final double? addMaxVal =
        (el.minAdd != null && el.maxAdd != null && el.minAdd! > 0 && el.maxAdd! > 0) ? math.max(el.minAdd!.toDouble(), el.maxAdd!.toDouble()) : null;
    // Per pair, by the same rule as the product page (updateProductFromDetails), so both show one price.
    final num? priceInt = (el.pricePerPair != null && el.pricePerPair! > 0)
        ? el.pricePerPair
        : (el.customerPrice != null && el.customerPrice! > 0)
            ? el.customerPrice
            : null;
    final imgUrl =
        (el.productImage?.trim().isNotEmpty == true) ? el.productImage!.trim() : (el.brandImage?.trim().isNotEmpty == true ? el.brandImage!.trim() : null);

    final line = PriceLine(
      dia: el.diameter?.round(),
      range: rangeStr,
      add: addStr,
      axis: ax != null ? '$ax' : '',
      price: priceInt,
      status: 'ok',
      read: rangeStr,
      boxes: [
        PowerBlock(
          s: [sMin, sMax],
          c: [cMin, cMax],
          ss: sStep,
          cs: cStep,
          cross: el.sphereSmallerThanCylinder == true,
          ax: ax,
          addMin: addMinVal,
          addMax: addMaxVal,
        ),
      ],
    );

    final product = Product(
      id: pid,
      brand: brandUpper,
      name: nameStr,
      coating: coatingStr,
      base: baseStr,
      ptype: ptype,
      rx: isMto,
      index: idxStr,
      material: (el.lensNature?.trim().isNotEmpty == true) ? el.lensNature!.trim() : indexNames[idxStr],
      features: baseStr.isNotEmpty ? baseStr : null,
      lines: [line],
      apiId: key,
      imageUrl: imgUrl,
      apiAvailable: el.available,
      apiNa: el.nAFlag == true,
      apiWished: el.isWishlisted,
    );

    logic.extraProducts[pid] = product;
    return product;
  }

  /// Updates or registers a [Product] using live Product Details API data (`Data`).
  Product updateProductFromDetails(Data d, {Product? existing}) {
    final key = d.id?.trim() ?? '';
    final pid = existing?.id ?? (key.isNotEmpty ? _apiPidByKey.putIfAbsent(key, () => _nextApiPid++) : _nextApiPid++);
    final fallbackLensType = existing?.ptype ?? lens;
    final ptype = _resolveAppLensType(d.lensType, fallbackLensType);

    final rawBrand =
        (d.brandName?.trim().isNotEmpty == true) ? d.brandName!.trim() : ((d.brand?.trim().isNotEmpty == true) ? d.brand!.trim() : (existing?.brand ?? 'LENS'));
    final brandUpper = rawBrand.toUpperCase();

    final idxStr = d.index != null ? d.index!.toStringAsFixed(2) : (existing?.index ?? '');

    final coatingStr = (d.coating?.trim().isNotEmpty == true) ? d.coating!.trim() : (existing?.coating ?? '');

    final baseStr = (d.base?.trim().isNotEmpty == true) ? d.base!.trim() : (existing?.base ?? '');

    final nameStr = (d.productName?.trim().isNotEmpty == true)
        ? d.productName!.trim()
        : (existing?.name ?? '${bname(brandUpper)} ${coatingStr.isNotEmpty ? coatingStr : 'HC'} $idxStr'.trim());

    final isMto = (d.lensNature ?? '').toLowerCase().contains('rx') ||
        (d.lensNature ?? '').toLowerCase().contains('made to order') ||
        (d.lensType ?? '').toLowerCase().contains('rx') ||
        (existing?.rx ?? false);

    var sMin = (d.minSph ?? -10).toDouble().clamp(-20.0, 10.0);
    var sMax = (d.maxSph ?? 6).toDouble().clamp(-20.0, 10.0);
    if (sMin > sMax) {
      final tmp = sMin;
      sMin = sMax;
      sMax = tmp;
    }
    var cMin = (d.minCyl ?? -4).toDouble().clamp(-6.0, 6.0);
    var cMax = (d.maxCyl ?? 4).toDouble().clamp(-6.0, 6.0);
    if (cMin > cMax) {
      final tmp = cMin;
      cMin = cMax;
      cMax = tmp;
    }
    final sStep = (d.stepSph != null && d.stepSph! >= 0.25) ? d.stepSph!.toDouble() : 0.25;
    final cStep = (d.stepCyl != null && d.stepCyl! >= 0.25) ? d.stepCyl!.toDouble() : 0.25;
    final ax = (d.axis != null && d.axis! > 0) ? d.axis!.round() : null;

    final rangeStr = (d.rangeLabel?.trim().isNotEmpty == true)
        ? d.rangeLabel!.trim()
        : (existing != null && existing.lines.isNotEmpty
            ? existing.lines.first.range
            : (d.minSph != null && d.maxSph != null ? '${fmt(d.minSph!.toDouble())} to ${fmt(d.maxSph!.toDouble())}' : 'Standard'));

    final addStr = (d.minAdd != null && d.maxAdd != null) ? 'ADD ${fmt(d.minAdd!.toDouble())} to ${fmt(d.maxAdd!.toDouble())}' : '';
    final existingBox = existing != null && existing.lines.isNotEmpty && existing.lines.first.boxes.isNotEmpty ? existing.lines.first.boxes.first : null;
    final double? addMinVal =
        (d.minAdd != null && d.maxAdd != null && d.minAdd! > 0 && d.maxAdd! > 0) ? math.min(d.minAdd!.toDouble(), d.maxAdd!.toDouble()) : existingBox?.addMin;
    final double? addMaxVal =
        (d.minAdd != null && d.maxAdd != null && d.minAdd! > 0 && d.maxAdd! > 0) ? math.max(d.minAdd!.toDouble(), d.maxAdd!.toDouble()) : existingBox?.addMax;
    final rawPrice =
        (d.pricePerPair != null && d.pricePerPair! > 0) ? d.pricePerPair : ((d.customerPrice != null && d.customerPrice! > 0) ? d.customerPrice : null);
    final num? priceInt = rawPrice != null ? rawPrice : (existing != null && existing.lines.isNotEmpty ? existing.lines.first.price : null);

    final imgUrl = (d.productImage?.trim().isNotEmpty == true)
        ? d.productImage!.trim()
        : ((d.brandImage?.trim().isNotEmpty == true) ? d.brandImage!.trim() : existing?.imageUrl);

    final line = PriceLine(
      dia: d.diameter?.round() ?? (existing != null && existing.lines.isNotEmpty ? existing.lines.first.dia : null),
      range: rangeStr,
      add: addStr,
      axis: ax != null ? '$ax' : (existing != null && existing.lines.isNotEmpty ? existing.lines.first.axis : ''),
      price: priceInt,
      status: 'ok',
      read: rangeStr,
      boxes: [
        PowerBlock(
          s: [sMin, sMax],
          c: [cMin, cMax],
          ss: sStep,
          cs: cStep,
          cross: d.sphereSmallerThanCylinder == true,
          ax: ax,
          addMin: addMinVal,
          addMax: addMaxVal,
        ),
      ],
    );

    final updated = Product(
      id: pid,
      brand: brandUpper,
      name: nameStr,
      coating: coatingStr,
      base: baseStr,
      ptype: ptype,
      rx: isMto,
      index: idxStr,
      material: (d.lensNature?.trim().isNotEmpty == true) ? d.lensNature!.trim() : (existing?.material ?? indexNames[idxStr]),
      features: baseStr.isNotEmpty ? baseStr : existing?.features,
      lines: [line],
      apiId: key.isNotEmpty ? key : existing?.apiId,
      imageUrl: imgUrl,
      apiAvailable: d.available ?? existing?.apiAvailable,
      apiNa: d.nAFlag ?? (existing?.apiNa ?? false),
      apiWished: existing?.apiWished,
    );

    logic.extraProducts[pid] = updated;

    if (prod != null && prod!.mi != null && prod!.mi! < matches.length) {
      final currentMatch = matches[prod!.mi!];
      if (currentMatch.p.id == pid || currentMatch.p.apiId == key) {
        final re = logic.matchProduct(updated, currentMatch.uR, currentMatch.uL);
        matches[prod!.mi!] = re != null
            ? re.withIndex(prod!.mi!)
            : Match(
                p: updated,
                li: 0,
                liL: 0,
                uR: currentMatch.uR,
                uL: currentMatch.uL,
                mto: updated.rx,
                mi: prod!.mi!,
              );
      }
    }

    return updated;
  }

  /// Matches an API catalog item against the currently dialled power; returns null when the
  /// product's range does not cover it.
  Match? apiMatchFor(catalog_res.ListElement el) {
    final p = registerApiProduct(el, fallbackLensType: lens);
    return logic.matchProduct(p, rx, rxL);
  }

  /// A lens the power search found, as a row of the results list. The server chose it and its power, so the power
  /// is not checked again on the phone. Null when the server sent no lens with it.
  Match? serverMatch(power_res.SearchPowerMatch m) {
    final it = m.product;
    final id = [it?.id, it?.listId, it?.pid, m.pid, m.productId].map((v) => v?.trim() ?? '').firstWhere((v) => v.isNotEmpty, orElse: () => '');
    final known = id.isEmpty ? null : productByApiId(id);
    if (id.isEmpty || (it == null && known == null)) return null;
    num? price;
    for (final v in [m.price, it?.pricePerPair, it?.customerPrice, it?.price, it?.lines?.firstOrNull?.listPrice]) {
      if (price == null && v != null && v > 0) price = v;
    }
    final Product p;
    if (it == null) {
      p = known!;
    } else {
      // The search may send the lens without its range: then the range the app already has stays.
      final line = known?.lines.firstOrNull, box = line?.boxes.firstOrNull;
      final own = it.minSph != null && it.maxSph != null;
      num? keep(num? sent, num? had) => own ? sent : (sent ?? had);
      p = registerApiProduct(
        catalog_res.ListElement(
          id: id,
          brand: it.brand,
          brandImage: it.brandImage,
          productImage: it.productImage ?? it.image ?? known?.imageUrl,
          index: it.index ?? num.tryParse(known?.index ?? ''),
          base: it.base ?? known?.base,
          coating: it.coating ?? it.coatingCode,
          lensType: it.lensType,
          diameter: it.diameter ?? it.lines?.firstOrNull?.dia ?? line?.dia,
          productCode: it.productCode,
          nAFlag: false,
          minSph: keep(it.minSph, box?.s.first),
          maxSph: keep(it.maxSph, box?.s.last),
          minCyl: keep(it.minCyl, box?.c.first),
          maxCyl: keep(it.maxCyl, box?.c.last),
          stepSph: keep(it.stepSph, box?.ss),
          stepCyl: keep(it.stepCyl, box?.cs),
          minAdd: keep(it.minAdd, box?.addMin),
          maxAdd: keep(it.maxAdd, box?.addMax),
          axis: keep(it.axis, box?.ax),
          sphereSmallerThanCylinder: it.sphereSmallerThanCylinder ?? box?.cross,
          rangeLabel: it.rangeLabel ?? it.lines?.firstOrNull?.range ?? line?.range,
          productName: it.productName ?? it.name,
          lensNature: it.lensNature ?? known?.material,
          pricePerPair: price ?? line?.price,
          available: known?.apiAvailable ?? true,
          isWishlisted: it.isWishlisted ?? known?.apiWished,
        ),
        fallbackLensType: lens,
      );
    }

    Rx pw(power_res.SearchPowerEyePower? u, Rx asked) => Rx(
          sph: (u?.sph ?? asked.sph).toDouble(),
          cyl: (u?.cyl ?? asked.cyl).toDouble(),
          axis: u?.axis != null && u!.axis! > 0 ? u.axis!.round() : asked.axis,
          add: (u?.add ?? asked.add).toDouble(),
        );
    final uR = pw(m.uR, rx);
    final uL = rxL == null ? null : pw(m.uL ?? m.uR, rxL!);
    final st = StockService.readStatus(
      status: m.stock?.status ?? it?.stockStatus,
      quantity: (m.stock?.status ?? it?.stockStatus) == null ? (m.stock?.totalQuantity ?? it?.stockQuantity) : null,
    );
    final mto = m.mto ?? it?.isMto ?? p.rx;
    if (st != null && !mto) {
      stock.setPower(id, logic.cellKey(p, 0, uR), st);
      if (uL != null) stock.setPower(id, logic.cellKey(p, 0, uL), st);
    }
    return Match(
      p: p,
      li: 0,
      liL: 0,
      uR: uR,
      uL: uL,
      dR: m.dR ?? false,
      dL: m.dL ?? false,
      diff: m.diff ?? false,
      mto: mto,
      byServer: true,
    );
  }

  /// The stock of the powers of an API lens has arrived. Like [replaceCart] it runs in the background, so the toast
  /// and the side menu stay.
  void putPowers(String apiId, Map<String, StockStatus> powers, {bool complete = false}) {
    stock.setPowers(apiId, powers, complete: complete);
    notifyListeners();
  }

  /// Opens the product page for a lens from the parcel results list. [n] is the quantity it starts
  /// with: the one set on the power screen.
  void openApiMatch(Match m, {double n = 1}) {
    _resultsEpoch = screen == 'results' ? viewEpoch : null;
    final indexed = m.withIndex(0);
    matches = [indexed];
    prod = ProdView(mi: 0, n: n);
    go('product');
  }

  // ---------------- navigation ----------------
  String screen = 'welcome';
  List<String> hist = [];

  /// Changes whenever the screen should start again at the top.
  int viewEpoch = 0;

  /// The last epoch handed out; epochs only grow, so a restored one is never reused by another screen.
  int _epochSeq = 0;

  /// The results list's epoch while one of its lenses' product page is open: Back restores it, so
  /// the list comes back at the same scroll place.
  int? _resultsEpoch;
  bool _keepScroll = false;

  // ---------------- parcel order ----------------
  String lens = LensType.sv;
  Rx rx = const Rx(sph: -2, cyl: -0.5, axis: 90, add: 2);
  Rx? rxL;
  String eye = 'R';
  String field = 'sph';
  final Set<String> optIdx = {};
  final Set<String> optCoat = {};
  int? only;
  List<Match> matches = [];
  ProdView? prod;
  String peye = 'P';
  double aq = 1;
  double pickSign = -1;
  bool rxMode = false;
  RxDetails rxd = RxDetails();

  // ---------------- stock order ----------------
  BulkState bulk = BulkState();
  String? stype;
  String q = '';

  // ---------------- browsing ----------------
  String? brand;

  /// The brand as the API sent it (picture, name, description, product count) for the brand page; null when the
  /// page was opened without it.
  BrandItem? brandInfo;
  String btab = 'All';
  String? plBrand;

  // ---------------- session ----------------
  final List<CartLine> cart = [];

  /// 5 Nov: lines saved for later (never ordered; stock is checked again when moved back).
  final List<CartLine> saved = [];

  /// The group being checked out ('parcel' / 'bulk'), the cart view ('all' / 'parcel' / 'bulk') and the cart lines
  /// whose power table is opened in full.
  String? coGroup;
  String cview = 'all';
  final Set<int> cexp = {};

  /// Where the order being built started (5 Nov): 'parcel' (the parcel flow), 'bulk' (the bulk flow) or 'free'
  /// (brands, search, favourites, Shop by range, a product page). Free lines get Order as: Parcel / Bulk in the cart.
  String via = 'free';
  LastOrder? lastOrder;
  double dropped = 0;
  String persona = 'owner';
  late LinkedHashSet<int> wish;
  final LinkedHashSet<String> wishR = LinkedHashSet(); // saved ranges, 'pid:li'
  List<String> wishP = []; // saved powers, as VOC1 codes
  final Set<int> bopen = {}; // brand cards with their range details open
  String remark = '';
  final List<PreOrder> pre = [];

  // ---------------- 29 Oct – 3 Nov ----------------
  String unit = 'pairs'; // 'pairs' or 'pcs' (single vision and KT)
  Map<String, bool> off = {'sph': false, 'cyl': false}; // SPH / CYL switched off on the wheels (3 Nov)
  RangeLock? lockR; // parcel order inside one range
  String pview = 'wheel'; // inside a range: 'wheel' or 'chart'
  Map<String, double> pq = {}; // power chart quantities, grid key -> pairs (or lenses for one eye)
  Map<int, Map<String, double>> pqs = {}; // 6 Nov: power chart quantities of the other ranges (Order by power)
  int? pcLi; // 6 Nov: the range the power chart shows
  /// 6 Nov: Order by power for a whole lens (free wheels over every range, range strip, chart with range tabs).
  /// A range chosen on the product page works as before: that range only, no strip, no tabs.
  bool byPow = false;
  String? pcSel; // power chart: selected box
  bool qrMake = true; // side menu › button beside each power: QR code (true) or Favorite (false)
  bool? get dark => darkN.value; // null = follow the phone
  final ValueNotifier<bool?> darkN = ValueNotifier(null);
  String rgType = LensType.sv; // Shop by range
  int rgI = 0;
  String rgCode = '';
  String rgRead = '';
  String rgGroup = '';
  int bulkPre = 0; // sold-out boxes pre-ordered by the last Add of a grid
  List<String> myQR = []; // QR labels made on this phone
  int welcomeI = -1;
  String lang = 'en';
  late List<StaffLogin> staffLogins;
  bool get fb => sound.enabled;

  // transient UI
  String? toastMsg;
  int toastId = 0;
  Timer? _toastT;
  LoaderState? loader;
  Timer? _loaderT;
  bool drawerOpen = false;

  /// Cart lines with an API call running: only these show the small loader.
  final Set<Object> _busy = {};
  bool isBusy(Object x) => _busy.contains(x);
  bool get anyBusy => _busy.isNotEmpty;
  void setBusy(Iterable<Object> xs, bool on) {
    on ? _busy.addAll(xs) : _busy.removeAll(xs);
    notifyListeners();
  }

  /// Add to cart is running: the button shows a small loader and the screen takes no taps until it ends.
  bool adding = false;
  void setAdding(bool on) {
    adding = on;
    notifyListeners();
  }

  bool? apiAllowOrder;
  bool? apiAllowCart;
  bool? apiShowQuantity;
  bool? apiHidePrice;
  String? apiCheckoutAs;

  /// Puts the permissions of GET /customer/profile on the screens. True when one of them changed. The side menu,
  /// the toast and the scroll place stay as they are, since this runs in the background.
  bool applyProfilePermissions({
    bool? allowOrder,
    bool? allowCart,
    bool? showQuantity,
    bool? hidePrice,
    String? checkoutAs,
  }) {
    final changed =
        apiAllowOrder != allowOrder || apiAllowCart != allowCart || apiShowQuantity != showQuantity || apiHidePrice != hidePrice || apiCheckoutAs != checkoutAs;
    if (!changed) return false;
    apiAllowOrder = allowOrder;
    apiAllowCart = allowCart;
    apiShowQuantity = showQuantity;
    apiHidePrice = hidePrice;
    apiCheckoutAs = checkoutAs;
    notifyListeners();
    return true;
  }

  bool get canOrder => apiAllowOrder ?? Persona.all[persona]!.order;
  bool get showPrice => apiHidePrice != null ? !apiHidePrice! : Persona.all[persona]!.price;
  bool get allowCart => apiAllowCart ?? true;
  bool get showQuantity => apiShowQuantity ?? true;

  /// How this login checks out, by GET /customer/profile: 'order' places the order; 'send_to_vishal' and
  /// 'send_to_distributor' send the cart as a request. Without a clear word from the server Place order decides.
  String get checkoutAs {
    const known = {'order', 'send_to_vishal', 'send_to_distributor'};
    final v = apiCheckoutAs?.trim().toLowerCase() ?? '';
    if (known.contains(v)) return v;
    if (canOrder) return 'order';
    return persona == 'sub' ? 'send_to_distributor' : 'send_to_vishal';
  }

  /// This login's cart goes out as a request, not as an order.
  bool get sendsRequest => checkoutAs != 'order';

  /// Place order is off and the login may not send a request either.
  bool get orderBlocked => signedIn && !sendsRequest && !canOrder;

  /// The words on Checkout's button.
  String get checkoutLabel => !signedIn
      ? Persona.all[persona]!.send
      : switch (checkoutAs) {
          'send_to_vishal' => 'Send to Vishal',
          'send_to_distributor' => 'Send to my distributor',
          _ => canOrder ? 'Place order' : 'Order placement restricted',
        };
  String pr(num v) => showPrice ? money(v) : '';
  String tr(String s) => lang == 'hi' && hindi.containsKey(s) ? hindi[s]! : s;

  // ---------------- core helpers ----------------

  String? _lastScreen;

  void _render({bool keep = false}) {
    if (!(keep || _keepScroll)) viewEpoch = ++_epochSeq;
    _keepScroll = false;
    // every redraw closes the toast and the side menu, as render() did
    _toastT?.cancel();
    toastMsg = null;
    drawerOpen = false;
    _normalize();
    if (screen == 'cart') cview = cartView; // a chosen group that is now empty shows All again
    // a gentle heads-up when the cart opens with a line that cannot be supplied in full
    if (screen == 'cart' && _lastScreen != 'cart' && cart.any((c) => logic.lineAvail(c) < c.qty)) {
      Timer(const Duration(milliseconds: 220), sound.warn);
    }
    _lastScreen = screen;
    // the cart nudge runs only while there is something in the cart (3 Nov)
    if (cart.isEmpty) {
      _nudgeT?.cancel();
      nudge = false;
    } else if (_nudgeT == null || !_nudgeT!.isActive) {
      _armNudge();
    }
    notifyListeners();
  }

  /// Keep the current scroll position on the next render (`S.keepScroll = true`).
  void refresh() => _render(keep: true);

  /// The state fix-ups the HTML app did while drawing a screen.
  void _normalize() {
    if (screen == 'rx') {
      if (lens != LensType.sv) {
        rx = rx.copyWith(axis: nearestAx(rx.axis, lens));
        if (rxL != null) rxL = rxL!.copyWith(axis: nearestAx(rxL!.axis, lens));
      }
      fitLock();
      offFix();
      if ((qKind(lens, peye) != 'P' || !rxMode) && rxL != null) {
        // 30 Oct: a parcel pair is one power for both eyes; a different eye is ordered with Right / Left eye only
        rxL = null;
        eye = 'R';
      }
      if (!rxCols.contains(field)) field = 'sph';
    }
    if (screen == 'options' || screen == 'results') filtered();
    if (screen == 'product') {
      prod ??= ProdView(pid: data.meta.favs[0]);
    }
    if (screen == 'rxdetails') {
      final m = logic.matchProducts(lens, rx, rxL).where((x) => x.mto).toList();
      matches = [for (var i = 0; i < m.length; i++) m[i].withIndex(i)];
      if (rxd.pick == null || rxd.pick! >= m.length) rxd.pick = m.isNotEmpty ? 0 : -1;
    }
  }

  /// Screens where a new order is not yet parcel or bulk (5 Nov): lines added after them are 'free'.
  static const freeScreens = {'home', 'shop', 'brands', 'brand', 'search', 'wishlist', 'rangetype', 'ranges', 'rangelist', 'favorites'};

  void go(String sc, {bool push = true}) {
    if (freeScreens.contains(sc)) via = 'free';
    if (push && screen != sc) hist.add(screen);
    screen = sc;
    drawerOpen = false;
    _render();
  }

  void back() {
    if (screen == 'options') {
      optIdx.clear();
      optCoat.clear();
    }
    final from = screen;
    screen = hist.isNotEmpty ? hist.removeLast() : 'home';
    drawerOpen = false;
    final restore = from == 'product' && screen == 'results' ? _resultsEpoch : null;
    _resultsEpoch = null;
    if (restore != null) {
      viewEpoch = restore;
      _render(keep: true);
    } else {
      _render();
    }
  }

  void toast(String msg) {
    _toastT?.cancel();
    toastMsg = msg;
    toastId++;
    notifyListeners();
    _toastT = Timer(const Duration(milliseconds: 2800), () {
      toastMsg = null;
      notifyListeners();
    });
  }

  void showLoader(String text, int? ms, [VoidCallback? then]) {
    _loaderT?.cancel();
    loader = LoaderState(text);
    notifyListeners();
    if (ms != null) {
      _loaderT = Timer(Duration(milliseconds: ms), () {
        loader = null;
        notifyListeners();
        then?.call();
      });
    }
  }

  void hideLoader() {
    _loaderT?.cancel();
    loader = null;
    notifyListeners();
  }

  void resetOrder() {
    byPow = false;
    off = {'sph': false, 'cyl': false};
    rxMode = false;
    pq = {};
    pqs = {};
    pcLi = null;
    pcSel = null;
    rxL = null;
    eye = 'R';
    only = null;
    lockR = null;
    peye = 'P';
    aq = 1;
    optIdx.clear();
    optCoat.clear();
  }

  ({double n, double v}) get cartTotals {
    var n = 0.0, v = 0.0;
    for (final c in cart) {
      n += c.qty;
      v += c.qty * c.price;
    }
    return (n: n, v: v);
  }

  /// `rxCols()`: no CYL or AXIS wheel inside a lens or range made without cylinder.
  List<String> get rxCols {
    final base = lens == LensType.sv ? const ['sph', 'cyl'] : const ['sph', 'cyl', 'axis', 'add'];
    final l = lockInfo;
    return l != null && !l.cyl ? base.where((c) => c != 'cyl' && c != 'axis').toList() : base;
  }

  // ---------------- ordering inside one product or range (29 Oct) ----------------

  LockInfo? get lockInfo {
    if (rxMode || only == null) return null;
    final p = product(only!);
    if (p.rx) return null;
    final li = lockR != null && lockR!.pid == p.id ? lockR!.li : null;
    final bx = [
      for (final i in li != null ? [li] : List.generate(p.lines.length, (i) => i)) ...p.lines[i].boxes,
    ];
    if (bx.isEmpty) return null;
    return LockInfo(p, li, bx, bx.any((b) => b.c[0] != 0 || b.c[1] != 0));
  }

  static List<double> _uniqS(Iterable<double> a) => ({for (final v in a) toFixedNum(v)}.toList()..sort());

  /// `lockVals(f, T)`: the values a field can take inside the lock, or null for any.
  List<double>? lockVals(String f, Rx t) {
    final l = lockInfo;
    if (l == null) return null;
    switch (f) {
      case 'sph':
        return _uniqS(l.bx.expand((b) => spanVals(b.s, b.ss ?? 0.25)));
      case 'cyl':
        final v = _uniqS(
          l.bx.expand(
            (b) => inSpan(t.sph, b.s, b.ss ?? 0.25) ? spanVals(b.c, b.cs ?? 0.25).where((c) => !b.cross || t.sph.abs() < c.abs() - eps) : const <double>[],
          ),
        );
        return v.isNotEmpty ? v : const [0.0];
      case 'axis':
        if (t.cyl == 0) return null;
        final a = {
          for (final b in l.bx)
            if (b.ax != null && b.ax != 0 && blockHas(b, t.sph, t.cyl)) b.ax!.toDouble(),
        }.toList()
          ..sort();
        return a.isNotEmpty ? a : null;
      case 'add':
        if (l.p.ptype == LensType.sv) return null;
        final hasLimits = l.bx.any((b) => b.addMin != null || b.addMax != null);
        if (!hasLimits) return List.of(adds);
        final out = _uniqS(l.bx.expand((b) => adds.where((a) => a >= (b.addMin ?? 1.0) - eps && a <= (b.addMax ?? 3.0) + eps)));
        return out.isNotEmpty ? out : List.of(adds);
    }
    return null;
  }

  int? axisFixed(Rx t) {
    final a = lockVals('axis', t);
    return a != null && a.length == 1 ? a[0].round() : null;
  }

  static double nearestIn(double v, List<double> list) => list.reduce((b, x) => (x - v).abs() < (b - v).abs() ? x : b);

  /// `fitLock()`: every input snaps into the lock.
  void fitLock() {
    if (lockInfo == null) return;
    Rx fit(Rx t) {
      for (final f in const ['sph', 'cyl', 'axis', 'add']) {
        final v = lockVals(f, t);
        if (v != null && v.isNotEmpty) t = t.withField(f, nearestIn(t.field(f), v));
      }
      return t;
    }

    rx = fit(rx);
    if (rxL != null) rxL = fit(rxL!);
    if (!rxCols.contains(field)) field = 'sph';
  }

  /// `fxMatch(m)`: the chosen lens's match for the dialled power; inside a locked range it is always that range.
  Match? fxMatch(List<Match> m) {
    if (only == null) return null;
    final fx = product(only!);
    final l = lockInfo;
    if (l != null && l.li != null) {
      final ok = logic.lineMatches(fx, l.li!, rx) && (rxL == null || logic.lineMatches(fx, l.li!, rxL!));
      return ok ? Match(p: fx, li: l.li!, liL: l.li!, uR: rx, uL: rxL) : null;
    }
    return m.where((x) => x.p.id == fx.id).firstOrNull ?? (fx.ptype == lens ? logic.matchProduct(fx, rx, rxL) : null);
  }

  // ---------------- SPH / CYL switches (3 Nov) ----------------
  /// Off = that power is 0 and its wheel is greyed out. CYL off also greys out AXIS. One of the two stays on.
  bool fOff(String f) => f == 'axis' ? off['cyl']! : (off[f] ?? false);

  void offFix() {
    Rx fx(Rx t) => t.copyWith(sph: fOff('sph') ? 0 : t.sph, cyl: fOff('cyl') ? 0 : t.cyl);
    rx = fx(rx);
    if (rxL != null) rxL = fx(rxL!);
  }

  bool canTog(String f, List<String> cols) {
    if (f != 'sph' && f != 'cyl') return false;
    if (!cols.contains('sph') || !cols.contains('cyl')) return false;
    if (fOff(f)) return true;
    final lv = lockVals(f, padTarget);
    return lv == null || (lv.length > 1 && lv.any((v) => v.abs() < 1e-6));
  }

  /// Sphere off and no cylinder set yet: the power is not complete.
  bool get needCyl => fOff('sph') && [rx, if (rxL != null) rxL!].any((t) => t.cyl == 0);

  void toggleField(String f) {
    final other = f == 'sph' ? 'cyl' : 'sph';
    if (!off[f]! && off[other]!) off[other] = false; // one of the two is always on
    off[f] = !off[f]!;
    if (off[f]! && field == f) field = f == 'sph' ? 'cyl' : 'sph';
    offFix();
    sound.toggle();
    final msg = !off[f]!
        ? '${f == 'sph' ? 'Sphere' : 'Cylinder'} on: set it on its wheel.'
        : f == 'cyl'
            ? 'Cylinder off${lens != LensType.sv ? ' (and axis)' : ''}: sphere only.'
            : 'Sphere off: cylinder only.';
    refresh();
    toast(msg);
  }

  /// The power being set: the right eye, or the left when it is entered separately.
  Rx get padTarget => (eye == 'L' && rxL != null) ? rxL! : rx;
  set padTarget(Rx v) {
    if (eye == 'L' && rxL != null) {
      rxL = v;
    } else {
      rx = v;
    }
  }

  String get eyeLab {
    if (lens != LensType.prog) return 'BE · both eyes';
    if (peye == 'R') return 'Right eye (OD)';
    if (peye == 'L') return 'Left eye (OS)';
    if (!rxMode) return 'BE';
    return eye == 'L' && rxL != null ? 'Left eye (OS)' : 'Right eye (OD)';
  }

  ({List<Match> m, int nEx, int nNear, int nMto, String mode}) rxModeInfo(String lt) {
    final m = logic.matchProducts(lt, rx, rxL);
    final nEx = m.where((x) => !x.mto && !x.diff && logic.orderable(x)).length;
    final nNear = m.where((x) => x.diff && logic.orderable(x)).length;
    final nMto = m.where((x) => x.mto).length;
    final nList = m.where((x) => !x.mto && !x.diff).length;
    final mode = nEx > 0
        ? 'ok'
        : nNear > 0
            ? 'near'
            : nMto > 0
                ? 'mto'
                : nList > 0
                    ? 'listed'
                    : 'rx';
    return (m: m, nEx: nEx, nNear: nNear, nMto: nMto, mode: mode);
  }

  ({List<Match> all, List<Match> list}) filtered() {
    final m = logic.matchProducts(lens, rx, rxL);
    final all = [for (var i = 0; i < m.length; i++) m[i].withIndex(i)];
    matches = all;
    var list = all;
    if (only != null) list = list.where((x) => x.p.id == only).toList();
    if (optIdx.isNotEmpty) list = list.where((x) => optIdx.contains(x.p.index)).toList();
    if (optCoat.isNotEmpty) list = list.where((x) => optCoat.contains(coatKey(x.p))).toList();
    return (all: all, list: list);
  }

  num? pairPrice(Product p, int li, [int? liL]) => logic.pairPrice(p, li, liL);

  num? fromPrice(Product p) => logic.fromPrice(p);

  String pwShort(Rx x, Rx asked, String lt) =>
      fmt(x.sph) + (x.cyl != 0 ? ' / ${fmt(x.cyl)}' : '') + (lt != LensType.sv && x.add != asked.add ? ' · ADD ${fmt(x.add)}' : '');

  String diffText(Match m, String lt) {
    final l = rxL ?? rx;
    if (m.uL == null) return 'supplied as ${pwShort(m.uR, rx, lt)}';
    return 'supplied as ${[if (m.dR) 'R ${pwShort(m.uR, rx, lt)}', if (m.dL) 'L ${pwShort(m.uL!, l, lt)}'].join(' · ')}';
  }

  void _pushLine(Match m, double qR, double qL) {
    cart.add(
      logic.makeLine(m, qR, qL, asked: rx, askedL: rxL)
        ..grp = via == 'bulk' ? 'bulk' : 'parcel'
        ..free = via == 'free',
    );
  }

  // ---------------- cart groups (5 Nov) ----------------

  /// `cartGroups()`: the cart split into its two orders, with each line's index.
  ({List<int> parcel, List<int> bulk}) get cartGroups {
    final p = <int>[], b = <int>[];
    for (var i = 0; i < cart.length; i++) {
      (cart[i].group == 'bulk' ? b : p).add(i);
    }
    return (parcel: p, bulk: b);
  }

  /// The cart as the server has it (see `syncCartFromApi`). Unlike [refresh] it leaves the toast and the side
  /// menu open, since it runs in the background.
  void replaceCart(List<CartLine> lines) {
    if (lines.length != cart.length || Iterable<int>.generate(lines.length).any((i) => !identical(lines[i], cart[i]))) cexp.clear();
    cart
      ..clear()
      ..addAll(lines);
    _cartChanged();
  }

  /// Takes these lines off the phone's cart, once the server has done so.
  void dropCartLines(Set<CartLine> lines) {
    cart.removeWhere(lines.contains);
    cexp.clear();
    _cartChanged();
  }

  void _cartChanged() {
    if (screen == 'cart') cview = cartView;
    if (cart.isEmpty) {
      _nudgeT?.cancel();
      nudge = false;
    } else if (_nudgeT == null || !_nudgeT!.isActive) {
      _armNudge();
    }
    notifyListeners();
  }

  static ({double n, double v}) groupTotals(Iterable<CartLine> l) {
    var n = 0.0, v = 0.0;
    for (final c in l) {
      n += c.qty;
      v += c.qty * c.price;
    }
    return (n: n, v: v);
  }

  /// `coGroup()`: the group being checked out.
  String get checkoutGroup {
    final g = cartGroups;
    if (coGroup == 'parcel' && g.parcel.isNotEmpty) return 'parcel';
    if (coGroup == 'bulk' && g.bulk.isNotEmpty) return 'bulk';
    return g.parcel.isNotEmpty ? 'parcel' : 'bulk';
  }

  /// Order as: Parcel / Bulk on a free line.
  void setLineGroup(int i, String g) {
    if (i < 0 || i >= cart.length) return;
    sound.toggle();
    cart[i].grp = g;
    refresh();
    toast('Moved to the $g order');
  }

  /// The group of the cart's main Check out button: the shown group, the only group, or parcel first.
  String get cartCheckoutDefault {
    final g = cartGroups;
    final v = cartView;
    if (v != 'all') return v;
    return g.parcel.isNotEmpty ? 'parcel' : 'bulk';
  }

  /// The cart view, back to 'all' when the chosen group is empty.
  String get cartView {
    final g = cartGroups;
    if (cview == 'parcel' && g.parcel.isEmpty) return 'all';
    if (cview == 'bulk' && g.bulk.isEmpty) return 'all';
    return cview;
  }

  void setCview(String v) {
    cview = v;
    refresh();
  }

  void toggleCexp(int i) {
    if (!cexp.remove(i)) cexp.add(i);
    refresh();
  }

  void saveForLater(int i) {
    if (i < 0 || i >= cart.length) return;
    saved.insert(0, cart.removeAt(i));
    refresh();
    toast('Saved for later. It will not be ordered.');
  }

  void moveToCart(int i) {
    if (i < 0 || i >= saved.length) return;
    final c = saved.removeAt(i);
    cart.add(c);
    refresh();
    toast('Moved back to the ${c.group == 'bulk' ? 'bulk' : 'parcel'} order');
  }

  void removeSaved(int i) {
    if (i < 0 || i >= saved.length) return;
    sound.remove();
    saved.removeAt(i);
    refresh();
  }

  // ---------------- actions (data-a) ----------------

  void toLogin() {
    loginOtpSent = false;
    go('login');
  }

  void signIn() {
    showLoader('Signing you in', null);
    api.verifyOtp(loginMobile, loginCode).then((ok) {
      hideLoader();
      if (!ok) {
        toast('That code did not match. Try again.');
        return;
      }
      hist = [];
      go('home', push: false);
    });
  }

  void openCart() => go('cart');
  void toSearch() {
    q = '';
    go('search');
  }

  void openBrand(String b, {BrandItem? info}) {
    brand = b;
    brandInfo = info;
    btab = 'All';
    go('brand');
  }

  void setBrandTab(String v) {
    btab = v;
    _render();
  }

  void openDrawer() {
    drawerOpen = true;
    notifyListeners();
  }

  void closeDrawer() {
    drawerOpen = false;
    notifyListeners();
  }

  /// A side-menu item.
  void menuGo(String m) {
    drawerOpen = false;
    if (m == 'signout') {
      signOut();
      return;
    }
    hist = ['home'];
    if (m == 'orders' || m == 'account') {
      hist = [];
      go(m, push: false);
      return;
    }
    go(m, push: false);
  }

  void toParcel() {
    resetOrder();
    rxMode = false;
    via = 'parcel';
    go('lenstype');
  }

  void toStock() {
    resetOrder();
    rxMode = false;
    via = 'bulk';
    q = '';
    stype = null;
    go('stocktype');
  }

  void pickStockType(String v) {
    stype = v;
    q = '';
    go('stockpick');
  }

  void switchStockType(String v) {
    stype = v;
    refresh();
  }

  void stockSearch() {
    stype = null;
    q = '';
    go('stockpick');
  }

  void shopTab() {
    hist = [];
    go('shop', push: false);
  }

  void chooseLens(String v) {
    lens = v;
    rxL = null;
    eye = 'R';
    only = null;
    peye = 'P';
    aq = 1;
    optIdx.clear();
    optCoat.clear();
    go('rx');
  }

  void segLens(String v) {
    sound.toggle();
    lens = v;
    aq = 1;
    if (v != LensType.prog) {
      rxL = null;
      eye = 'R';
    }
    optIdx.clear();
    optCoat.clear();
    _render();
  }

  void tapCell(String e, String f) {
    sound.toggle();
    if (e == 'L' && rxL == null) rxL = rx;
    eye = e;
    field = f;
    refresh();
  }

  void leftSameAsRight() {
    rxL = null;
    eye = 'R';
    _render();
  }

  /// "Left eye different ›" on the wheels.
  void leftDifferent() {
    rxL ??= rx;
    eye = 'L';
    field = 'sph';
    refresh();
  }

  void switchEye(String e) => tapCell(e, field);

  /// A scroll wheel settled on a value.
  void setField(String f, double v) {
    final t = padTarget;
    if ((t.field(f) - v).abs() < 1e-6) return;
    padTarget = t.withField(f, v);
    refresh();
  }

  /// The Type sheet's Done.
  void applyTyped(Map<String, double> values, Map<String, int> signs) {
    var t = padTarget;
    values.forEach((c, v0) {
      var v = v0;
      if (c == 'sph' || c == 'cyl') {
        v = signs[c]! * v.abs();
        pickSign = signs[c]!.toDouble();
      }
      t = switch (c) {
        'axis' => t.copyWith(axis: nearestAx(v.round().clamp(1, 180), lens)),
        'sph' => t.copyWith(sph: snapTo(v, 0.25, -20, 10)),
        'cyl' => t.copyWith(cyl: snapTo(v, 0.25, -6, 6)),
        _ => t.copyWith(add: snapTo(v.abs(), 0.25, 0.75, 4)),
      };
    });
    padTarget = t;
    fitLock();
    qtyFocusReq++; // 5 Nov: after Done in the Type sheet the quantity box takes the focus
    refresh();
  }

  /// Bumped when the quantity box on the power screen should take the keyboard focus.
  int qtyFocusReq = 0;

  /// Continue on the power screen: straight to the lenses for this power (from /customer/catalog).
  void rxContinue() {
    optIdx.clear();
    optCoat.clear();
    go('results');
  }

  void toggleIdx(String v) {
    sound.toggle();
    optIdx.contains(v) ? optIdx.remove(v) : optIdx.add(v);
    refresh();
  }

  void toggleCoat(String v) {
    sound.toggle();
    optCoat.contains(v) ? optCoat.remove(v) : optCoat.add(v);
    refresh();
  }

  void toResults() => showLoader('Finding lenses', 650, () => go('results'));

  void toOptions() {
    if (hist.isNotEmpty && hist.last == 'options') {
      back();
    } else {
      go('options');
    }
  }

  void clearFilters() {
    optIdx.clear();
    optCoat.clear();
    only = null;
    _render();
  }

  void openMatch(int mi) {
    prod = ProdView(mi: mi, n: 1);
    go('product');
  }

  void openProduct(int pid) {
    prod = ProdView(pid: pid);
    go('product');
  }

  void prodQty(int d) {
    final m = matches[prod!.mi!];
    prod!.n = qStepN(qKind(m.p.ptype, peye), prod!.n, d);
    refresh();
  }

  /// A typed quantity (pairs, or lenses for one eye), rounded to what can be ordered.
  double _roundQty(String k, double v) {
    final st = k == 'H' ? 0.5 : 1.0;
    return toFixedNum(math.max(qMin(k), jsRound(v / st) * st));
  }

  void setAq(double v) {
    aq = _roundQty(qKind(lens, peye), v);
    refresh();
  }

  void setProdN(double v) {
    final m = prod?.mi != null ? matches[prod!.mi!] : null;
    if (m == null) return;
    prod!.n = _roundQty(qKind(m.p.ptype, peye), v);
    refresh();
  }

  void aqStep(int d) {
    aq = qStepN(qKind(lens, peye), aq, d);
    refresh();
  }

  void setPeye(String v) {
    peye = v;
    if (v != 'P') {
      rxL = null;
      eye = 'R';
    }
    aq = 1;
    refresh();
  }

  void quickAdd() {
    final x = fxMatch(rxModeInfo(lens).m);
    if (x == null || x.mto || needCyl) return;
    final k = qKind(lens, peye);
    final t = toLR(k, aq);
    _pushLine(x, t.r, t.l);
    sound.add();
    final txt = x.uL != null ? 'R ${powerTxt(x.uR, lens)} · L ${powerTxt(x.uL!, lens)}' : powerTxt(x.uR, lens);
    final word = qWord(k, aq, unit: unit);
    aq = 1;
    refresh();
    toast('Added $txt · $word');
  }

  void otherLenses() {
    only = null;
    optIdx.clear();
    optCoat.clear();
    final m = rxModeInfo(lens).m;
    if (m.isEmpty) {
      go('results');
      return;
    }
    go('options');
  }

  void toggleWish(int id) {
    final on = !wish.contains(id);
    sound.heart(on);
    if (on) {
      wish.add(id);
    } else {
      wish.remove(id);
    }
    refresh();
    toast(on ? 'Saved to favorites' : 'Removed from favorites');
  }

  /// Hearts of API lenses tapped in this session, by API `_id`: true saved, false removed. They
  /// win over what the server last said (the list's `is_wishlisted`, GET /customer/wishlist), so a
  /// heart changes at once and stays right while those are fetched again.
  final Map<String, bool> wishApi = {};

  /// Sets the heart of the API lens [id] at the tap (with its sound), before the server answers;
  /// [unsetWishApi] puts back what it was when the call fails.
  void setWishApi(String id, bool on) {
    sound.heart(on);
    wishApi[id] = on;
    refresh();
  }

  void unsetWishApi(String id, bool? before) {
    if (before == null) {
      wishApi.remove(id);
    } else {
      wishApi[id] = before;
    }
    refresh();
  }

  /// The heart beside a range.
  void toggleWishRange(int pid, int li) {
    final k = '$pid:$li', r = rg(product(pid).lines[li].range);
    final on = !wishR.contains(k);
    sound.heart(on);
    if (on) {
      wishR.add(k);
    } else {
      wishR.remove(k);
    }
    refresh();
    toast(on ? 'Range $r saved to favorites' : 'Range $r removed from favorites');
  }

  /// The heart beside a power (when the side menu's button beside each power is Favorite).
  void togglePowerFav(String code) {
    final i = qrInfo(code);
    if (i == null) return;
    final on = !wishP.contains(code);
    sound.heart(on);
    if (on) {
      wishP.insert(0, code);
    } else {
      wishP.remove(code);
    }
    store.setString('asl.wishp', jsonEncode(wishP));
    refresh();
    toast('${on ? 'Saved to' : 'Removed from'} favorites: ${i.pw.join(' · ')}');
  }

  /// Saved ranges that still point at a lens and range the app knows (catalog or API), as (pid, li).
  /// Favorites lists these, and Home's heart counts them.
  List<(int, int)> get favRanges {
    final out = <(int, int)>[];
    for (final k in wishR) {
      final parts = k.split(':');
      if (parts.length != 2) continue;
      final pid = int.tryParse(parts[0]), li = int.tryParse(parts[1]);
      if (pid == null || li == null) continue;
      final known = logic.extraProducts.containsKey(pid) || (pid >= 1 && pid <= catalog.length);
      if (known && li >= 0 && li < product(pid).lines.length) out.add((pid, li));
    }
    return out;
  }

  /// Saved powers whose codes still read. Favorites lists these, and Home's heart counts them.
  List<QrInfo> get favPowers => [
        for (final code in wishP)
          if (qrInfo(code) != null) qrInfo(code)!,
      ];

  /// `favSub()`: what Favorites holds, for the account page and the side menu.
  String get favSub => favSubFor(wish.length);

  /// Dynamic Favorites summary using the live API lens count alongside saved ranges and powers,
  /// matching Home's heart and the Favorites screen.
  String favSubFor(int lenses) {
    final r = favRanges.length, w = favPowers.length;
    final t = [
      if (lenses > 0) '$lenses lens${lenses == 1 ? '' : 'es'}',
      if (r > 0) '$r range${r == 1 ? '' : 's'}',
      if (w > 0) '$w power${w == 1 ? '' : 's'}',
    ].join(' · ');
    return t.isEmpty ? 'Nothing saved yet' : t;
  }

  void toggleBrandCard(int pid) {
    bopen.contains(pid) ? bopen.remove(pid) : bopen.add(pid);
    refresh();
  }

  void addToCart() {
    final m = matches[prod!.mi!];
    final k = qKind(m.p.ptype, peye);
    final t = toLR(k, prod!.n);
    _pushLine(m, t.r, t.l);
    sound.add();
    if (prod!.scan) {
      final n = prod!.n;
      hist = ['home'];
      screen = 'scan';
      _render();
      toast('Added ${qWord(k, n, unit: unit)}. Scan the next envelope, or check out.');
      return;
    }
    only = m.p.id;
    // 3 Nov: the range stays chosen, so the next power can be set on the wheels or the power chart
    final keepR = !m.mto && m.li == m.liL;
    lockR = keepR ? (pid: m.p.id, li: m.li) : null;
    pview = 'wheel';
    aq = 1;
    hist = ['shop', 'lenstype'];
    screen = 'rx';
    _render();
    toast(keepR ? 'Added to cart. Next power in this range: wheels or the power chart.' : 'Added to cart. Dial the next power for this lens, or check out.');
  }

  /// A lens tapped in the parcel product list, once POST /customer/order/add-to-cart has taken it:
  /// the power and quantity from the power screen go into the cart, and the power screen opens
  /// again for the next power in this lens.
  void addListMatch(Match m) {
    final k = qKind(m.p.ptype, peye);
    final t = toLR(k, aq);
    _pushLine(m, t.r, t.l);
    sound.add();
    final word = qWord(k, aq, unit: unit);
    only = m.p.id;
    lockR = null;
    pview = 'wheel';
    aq = 1;
    hist = ['shop', 'lenstype'];
    screen = 'rx';
    _render();
    toast('Added $word to the cart. Dial the next power for this lens, or check out.');
  }

  /// Sold-out power on the product page: Pre-order.
  void addPreFromProduct() {
    final m = matches[prod!.mi!];
    final k = qKind(m.p.ptype, peye);
    final t = toLR(k, prod!.n);
    _pushPre(m, t.r, t.l, k);
    sound.add();
    final n = prod!.n;
    prod!.n = 1;
    refresh();
    toast('Pre-ordered ${qWord(k, n, unit: unit)}. See Pre-orders in the menu.');
  }

  /// Sold-out power on the power screen: Pre-order.
  void preAdd() {
    final x = fxMatch(rxModeInfo(lens).m);
    if (x == null) return;
    final k = qKind(lens, peye);
    final t = toLR(k, aq);
    _pushPre(x, t.r, t.l, k);
    sound.add();
    final txt = x.uL != null ? 'R ${powerTxt(x.uR, lens)} · L ${powerTxt(x.uL!, lens)}' : powerTxt(x.uR, lens);
    final word = qWord(k, aq, unit: unit);
    aq = 1;
    refresh();
    toast('Pre-ordered $txt · $word. See Pre-orders in the menu.');
  }

  void _pushPre(Match m, double qR, double qL, String eye) {
    pre.add(PreOrder(pid: m.p.id, li: m.li, rx: m.uR, rxL: m.uL, qR: qR, qL: qL, qty: (qR + qL) / 2, eye: eye, eta: logic.powStock(m).eta ?? ''));
  }

  void removePre(int i) {
    sound.remove();
    pre.removeAt(i);
    refresh();
    toast('Pre-order cancelled');
  }

  /// `preTxt(x)`: a pre-order in words.
  String preTxt(PreOrder x) {
    final p = product(x.pid);
    if (x.kind != 'power') return '${rg(p.lines[x.li].range)} · ${jsNum(x.qty)} pairs';
    final pw = x.rxL != null ? 'R ${powerTxt(x.rx!, p.ptype)} · L ${powerTxt(x.rxL!, p.ptype)}' : powerTxt(x.rx!, p.ptype);
    final q = x.qR != 0 && x.qL == 0
        ? '${nfmt(x.qR)} right${x.qR == 1 ? '' : ' lenses'}'
        : x.qR == 0 && x.qL != 0
            ? '${nfmt(x.qL)} left${x.qL == 1 ? '' : ' lenses'}'
            : qWord('P', x.qty);
    return '$pw · ${rg(p.lines[x.li].range)} · $q';
  }

  /// N/A power: one step (0.25) on the sphere or the cylinder in the same range.
  void naAlt(Rx alt, {required bool fromProduct}) {
    if (fromProduct) {
      final m = matches[prod!.mi!];
      rx = m.uR.copyWith(sph: alt.sph, cyl: alt.cyl);
      lens = m.p.ptype;
      only = m.p.id;
      go('rx');
      return;
    }
    rx = rx.copyWith(sph: alt.sph, cyl: alt.cyl);
    refresh();
  }

  /// N/A power: the same power in other brands.
  void naOther() {
    if (prod != null && prod!.mi != null && screen == 'product') {
      final m = matches[prod!.mi!];
      rx = m.uR;
      lens = m.p.ptype;
    }
    otherLenses();
  }

  /// A range of a lens: Parcel order inside it (wheels or the power chart).
  /// 6 Nov: no Parcel / Bulk question; the line gets Order as: Parcel / Bulk in the cart.
  void parcelInRange(int pid, int li) {
    final p = product(pid);
    resetOrder();
    via = 'free';
    lens = p.ptype;
    only = p.id;
    lockR = (pid: p.id, li: li);
    field = 'sph';
    pview = 'wheel';
    go('rx');
  }

  /// A range of a lens: Bulk order on its power grid.
  void bulkInRange(int pid, int li) {
    resetOrder();
    bulk = BulkState(pid: pid, li: li);
    go('grid');
  }

  void unlockRange() {
    lockR = null;
    byPow = true;
    pcLi = null;
    refresh();
    toast('Scroll any range of this lens.');
  }

  void clearLens() {
    only = null;
    lockR = null;
    refresh();
    toast('Lens removed. Set the power and tap Continue to see every lens.');
  }

  /// Order by power (5 Nov): the wheels for this lens across all its ranges; the app finds the range.
  void productParcel(int pid) {
    final p = product(pid);
    resetOrder();
    via = 'free';
    byPow = true;
    lens = p.ptype;
    only = p.id;
    lockR = null;
    pview = 'wheel';
    go('rx');
  }

  /// `rjump`: a range in the range strip was tapped: the wheels move to the nearest power inside it.
  void rangeJump(int li) {
    final p = product(only!);
    final l = lockInfo;
    if (l != null && l.li != null) {
      lockR = (pid: p.id, li: li);
      fitLock();
    } else {
      final keep = lockR;
      lockR = (pid: p.id, li: li);
      fitLock();
      lockR = keep;
    }
    refresh();
    toast('Range ${rg(p.lines[li].range)}');
  }

  /// `stripOn(p)`: the range of the range strip that is highlighted.
  int stripOn(Product p, [Rx? t]) {
    final l = lockInfo;
    if (l != null && l.li != null) return l.li!;
    return logic.exactLine(p, t ?? padTarget);
  }

  void productStock(int pid) {
    resetOrder();
    bulk = BulkState(pid: pid);
    go('stockrange');
  }

  void addRxRequest() {
    cart.add(CartLine(kind: 'rxreq', lt: lens, qR: 1, qL: 1, qty: 1, price: 0, rx: rx, rxL: rxL, stock: 'rx'));
    sound.add();
    go('cart');
  }

  void removeLine(int i) {
    sound.remove();
    cart.removeAt(i);
    refresh();
  }

  void clearCart() {
    sound.remove();
    cart.clear();
    _render();
  }

  void takeAvailable(int i) {
    sound.tick('major');
    if (!logic.capLine(cart[i])) cart.removeAt(i);
    _render();
    toast('Set to what is available');
  }

  /// Pencil on a bulk line: reopen its grid (the line goes back into the same order).
  void editGridLine(int i) {
    final c = cart.removeAt(i);
    via = c.free ? 'free' : 'bulk';
    bulk = BulkState(pid: c.pid, li: c.li, grid: Map.of(c.grid), eye: c.eye, grp: c.grp);
    go('grid');
  }

  /// Save from the Change quantity sheet.
  void setLineQty(int i, String k, double n) {
    applyLineQty(cart[i], k, n);
    _render();
  }

  static void applyLineQty(CartLine c, String k, double n) {
    final per = c.price * c.qty / ((c.qR + c.qL) == 0 ? 1 : (c.qR + c.qL));
    final t = toLR(k, n);
    c.qR = t.r;
    c.qL = t.l;
    c.qty = (t.r + t.l) / 2;
    c.price = per * 2;
  }

  /// 3 Nov: Add more goes to Shop (Shop by brand, parcel, bulk, RX, Shop by range).
  void addMore() {
    resetOrder();
    hist = [];
    go('shop', push: false);
  }

  void toCheckout([String? g]) {
    coGroup = g;
    go('checkout');
  }

  void place() {
    final as = persona;
    final label = as == 'owner'
        ? 'Placing your order'
        : as == 'staff'
            ? 'Saving to the shop cart'
            : 'Sending to your distributor';
    showLoader(label, null);
    final g = checkoutGroup;
    final lines = cart.where((c) => c.group == g).toList();
    api.placeOrder(OrderDraft(lines: lines, remark: remark, persona: as, group: g)).then((placed) {
      hideLoader();
      _finish(as, number: placed.number, until: placed.changeableUntil);
    });
  }

  /// The owner's order, once POST /customer/order/checkout has placed it: the checked-out group
  /// leaves the cart and Order placed opens. [number] is the server's order number ('—' when none came).
  /// [total] is the order's amount with GST and charges. [request]: it went to Vishal or the distributor as a
  /// request, so there is no order yet.
  void finishPlaced({String? number, String? id, num? total, bool request = false}) {
    _finish(request ? (checkoutAs == 'send_to_distributor' ? 'sub' : 'vishal') : 'owner', number: number ?? '—', total: total, sent: true);
    lastOrder?.id = id;
    remark = ''; // the note was for this order only
  }

  /// When POST /customer/order/checkout places no order and moves group [g] to `saved_for_later`:
  /// mirror that move in the local cart and return to the Cart screen.
  void moveGroupToSaved(String g) {
    final mine = cart.where((c) => c.group == g).toList();
    if (mine.isNotEmpty) {
      cart.removeWhere((c) => c.group == g);
      saved.insertAll(0, mine);
    }
    coGroup = null;
    cexp.clear();
    hist = ['home'];
    go('cart', push: false);
  }

  /// `finish()`: only the group being checked out is placed; the other group stays in the cart.
  void _finish(String sentAs, {String? number, DateTime? until, num? total, bool sent = false}) {
    final g = checkoutGroup;
    final rest = cart.where((c) => c.group != g).toList();
    final mine = cart.where((c) => c.group == g).toList();
    dropped = sentAs == 'owner' ? logic.capCart(mine) : 0;
    final t = groupTotals(mine);
    lastOrder = LastOrder(
      n: t.n,
      v: total != null && total > 0 ? total.toDouble() : t.v,
      cart: mine.map((c) => c.copy()).toList(),
      until: until ?? orderChangeUntil(DateTime.now()), // 5 pm today
      as: sentAs,
      number: number ?? content.nextOrderNumber,
      group: g,
    );
    cart
      ..clear()
      ..addAll(sent || sentAs == 'owner' ? rest : [...mine, ...rest]);
    coGroup = null;
    cexp.clear();
    hist = [];
    go('placed', push: false);
  }

  void goHome() {
    hist = [];
    go('home', push: false);
  }

  void goOrders() {
    hist = [];
    go('orders', push: false);
  }

  void changeOrder() {
    final lo = lastOrder;
    if (lo == null) return; // the 5 pm limit was checked before the order was opened on the server
    final others = List.of(cart);
    cart
      ..clear()
      ..addAll(lo.cart.map((c) => c.copy()))
      ..addAll(others);
    lo.cancelled = true;
    hist = [];
    go('cart', push: false);
    toast('Order reopened: change it and place it again');
  }

  void cancelOrder() {
    final lo = lastOrder;
    if (lo == null) return;
    sound.cancel();
    lo.cancelled = true;
    unawaited(api.cancelOrder(lo.number));
    hist = [];
    go('orders', push: false);
    toast('Order ${lo.number} cancelled');
  }

  void reorder(int i) {
    final o = data.pastOrders[i];
    resetOrder();
    cart.clear();
    sound.add();
    if (o.kind == 'grid') {
      bulk = BulkState(pid: o.pid, li: o.li ?? 0, grid: logic.fillPast(o.seed!, o.pid!, o.li ?? 0));
      _pushGrid();
    } else {
      lens = product(o.lines[0].$1).ptype;
      for (final ln in o.lines) {
        final p = product(ln.$1);
        rx = ln.$2;
        rxL = null;
        final m = logic.matchProducts(p.ptype, rx, null).where((x) => x.p.id == p.id).firstOrNull;
        if (m != null) _pushLine(m, 1, 1);
      }
    }
    hist = ['orders'];
    go('cart', push: false);
    toast('Copied ${o.id} into the cart');
  }

  void signOut() {
    try {
      if (Hive.isBoxOpen('userdata')) {
        Hive.box('userdata').delete('token');
      }
    } catch (_) {}
    store.setString('asl.token', '');
    // nothing of this customer stays for the next one who signs in on this phone
    try {
      if (Hive.isBoxOpen('userdata')) Hive.box('userdata').delete('isSubCustomer');
    } catch (_) {}
    cart.clear();
    saved.clear();
    pre.clear();
    cexp.clear();
    _busy.clear();
    adding = false;
    coGroup = null;
    cview = 'all';
    remark = '';
    lastOrder = null;
    wishApi.clear();
    resetOrder();
    bulk = BulkState();
    prod = null;
    matches = [];
    logic.extraProducts.clear(); // their prices are this customer's
    stock.clearPowers();
    _apiPidByKey.clear();
    apiCustomer = null;
    apiAllowOrder = null;
    apiAllowCart = null;
    apiShowQuantity = null;
    apiHidePrice = null;
    apiCheckoutAs = null;
    persona = 'owner';
    loginMobile = '';
    loginCode = '';
    loginOtpSent = false;
    welcomeI = (welcomeI + 1) % data.welcome.length;
    hist = [];
    go('welcome', push: false);
  }

  void pickProduct(int pid) {
    bulk = BulkState(pid: pid);
    go('stockrange');
  }

  void pickRange(int li) {
    bulkTo(li);
    go('grid');
  }

  void rangeTab(int li) {
    bulkTo(li);
    refresh();
  }

  /// `bulkTo(li)`: open another range of the product, keeping what was typed in each range.
  void bulkTo(int li) {
    bulk.grids[bulk.li] = bulk.grid;
    bulk.li = li;
    bulk.grid = bulk.grids[li] ?? {};
    bulk.grids[li] = bulk.grid;
    bulk.sel = null;
  }

  /// `bulkAll()`: every range with quantities, in range order.
  List<(int, Map<String, double>)> get bulkAll {
    final g = Map.of(bulk.grids)..[bulk.li] = bulk.grid;
    final keys = g.keys.toList()..sort();
    return [
      for (final li in keys)
        if (g[li]!.values.any((q) => q > 0)) (li, g[li]!),
    ];
  }

  static double bulkTot(Map<String, double>? g) => (g ?? const {}).values.fold<double>(0, (a, b) => a + b);

  // grid typing: the keyboard stays open, so only the footer and the cell change
  void gridSelect(String k) {
    bulk.sel = k;
    notifyListeners();
  }

  /// `gEye()`: 'H' (single vision / KT, pairs or pieces), or 'P' / 'R' / 'L' for a progressive grid.
  String get gEye {
    final p = bulk.pid != null ? product(bulk.pid!) : null;
    return p != null && p.ptype == LensType.prog ? bulk.eye : 'H';
  }

  /// Typed number in a grid box (pieces in pieces mode), stored as pairs (lenses for one eye).
  void gridType(String k, double typed) {
    final n = typed / (gEye == 'H' ? uMul('H', unit) : 1);
    if (n > 0) {
      bulk.grid[k] = n;
    } else {
      bulk.grid.remove(k);
    }
    notifyListeners();
  }

  void gridRemove(String k) {
    sound.remove();
    bulk.grid.remove(k);
    refresh();
  }

  void gridClear() {
    sound.remove();
    bulk.grid = {};
    refresh();
  }

  /// Progressive grid: Pair / Right eye only / Left eye only. Changing it clears the grid.
  void setBulkEye(String v) {
    if (bulk.eye == v) return;
    sound.toggle();
    final had = bulkAll.isNotEmpty;
    bulk.eye = v;
    bulk.grid = {};
    bulk.grids = {};
    bulk.sel = null;
    refresh();
    if (had) toast('Grid cleared: quantities now count ${v == 'P' ? 'pairs' : 'pieces for the ${v == 'R' ? 'right' : 'left'} eye'}');
  }

  void setUnit(String v) {
    if (unit == v) return;
    sound.toggle();
    unit = v;
    store.setString('asl.unit', v);
    refresh();
  }

  /// `pushGrid()` (5 Nov): every range with quantities becomes its own cart line.
  void _pushGrid() {
    final cur = bulk.li;
    final all = bulkAll;
    var pre = 0;
    if (all.isEmpty) {
      bulk.grid = {};
      bulk.grids = {};
      bulk.sel = null;
      return;
    }
    for (final (li, g) in all) {
      bulk.li = li;
      bulk.grid = g;
      _pushGridOne();
      pre += bulkPre;
    }
    bulkPre = pre;
    bulk.li = cur;
    bulk.grid = {};
    bulk.grids = {};
    bulk.sel = null;
  }

  /// `pushGridOne()`: sold-out boxes become pre-orders, the rest one cart line.
  void _pushGridOne() {
    final p = product(bulk.pid!);
    final eye0 = p.ptype == LensType.prog ? bulk.eye : 'P';
    final g = <String, double>{};
    var np = 0;
    bulk.grid.forEach((k, q) {
      // an API lens goes to the server's cart sold out too; there it moves to Saved for later
      if (p.apiId == null && stock.cellStock(p, bulk.li, k).state == 'zero') {
        final lr = eye0 == 'R'
            ? (r: q, l: 0.0)
            : eye0 == 'L'
                ? (r: 0.0, l: q)
                : (r: q, l: q);
        _pushPre(Match(p: p, li: bulk.li, liL: bulk.li, uR: logic.cellPower(p, k)), lr.r, lr.l, eye0);
        np++;
      } else {
        g[k] = q;
      }
    });
    bulkPre = np;
    final line = g.isEmpty ? null : logic.makeGridLine(bulk.pid!, bulk.li, g, eye: eye0);
    if (line != null) {
      cart.add(
        line
          ..grp = bulk.grp ?? (via == 'parcel' ? 'parcel' : 'bulk')
          ..free = via == 'free',
      );
    }
    bulk.grid = {};
    bulk.sel = null;
  }

  void addGrid() {
    if (bulkAll.isEmpty) return;
    sound.add();
    _pushGrid();
    final np = bulkPre;
    go('cart');
    if (np > 0) toast('$np sold-out power${np == 1 ? ' was' : 's were'} pre-ordered. See Pre-orders in the menu.');
  }

  void setQuery(String v) {
    q = v;
    refresh();
  }

  void trySearch(String v) {
    q = v;
    _render();
  }

  void orderPower(double sph, double cyl) {
    resetOrder();
    lens = LensType.sv;
    rx = Rx(sph: sph, cyl: cyl, axis: 90, add: 2);
    go('rx');
  }

  void setRemark(String v) => remark = v;

  // ---------------- actions (data-x) ----------------

  void setPriceListBrand(String b) {
    plBrand = b;
    refresh();
  }

  void setLang(String v) {
    sound.toggle();
    lang = v;
    _render();
  }

  void toggleStaffSwitch(int i, int j) {
    sound.toggle();
    staffLogins[i].switches[j] = !staffLogins[i].switches[j];
    refresh();
  }

  void placePreOrder(int pid, int li, int qty) {
    sound.add();
    pre.add(PreOrder(kind: 'range', pid: pid, li: li, qty: qty.toDouble()));
    refresh();
    toast('Pre-order placed');
  }

  void toggleSound() {
    sound.enabled = !sound.enabled;
    store.setString('vo_fb', sound.enabled ? '1' : '0');
    if (sound.enabled) sound.tick('major');
    refresh();
  }

  // RX orders
  void toRx() {
    rxL = null;
    eye = 'R';
    only = null;
    rxMode = true;
    rxd = RxDetails();
    go('rxhome');
  }

  void rxType(String v) {
    rxMode = true;
    lens = v;
    rxL = null;
    eye = 'R';
    only = null;
    field = 'sph';
    rxd.pick = null;
    go('rx');
  }

  /// The RX order is sent: [sc] opens and the steps of that order (RX order, power, details) leave the history, so
  /// Back does not open them again.
  void rxDone(String sc) {
    final at = hist.indexOf('rxhome');
    if (at >= 0) hist = hist.sublist(0, at);
    while (hist.isNotEmpty && hist.last == sc) {
      hist.removeLast();
    }
    go(sc, push: false);
  }

  void rxDetailsGo() {
    rxd.pick = null;
    go('rxdetails');
  }

  void rxPick(int v) {
    rxd.pick = v;
    refresh();
  }

  void rxAdd() {
    final d = rxd, m = matches;
    if (d.pick != null && d.pick! >= 0 && d.pick! < m.length) {
      _pushLine(m[d.pick!], 1, 1);
      final c = cart.last;
      c.ref = d.ref;
      c.note = d.note;
    } else {
      cart.add(
        CartLine(
          kind: 'rxreq',
          lt: lens,
          qR: 1,
          qL: 1,
          qty: 1,
          price: 0,
          rx: rx,
          rxL: rxL,
          stock: 'rx',
          ref: d.ref,
          note: d.note,
          pref: [d.idx, d.coat].where((s) => s.isNotEmpty).join(' · '),
        ),
      );
    }
    sound.add();
    rxd = RxDetails();
    go('cart');
  }

  // ---------------- power chart inside a range (29 Oct) ----------------

  void setPview(String v) {
    sound.toggle();
    final was = pview;
    pview = v;
    if (v == 'chart' && was != 'chart') {
      pcLi = null;
      chartLK;
    }
    if (v == 'wheel' && was == 'chart' && lockR != null && pcLi != null && !byPow) {
      lockR = (pid: lockR!.pid, li: pcLi!);
      fitLock();
    }
    refresh();
  }

  /// `chartLK()`: the lens and range the power chart shows. Order by power: any range (tabs); a range chosen on the
  /// product page: that range only.
  ({Product p, int li})? get chartLK {
    final l = lockInfo;
    if (l == null) return null;
    if (!byPow && l.li != null) {
      pcLi = l.li;
      return (p: l.p, li: l.li!);
    }
    pcLi ??= l.li ?? math.max(0, logic.exactLine(l.p, padTarget));
    return (p: l.p, li: pcLi!);
  }

  /// `pctab`: another range tab of the power chart (each range keeps its own quantities).
  void chartTab(int li) {
    if (pcLi != null) pqs[pcLi!] = pq;
    pcLi = li;
    pq = pqs[li] ?? {};
    pcSel = null;
    refresh();
  }

  /// `pqAll()`: every range of the chart with quantities.
  List<(int, Map<String, double>)> get pqAll {
    final lk = chartLK;
    final g = Map.of(pqs);
    if (lk != null) g[lk.li] = pq;
    final keys = g.keys.toList()..sort();
    return [
      for (final li in keys)
        if (g[li]!.values.any((v) => v > 0)) (li, g[li]!),
    ];
  }

  /// The quantity kind on the power screen: 'H' single vision / KT, 'P' / 'R' / 'L' progressive.
  String get pe => lens == LensType.prog ? peye : 'H';

  /// A box of the power chart was focused.
  void chartSelect(String k) {
    pcSel = k;
    notifyListeners();
  }

  /// Typed number in a power chart box (pieces in pieces mode); stored in pairs (lenses for one eye).
  void chartType(String k, double typed, {bool round = false}) {
    final st = pe == 'H' ? 0.5 : 1.0;
    var n = typed / uMul(pe, unit);
    if (round && n > 0) n = toFixedNum(math.max(qMin(pe), jsRound(n / st) * st));
    if (n > 0) {
      pq[k] = n;
    } else {
      pq.remove(k);
    }
    notifyListeners();
  }

  /// Rounds every box of the power chart to what can be ordered (halves, or whole lenses for one eye).
  void roundChart() {
    final st = pe == 'H' ? 0.5 : 1.0;
    for (final (_, q) in pqAll) {
      q.updateAll((_, n) => n > 0 ? toFixedNum(math.max(qMin(pe), jsRound(n / st) * st)) : n);
    }
  }

  ({List<String> ks, double pairs, double value, String pe, int nr}) get pqTotals {
    final lk = chartLK;
    final all = pqAll;
    final ks = <String>[];
    var pairs = 0.0, value = 0.0;
    for (final (li, q) in all) {
      final unitPrice = lk != null ? (logic.pairPrice(lk.p, li, li) ?? 0) : 0;
      q.forEach((k, v) {
        if (!(v > 0)) return;
        ks.add('$li:$k');
        final pr = pairsOf(pe, v);
        pairs += pr;
        value += pr * unitPrice;
      });
    }
    return (ks: ks, pairs: pairs, value: value, pe: pe, nr: all.length);
  }

  /// Add every typed power of the chart: sold-out boxes become pre-orders, the rest cart lines.
  void chartAdd() {
    final lk = chartLK;
    if (lk == null) return;
    final t = pqTotals;
    if (t.ks.isEmpty) return;
    var np = 0;
    for (final (li, q0) in pqAll) {
      q0.forEach((k, q) {
        if (!(q > 0)) return;
        final lr = toLR(t.pe, q);
        final mm = Match(p: lk.p, li: li, liL: li, uR: logic.cellPower(lk.p, k));
        if (lk.p.apiId == null && stock.cellStock(lk.p, li, k).state == 'zero') {
          _pushPre(mm, lr.r, lr.l, t.pe);
          np++;
        } else {
          _pushLine(mm, lr.r, lr.l);
        }
      });
    }
    sound.add();
    final n = t.ks.length - np;
    pq = {};
    pqs = {};
    pcSel = null;
    refresh();
    toast('Added $n power${n == 1 ? '' : 's'} · ${t.pe == 'R' || t.pe == 'L' ? qWord(t.pe, t.pairs * 2) : qWord('P', t.pairs)}');
    if (np > 0) {
      Timer(const Duration(milliseconds: 1600), () => toast('$np sold-out power${np == 1 ? ' was' : 's were'} pre-ordered; the rest went to the cart.'));
    }
  }

  // ---------------- QR codes (29 Oct) ----------------

  /// `qrInfo(code)`: what a VOC1 code holds, in words, or null when it cannot be read.
  QrInfo? qrInfo(String code) {
    final r = logic.parseScan(code);
    if (!r.ok) return null;
    final p = r.p!;
    final eyeTxt = p.ptype != LensType.prog
        ? 'BE · both eyes (same lens for either eye)'
        : r.eye == 'R'
            ? 'Right eye only'
            : r.eye == 'L'
                ? 'Left eye only'
                : 'BE · both eyes';
    final pw = r.rxL != null ? ['R ${powerTxt(r.rx!, p.ptype)}', 'L ${powerTxt(r.rxL!, p.ptype)}'] : [powerTxt(r.rx!, p.ptype)];
    final range = r.liL != r.li ? 'R ${rg(p.lines[r.li].range)} · L ${rg(p.lines[r.liL].range)}' : rg(p.lines[r.li].range);
    return QrInfo(
      code: code,
      p: p,
      eye: r.eye,
      li: r.li,
      eyeTxt: eyeTxt,
      pw: pw,
      range: range,
      name: '${bname(p.brand)} ${coatShort(p)} ${p.index}${p.variant.isNotEmpty ? ' · ${p.variant}' : ''}',
    );
  }

  /// The code of a cart line's power (`cartCode`).
  String cartCode(CartLine c) {
    final p = product(c.pid!);
    final eye = p.ptype == LensType.prog
        ? (c.qR != 0 && c.qL == 0
            ? 'R'
            : c.qR == 0 && c.qL != 0
                ? 'L'
                : 'P')
        : 'P';
    return logic.qrCodeFor(p, c.li, c.rx, eye, liL: c.liL ?? c.li, uL: c.rxL);
  }

  /// The code of a box of the bulk grid (`cellCode`).
  String cellCode(String k) {
    final p = product(bulk.pid!);
    return logic.qrCodeFor(p, bulk.li, logic.cellPower(p, k), gEye == 'H' ? 'P' : gEye);
  }

  /// The code of the power on the product page or the power screen, or null.
  String? productCode() {
    final m = prod?.mi != null && prod!.mi! < matches.length ? matches[prod!.mi!] : null;
    if (m == null || m.mto) return null;
    return logic.qrCodeFor(m.p, m.li, m.uR, m.p.ptype == LensType.prog ? peye : 'P', liL: m.liL, uL: m.uL);
  }

  String? powerScreenCode() {
    final x = fxMatch(rxModeInfo(lens).m);
    if (x == null || x.mto) return null;
    return logic.qrCodeFor(x.p, x.li, x.uR, lens == LensType.prog ? peye : 'P', liL: x.liL, uL: x.uL);
  }

  /// A QR label was shown: keep it in "QR codes you made".
  void rememberQR(String code) {
    if (!myQR.contains(code)) myQR.insert(0, code);
  }

  /// `openScan(code)`: a scanned (or typed) code opens the product page with lens, range and power filled in.
  bool openScan(String code) {
    final r = logic.parseScan(code);
    if (!r.ok) {
      sound.warn();
      toast(r.err!);
      return false;
    }
    final p = r.p!;
    resetOrder();
    lens = p.ptype;
    peye = r.eye;
    rx = r.rx!;
    rxL = r.rxL;
    matches = [Match(p: p, li: r.li, liL: r.liL, uR: r.rx!, uL: r.rxL)];
    prod = ProdView(mi: 0, n: 1, scan: true);
    showLoader('Reading the code', 550, () => go('product'));
    return true;
  }

  /// Adds a scanned API QR [Match] directly to the local cart (after `POST /customer/order/add-to-cart`
  /// succeeds) and navigates straight to the Cart screen so the user can place the order.
  void addScannedMatchToCart(Match m, {required String eye, double qty = 1, String? label}) {
    resetOrder();
    via = 'free';
    lens = m.p.ptype;
    peye = m.p.ptype == LensType.prog ? eye : 'P';
    rx = m.uR;
    rxL = m.uL;
    final k = qKind(m.p.ptype, peye);
    final t = toLR(k, qty);
    final line = logic.makeLine(m, t.r, t.l, asked: m.uR, askedL: m.uL)
      ..grp = 'parcel'
      ..free = true;
    if (label != null && label.trim().isNotEmpty) {
      line.ref = label.trim();
    }
    cart.add(line);
    sound.add();
    hist = ['home'];
    go('cart', push: false);
    toast('Added to cart from QR. Place your order.');
  }

  void openScanScreen() => go('scan');

  // ---------------- side menu › Display (29 Oct) ----------------

  void setDark(bool v) {
    sound.toggle();
    darkN.value = v;
    store.setString('asl.theme', v ? 'dark' : 'light');
    notifyListeners();
  }

  void setQrMake(bool v) {
    if (qrMake == v) return;
    qrMake = v;
    store.setString('asl.qrmake', v ? '1' : '0');
    sound.toggle();
    refresh();
    drawerOpen = true;
    toast(v ? 'Each power you add now has a QR code button' : 'Each power you add now has a heart to save it. Scan QR still works.');
  }

  // ---------------- Shop by range (3 Nov) ----------------

  void toRange() => go('rangetype');

  void pickRangeType(String t, {bool stay = false}) {
    rgType = t;
    if (stay) {
      _render();
    } else {
      go('rangelist');
    }
  }

  void pickRangeCode(int i, {String? code, String? read, String? group}) {
    rgI = i;
    if (code != null) rgCode = code;
    if (read != null) rgRead = read;
    if (group != null) rgGroup = group;
    go('rangeprods');
  }

  // ---------------- cart reminders (3 Nov) ----------------
  // The cart icon shakes gently when there is something in the cart and nothing has been touched for 5 minutes;
  // any touch stops it. When the app goes to the background with a cart, a local notification is scheduled for
  // 10 minutes later and cancelled if the app comes back first (see ReminderService).

  /// Debug menu › Reminders: short times to try the shake (10 s) and the notification (30 s).
  bool fastReminders = false;
  Duration get nudgeAfter => fastReminders ? const Duration(seconds: 10) : const Duration(minutes: 5);
  Duration get remindAfter => fastReminders ? const Duration(seconds: 30) : const Duration(minutes: 10);

  void setFastReminders(bool v) {
    fastReminders = v;
    activity();
    notifyListeners();
  }

  DateTime lastActivity = DateTime.now();
  bool nudge = false;
  Timer? _nudgeT;

  bool get cartWaiting => cart.isNotEmpty && !const ['checkout', 'placed', 'welcome', 'login'].contains(screen);

  /// Any touch, scroll or key in the app.
  void activity() {
    lastActivity = DateTime.now();
    if (nudge) {
      nudge = false;
      notifyListeners();
    }
    _nudgeT?.cancel();
    if (cart.isNotEmpty) _armNudge();
  }

  void _armNudge() {
    _nudgeT?.cancel();
    _nudgeT = Timer(nudgeAfter, () {
      if (cartWaiting) {
        nudge = true;
        notifyListeners();
      }
    });
  }

  /// The text of the cart reminder notification.
  ({String title, String body})? get cartReminder {
    if (cart.isEmpty) return null;
    final n = cart.length, q = cart.fold<double>(0, (a, c) => a + c.qty);
    return (
      title: 'Your cart is waiting',
      body: '$n line${n == 1 ? '' : 's'}${q > 0 ? ' · ${nfmt(q)} pair${q == 1 ? '' : 's'}' : ''} in your cart. Check out when you are ready.',
    );
  }

  /// Opened from the reminder notification.
  void openCartFromReminder() {
    hist = ['home'];
    go('cart', push: false);
  }

  /// A plain message for things the prototype only describes (downloads, sharing, calls).
  void info(String msg) => toast(msg);

  // ---------------- prototype tools (debug menu) ----------------

  void setPersona(String p) {
    persona = p;
    refresh();
  }

  void setStockMode(StockMode m) {
    stock.mode = m;
    refresh();
  }

  /// "Jump to a screen", with the same set-up the prototype did.
  void jump(String sc) {
    if (sc == 'placed') {
      // fbInit only
    }
    if (sc == 'rx') rxMode = false;
    if (sc == 'rxhome' || sc == 'rxdetails') {
      rxMode = true;
      lens = LensType.prog;
    }
    if (sc == 'loading') {
      showLoader('Finding lenses', 3600);
      return;
    }
    if (const ['options', 'results', 'product'].contains(sc) && matches.isEmpty) filtered();
    if (sc == 'product') {
      final i = matches.indexWhere((x) => !x.diff && !x.mto && logic.orderable(x));
      prod = ProdView(mi: i < 0 ? 0 : i, n: 1);
    }
    if ((sc == 'grid' || sc == 'stockrange') && bulk.pid == null) bulk = BulkState(pid: data.meta.repeat);
    if (sc == 'welcome') welcomeI = (welcomeI + 1) % data.welcome.length;
    if ((sc == 'cart' || sc == 'checkout') && cart.isEmpty) {
      final m = logic.matchProducts(LensType.sv, rx, null).where((x) => !x.diff && !x.mto && logic.orderable(x)).firstOrNull;
      if (m != null) _pushLine(m, 2, 2);
    }
    if (sc == 'placed' && lastOrder == null) {
      final m = logic.matchProducts(LensType.sv, rx, null).where((x) => !x.diff && !x.mto && logic.orderable(x)).firstOrNull;
      if (m != null && cart.isEmpty) _pushLine(m, 1, 1);
      _finish('owner');
      return;
    }
    hist = sc == 'welcome' || tabFor(sc) != null ? [] : ['home'];
    go(sc, push: false);
  }

  /// Which tab is lit for a screen (`TABFOR`). Null hides the tab bar.
  /// 'brand' (the brand detail page) is deliberately not listed: it opens as its own page, under no tab.
  static String? tabFor(String sc) => switch (sc) {
        'home' => 'home',
        'shop' || 'brands' || 'stockpick' || 'stocktype' || 'search' || 'wishlist' || 'rxhome' || 'rangetype' || 'rangelist' || 'rangeprods' => 'shop',
        'orders' => 'orders',
        'account' ||
        'preorder' ||
        'certs' ||
        'pricelist' ||
        'ledger' ||
        'transactions' ||
        'invoices' ||
        'salesreport' ||
        'analysis' ||
        'stafflogins' ||
        'weblogin' ||
        'language' ||
        'contact' ||
        'faq' ||
        'about' ||
        'terms' =>
          'account',
        _ => null,
      };

  /// The tab lit right now. A Shop-group screen (a brand, Brands, Search, Favorites, ...) that was opened from Home
  /// or from the Account tab keeps that tab lit instead of jumping to Shop; opening it from the Shop tab keeps Shop lit.
  String? get activeTab {
    final t = tabFor(screen);
    if (t == 'shop' && hist.isNotEmpty) {
      final from = tabFor(hist.first);
      if (from == 'home' || from == 'account') return from;
    }
    return t;
  }

  void tab(String t) {
    hist = [];
    go(t, push: false);
  }

  @override
  void dispose() {
    _nudgeT?.cancel();
    _toastT?.cancel();
    _loaderT?.cancel();
    super.dispose();
  }
}
