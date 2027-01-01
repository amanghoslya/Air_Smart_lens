import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';

/// One eye's power as the power screen sends it. Axis 0 means no axis (single vision, or
/// no cylinder) and ADD 0 means no ADD: both go to the server as null.
typedef CartPowerEye = ({double sph, double cyl, int axis, double add});

/// What the parcel power screen held when Continue was tapped: the power (the left eye only
/// when it differs from the right) and the quantity box, counted in [unit] ('pair' or 'piece').
typedef CartPowerDraft = ({
  String appLensType,
  CartPowerEye right,
  CartPowerEye? left,
  num quantity,
  String unit,
  String? oneEye, // 'R' or 'L' when lenses for one eye only are ordered
});

/// Saved by Continue on the parcel power screen; sent with the lens tapped in the product list.
final cartDraftProvider = StateProvider<CartPowerDraft?>((ref) => null);

class AddToCartException implements Exception {
  final String message;
  const AddToCartException(this.message);
  @override
  String toString() => message;
}

/// A short message for a failed add-to-cart, for a toast.
String addToCartErrorText(Object e) {
  if (e is AddToCartException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return 'Could not add this lens to the cart. Try again.';
}

/// POST /customer/order/add-to-cart for one or more pre-built [items].
/// Throws [AddToCartException] when the server answers with `error: true`.
Future<void> postCartItems(
  AuthService service, {
  required List<AddToCartBodyItem> items,
  String unit = 'pair',
  String orderType = 'parcel',
}) async {
  final res = await service.addToCart(items: items, unit: unit, orderType: orderType);
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw AddToCartException(m.isNotEmpty ? m : 'Could not add this lens to the cart.');
  }
}

/// POST /customer/order/add-to-cart for one lens with the saved power.
///
/// Same power in both eyes: one item, counted in the draft's unit. Different powers (progressive,
/// pair): one item per eye, each that many pieces, since every eye gets one lens per pair.
/// Throws [AddToCartException] when the server answers with `error: true`.
Future<void> postCartDraft(AuthService service, {required String productId, required CartPowerDraft d, String orderType = 'parcel'}) async {
  AddToCartBodyItem item(CartPowerEye e, {String? unit, String? eye}) => AddToCartBodyItem(
        productId: productId,
        sph: e.sph,
        cyl: e.cyl,
        axis: e.axis == 0 ? null : e.axis,
        add: e.add == 0 ? null : e.add,
        quantity: d.quantity,
        unit: unit,
        eye: eye,
      );

  final left = d.left;
  final items = left == null ? [item(d.right, eye: d.oneEye)] : [item(d.right, unit: 'piece', eye: 'R'), item(left, unit: 'piece', eye: 'L')];
  await postCartItems(service, items: items, unit: d.unit, orderType: orderType);
}
