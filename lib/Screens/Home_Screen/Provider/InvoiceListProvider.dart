import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedListResModel.dart';

/// Fetches invoices list (`GET /customer/invoices`).
final invoiceListProvider =
    FutureProvider.autoDispose<InvoicesFetchedListResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.invoiceListData();
});
