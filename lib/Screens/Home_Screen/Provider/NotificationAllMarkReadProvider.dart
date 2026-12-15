import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationAllMarkReadResModel.dart'
    hide Data;

/// Marks all customer notifications as read (`PATCH /customer/notifications/read-all`).
final notificationAllMarkReadProvider =
    FutureProvider.autoDispose<NotificationAllMarkReadResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.notificationAllMarkReadData();
});
