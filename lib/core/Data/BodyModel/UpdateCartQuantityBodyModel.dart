/// POST /customer/order/update-cart-quantity: the new quantity of a power that is already in the cart.
/// The server finds the item by its lens and power; [axis] and [add] are null when the item has none.
class UpdateCartQuantityBodyModel {
  final String productId;
  final double sph;
  final double? cyl;
  final int? axis;
  final double? add;
  final num quantity;

  /// 'pair' or 'piece', as the item was added.
  final String unit;

  const UpdateCartQuantityBodyModel({
    required this.productId,
    required this.sph,
    this.cyl,
    this.axis,
    this.add,
    required this.quantity,
    required this.unit,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'sph': sph,
        'cyl': cyl,
        'axis': axis,
        'add': add,
        'quantity': quantity,
        'unit': unit,
      };
}
