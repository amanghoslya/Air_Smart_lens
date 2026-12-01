import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/LedgerHistoryResModel.dart';

/// Fetches customer ledger / credit history (`GET /customer/credit-history`).
final ledgerHistoryProvider = FutureProvider.autoDispose<LedgerHistoryResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.ledgerHistoryData();
});
