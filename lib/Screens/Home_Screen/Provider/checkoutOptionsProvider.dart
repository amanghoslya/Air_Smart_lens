import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutOptionsResModel.dart';

/// Fetches checkout delivery address & courier options from GET /customer/order/checkout-options.
final checkoutOptionsProvider = FutureProvider.autoDispose<CheckoutOptionsResModel>((ref) async {
  return ref.read(authServiceProvider).checkoutOptionsData();
});
