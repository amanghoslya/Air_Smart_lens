import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/InvoicesFetchedDetailsResModel.dart';

/// Fetches full invoice details by invoice ID (`GET /customer/invoices/{id}`).
final invoicesFetchedDetailsProvider =
    FutureProvider.family.autoDispose<InvoicesFetchedDetailsResModel, String>(
        (ref, id) async {
  final service = ref.read(authServiceProvider);
  return await service.invoicesFetchedDetailsData(id: id);
});

