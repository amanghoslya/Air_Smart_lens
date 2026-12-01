import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderCancelledResModel.dart';

/// Cancels order by ID (`POST /customer/order/{id}/cancel`).
final orderCancelledProvider = FutureProvider.family.autoDispose<OrderCancelledResModel, String>((ref, id) async {
  final service = ref.read(authServiceProvider);
  return await service.orderCancelledData(id: id);
});
