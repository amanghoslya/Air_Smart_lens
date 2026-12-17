import 'package:dio/dio.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';

class CheckoutException implements Exception {
  final String message;
  const CheckoutException(this.message);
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
/// number, or null when the server sent none. Throws [CheckoutException] on `error: true`.
Future<String?> postCheckout(AuthService service, {required String orderType}) async {
  final res = await service.checkoutOrder(orderType: orderType);
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw CheckoutException(m.isNotEmpty ? m : 'Could not place the order.');
  }
  return res.orderNumber;
}
