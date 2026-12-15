import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationMarkReadResModel.dart'
    hide Data;

/// Marks a single customer notification as read (`PATCH /customer/notifications/{id}/read`).
final notificationMarkReadProvider =
    FutureProvider.family.autoDispose<NotificationMarkReadResModel, String>(
  (ref, id) async {
    final service = ref.read(authServiceProvider);
    return await service.notificationMarkReadData(id: id);
  },
);
