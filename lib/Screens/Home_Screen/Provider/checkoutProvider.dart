import 'package:dio/dio.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/Data/BodyModel/CheckoutBodyModel.dart';

class CheckoutException implements Exception {
  final String message;
  final bool savedForLater;
  const CheckoutException(this.message, {this.savedForLater = false});
  @override
  String toString() => message;
}

/// A short message for a failed checkout, for a toast.
String checkoutErrorText(Object e) {
  if (e is CheckoutException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return 'Could not place the order. Try again.';
}

/// POST /customer/order/checkout for one order ('parcel' or 'bulk'). Returns the new order's
/// number, or null when the server sent none. Throws [CheckoutException] on `error: true` or
/// when the server placed no order (e.g. everything moved to `saved_for_later`). With [isRequest] the cart goes to
/// Vishal or the distributor as a request: there is no order number then.
Future<({String? number, String? id, num? total, bool request})> postCheckoutOrder(
  AuthService service, {
  required String orderType,
  String deliveryPartner = '',
  String? courierMode,
  String? address,
  CheckoutShipAddress? ship,
  String? customerRef,
  String? note,
  bool isRequest = false,
}) async {
  final res = await service.checkoutOrder(
    isRequest: isRequest,
    orderType: orderType,
    deliveryPartner: deliveryPartner,
    courierMode: courierMode,
    address: address,
    ship: ship,
    customerRef: customerRef,
    note: note,
  );
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw CheckoutException(m.isNotEmpty ? m : 'Could not place the order.');
  }
  if (res.noOrderPlaced && !(isRequest && !res.hasSavedForLater)) {
    final m = res.message?.trim() ?? '';
    throw CheckoutException(
      m.isNotEmpty ? m : 'Nothing is in stock now, so no order was placed. Your lines are in Saved for later.',
      savedForLater: res.hasSavedForLater,
    );
  }
  return (number: res.orderNumber, id: res.orderId, total: res.totalAmount, request: res.sentAsRequest || (isRequest && res.orderNumber == null));
}

/// [postCheckoutOrder] for callers that need only the order's number.
Future<String?> postCheckout(
  AuthService service, {
  required String orderType,
  String deliveryPartner = '',
  String? courierMode,
  String? address,
  CheckoutShipAddress? ship,
  String? customerRef,
  String? note,
}) async {
  final placed = await postCheckoutOrder(
    service,
    orderType: orderType,
    deliveryPartner: deliveryPartner,
    courierMode: courierMode,
    address: address,
    ship: ship,
    customerRef: customerRef,
    note: note,
  );
  return placed.number;
}
