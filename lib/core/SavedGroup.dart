import 'Data/responseModel/getSaveletterResModel.dart';
import 'js_compat.dart';

/// One card of Saved for later. A bulk order is one line in the cart, but the server saves each of its powers as an
/// item of its own: here they are one line again. A parcel item stays alone, as in the cart.
class SavedGroup {
  final List<ListElement> items;
  SavedGroup(this.items);

  ListElement get first => items.first;
  bool get isBulk => (first.orderType ?? '').toLowerCase() == 'bulk';

  /// The ids that Move to cart and Remove have to send, one per power.
  List<String> get ids => [
        for (final x in items)
          if ((x.id ?? '').isNotEmpty) x.id!
      ];

  static bool _pairs(ListElement x) => (x.qtyUnit ?? x.unit ?? 'pair').trim().toLowerCase().startsWith('pair');
  static String _n(double v) => jsNum(double.parse(v.toStringAsFixed(2)));

  static String power(ListElement x) => x.power?.trim().isNotEmpty == true ? x.power!.trim() : (x.rangeLabel ?? '');
  static String qty(ListElement x) => x.qty == null ? '' : '${_n(x.qty!)} ${x.qtyUnit ?? x.unit ?? ''}'.trim();

  /// The quantity of all powers: "4 pairs".
  String get total {
    if (items.every((x) => !_pairs(x))) {
      final n = items.fold<double>(0, (a, x) => a + (x.qty ?? 0));
      return '${_n(n)} piece${n == 1 ? '' : 's'}';
    }
    final n = items.fold<double>(0, (a, x) => a + (x.qty ?? 0) / (_pairs(x) ? 1 : 2));
    return '${_n(n)} pair${n == 1 ? '' : 's'}';
  }

  /// The saved items as the cart had them: bulk powers of one lens (and one eye) together.
  static List<SavedGroup> of(List<ListElement> items) {
    final out = <SavedGroup>[];
    final bulk = <String, SavedGroup>{};
    for (final x in items) {
      final pid = x.productId ?? '';
      if ((x.orderType ?? '').toLowerCase() != 'bulk' || pid.isEmpty) {
        out.add(SavedGroup([x]));
        continue;
      }
      final e = '${x.eye ?? ''}'.toUpperCase();
      final key = '$pid|${e == 'R' || e == 'L' ? e : 'P'}';
      final had = bulk[key];
      if (had != null) {
        had.items.add(x);
      } else {
        out.add(bulk[key] = SavedGroup([x]));
      }
    }
    return out;
  }
}
