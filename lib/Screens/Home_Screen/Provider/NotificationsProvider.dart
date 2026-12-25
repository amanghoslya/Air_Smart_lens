import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart';

/// The Notifications screen's list (GET /customer/notifications/list), [kPageSize] at a time; the
/// next page loads on scroll. The unread count comes from the first page.
class NotificationsNotifier extends PagedListNotifier<NotificationsResModel, NotificationItem> {
  @override
  Future<NotificationsResModel> fetchPage(int page, int limit) =>
      ref.read(authServiceProvider).notificationsData(pageNo: page, limit: limit);

  @override
  List<NotificationItem> itemsOf(NotificationsResModel res) => res.data?.list ?? const [];

  @override
  PageInfo pageInfoOf(NotificationsResModel res) => (total: res.data?.total, totalPages: res.data?.totalPages, hasNext: null);

  @override
  Object? keyOf(NotificationItem item) => item.id;
}

final notificationsProvider =
    AsyncNotifierProvider.autoDispose<NotificationsNotifier, PagedList<NotificationsResModel, NotificationItem>>(NotificationsNotifier.new);
