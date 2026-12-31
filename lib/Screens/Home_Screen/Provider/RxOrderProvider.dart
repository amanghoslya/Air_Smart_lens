import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/RxOrderResModel.dart';

/// Fetches the customer's RX orders and requests from GET /customer/rx-orders.
final rxOrdersProvider = FutureProvider.autoDispose<RxOrderResModel>((ref) async {
  return ref.read(authServiceProvider).rxOrdersData();
});
