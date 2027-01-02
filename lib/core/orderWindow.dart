import 'Data/responseModel/OrderListResModel.dart';

/// An order can be changed or cancelled until 5 pm on the day it was placed.
DateTime orderChangeUntil(DateTime placed) {
  final d = placed.toLocal();
  return DateTime(d.year, d.month, d.day, 17);
}

/// When the order was placed; null when the server did not say.
DateTime? orderPlacedAt(int? createdAt) =>
    createdAt == null || createdAt <= 0 ? null : DateTime.fromMillisecondsSinceEpoch(createdAt < 1000000000000 ? createdAt * 1000 : createdAt).toLocal();

const Set<String> _openStatuses = {
  'PLACED',
  'RECEIVED',
  'AWAITING_STOCK',
  'AVAILABILITY_CHECKED',
  'CONFIRMED',
  'PICKING',
};

/// Change order and Cancel order show only while this is true: before 5 pm on the order's day and before it is
/// packed. When the server itself says the order cannot be changed any more (`can_change`), that counts too.
bool canChangeOrder(ListElement o, {DateTime? now}) {
  if (o.isDeleted == true || o.canChange == false) return false;
  if (!_openStatuses.contains((o.status ?? '').trim().toUpperCase().replaceAll(' ', '_'))) return false;
  final placed = orderPlacedAt(o.createdAt);
  return placed != null && (now ?? DateTime.now()).isBefore(orderChangeUntil(placed));
}

/// The word for where an order is, as the website has it: the server's own label ("Accepted"), and for a cancelled
/// order its cancel label. Null when the server sent none.
String? orderStatusLabel({String? status, String? stepLabel, String? cancelLabel}) {
  final cancel = cancelLabel?.trim() ?? '', step = stepLabel?.trim() ?? '';
  if (cancel.isNotEmpty) return cancel;
  final st = (status ?? '').trim().toUpperCase();
  if (st == 'CANCELLED' || st == 'CANCELED' || st == 'REJECTED') return 'Cancelled';
  return step.isEmpty ? null : step;
}

/// The courier's receipt photo of an order; null while the server has none.
String? trackingPhotoOf(ListElement o) {
  final url = o.receiptImageUrl?.trim() ?? '';
  return url.isEmpty || url.toLowerCase() == 'null' ? null : url;
}

/// One line of an order in the Change order box. Its quantity can only go down; 0 removes it.
class OrderLineEdit {
  final Item item;

  /// 'pair' or 'piece', as it was ordered.
  final String unit;
  final double original;
  double qty;

  OrderLineEdit._(this.item, this.unit, this.original) : qty = original;

  factory OrderLineEdit.of(Item x) {
    final unit = (x.unit ?? '').toLowerCase() == 'piece' ? 'piece' : 'pair';
    final asked = (x.exactRequestedQuantity ?? 0).toDouble(); // counted in lenses
    final own = x.exactUnitQuantity?.toDouble();
    final pairPrice = unit == 'pair' && (x.unitRate ?? 0) > (x.unitPrice ?? 0) && (x.unitPrice ?? 0) > 0;
    return OrderLineEdit._(x, unit, own ?? (pairPrice ? asked / 2 : asked));
  }

  double get step => unit == 'piece' ? 1 : .5;
  bool get changed => qty != original;
  void less() => qty = (qty - step).clamp(0, original).toDouble();
  void more() => qty = (qty + step).clamp(0, original).toDouble();

  Map<String, dynamic> toJson() {
    final cyl = item.cyl ?? 0;
    final add = item.add is num ? item.add as num : num.tryParse('${item.add ?? ''}') ?? 0;
    final id = item.id ?? '';
    return {
      if (id.isNotEmpty) ...{'_id': id, 'item_id': id},
      'product_id': item.productId?.id ?? '',
      'sph': item.sph ?? 0,
      'cyl': cyl,
      if (item.axis != null && cyl != 0) 'axis': item.axis,
      if (add != 0) 'add': add,
      'unit': unit,
      'quantity': qty == qty.roundToDouble() ? qty.toInt() : qty,
    };
  }
}
