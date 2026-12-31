import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/RxRequestBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/RxRequestResModel.dart';

/// Submits a new RX request via POST /customer/rx-requests.
final createRxRequestProvider =
    FutureProvider.autoDispose.family<RxRequestResModel, RxRequestBodyModel>((ref, body) async {
  return ref.read(authServiceProvider).createRxRequestData(body);
});
