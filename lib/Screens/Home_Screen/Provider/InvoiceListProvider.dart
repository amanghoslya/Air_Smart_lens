import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedListResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart';

/// The Invoices screen's list (GET /customer/invoices), [kPageSize] at a time; the next page loads on scroll.
class InvoiceListNotifier extends PagedListNotifier<InvoicesFetchedListResModel, ListElement> {
  @override
  Future<InvoicesFetchedListResModel> fetchPage(int page, int limit) =>
      ref.read(authServiceProvider).invoiceListData(page: page, limit: limit);

  @override
  List<ListElement> itemsOf(InvoicesFetchedListResModel res) => res.data?.list ?? const [];

  @override
  PageInfo pageInfoOf(InvoicesFetchedListResModel res) => (total: res.data?.total, totalPages: res.data?.totalPages, hasNext: null);

  @override
  Object? keyOf(ListElement item) => item.id;
}

final invoiceListProvider =
    AsyncNotifierProvider.autoDispose<InvoiceListNotifier, PagedList<InvoicesFetchedListResModel, ListElement>>(InvoiceListNotifier.new);
