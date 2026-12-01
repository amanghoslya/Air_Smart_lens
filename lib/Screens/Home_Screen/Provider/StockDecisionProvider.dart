import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/StockDecisionResModel.dart';

/// Submits stock decision for an order (`POST /customer/order/{id}/stock-decision`).
final stockDecisionProvider = FutureProvider.family.autoDispose<
    StockDecisionResModel, ({String id, String action})>((ref, arg) async {
  final service = ref.read(authServiceProvider);
  return await service.orderStockDecisionData(id: arg.id, action: arg.action);
});
