import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart';

/// The Orders screen's list (GET /customer/orders), [kPageSize] at a time; the next page loads on scroll.
class OrderListNotifier extends PagedListNotifier<OrderListResModel, ListElement> {
  @override
  Future<OrderListResModel> fetchPage(int page, int limit) => ref.read(authServiceProvider).orderListData(page: page, limit: limit);

  @override
  List<ListElement> itemsOf(OrderListResModel res) => res.data?.list ?? const [];

  @override
  PageInfo pageInfoOf(OrderListResModel res) => (total: res.data?.total, totalPages: null, hasNext: null);

  @override
  Object? keyOf(ListElement item) => item.id;
}

final orderListProvider =
    AsyncNotifierProvider.autoDispose<OrderListNotifier, PagedList<OrderListResModel, ListElement>>(OrderListNotifier.new);
