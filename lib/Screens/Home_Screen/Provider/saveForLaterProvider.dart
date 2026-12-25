import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/SaveForLaterResModel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple provider for POST /customer/order/cart/{id}/choice.
final saveForLaterProvider =
    FutureProvider.autoDispose.family<SaveForLaterResModel, ({String itemId, String choice})>((ref, args) async {
  final service = ref.read(authServiceProvider);
  return service.saveForLaterData(itemId: args.itemId, choice: args.choice);
});
