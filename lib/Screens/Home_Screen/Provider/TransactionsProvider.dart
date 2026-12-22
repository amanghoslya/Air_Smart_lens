import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart';

/// The Transactions screen's list (GET /customer/transactions), [kPageSize] at a time; the next
/// page loads on scroll. The summary comes from the first page.
class TransactionsNotifier extends PagedListNotifier<TransactionsResModel, TransactionItem> {
  @override
  Future<TransactionsResModel> fetchPage(int page, int limit) => ref.read(authServiceProvider).transactionsData(page: page, limit: limit);

  @override
  List<TransactionItem> itemsOf(TransactionsResModel res) => res.data?.list ?? const [];

  @override
  PageInfo pageInfoOf(TransactionsResModel res) => (total: res.data?.total, totalPages: res.data?.totalPages, hasNext: null);

  @override
  Object? keyOf(TransactionItem item) => item.id;
}

final transactionsProvider =
    AsyncNotifierProvider.autoDispose<TransactionsNotifier, PagedList<TransactionsResModel, TransactionItem>>(TransactionsNotifier.new);
