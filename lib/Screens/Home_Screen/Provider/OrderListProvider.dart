import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';

/// Brands for Home's "Shop by brand" (GET /customer/brands).
final orderListProvider = FutureProvider.autoDispose<OrderListResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.orderListData();
});
