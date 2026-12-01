import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderDetailsResModel.dart';

/// Fetches full order details by order ID (`GET /customer/order/{id}`).
final orderDetailsProvider = FutureProvider.family.autoDispose<OrderDetailsResModel, String>((ref, id) async {
  final service = ref.read(authServiceProvider);
  return await service.orderDetailsData(id: id);
});
