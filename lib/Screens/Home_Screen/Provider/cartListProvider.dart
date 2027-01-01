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

/// The bill of one order of the cart ('parcel' or 'bulk') as the server works it out: GST, cartage and total.
/// Read again after every change of the cart. Null when the server has no bill for it.
final cartBillProvider = FutureProvider.autoDispose.family<BillingSummary?, String>((ref, group) async {
  final service = ref.read(authServiceProvider);
  await ref.watch(cartListProvider.future);
  final res = await service.getCartListData(isUrgent: false, orderType: group, filter: 'all', consolidated: '');
  final bill = res.data.billingSummary;
  return res.error || bill.totalAmount <= 0 ? null : bill;
});
