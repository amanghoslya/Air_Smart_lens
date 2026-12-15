import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationUnreadCountResModel .dart';

/// Fetches customer unread notification count (`GET /customer/notifications/unread-count`).
final notificationUnreadCountProvider =
    FutureProvider.autoDispose<NotificationUnreadCountResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.notificationUnreadCountData();
});
