import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartListResModel.dart';

/// Fetches the customer's cart from GET /customer/order/cart.
final cartListProvider = FutureProvider.autoDispose<AddToCartListResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return service.getCartListData(
    isUrgent: false,
    orderType: '',
    filter: 'all',
    consolidated: '',
  );
});
