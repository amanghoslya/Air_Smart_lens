import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/RemoveFromCartResModel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple provider to remove one or more items from the server cart via
/// POST /customer/order/remove-from-cart.
final removeFromCartProvider = FutureProvider.autoDispose.family<RemoveFromCartResModel, List<String>>((ref, itemIds) async {
  final service = ref.read(authServiceProvider);
  return service.removeFromCartData(itemIds: itemIds);
});
