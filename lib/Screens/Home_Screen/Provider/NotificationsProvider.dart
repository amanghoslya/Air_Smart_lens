import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';

/// Fetches customer notifications list (`GET /customer/notifications/list`).
final notificationsProvider =
    FutureProvider.autoDispose<NotificationsResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.notificationsData();
});
