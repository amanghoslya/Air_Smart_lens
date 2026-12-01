import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/TransactionsResModel.dart';

/// Fetches customer transactions list (`GET /customer/transactions`).
final transactionsProvider =
    FutureProvider.autoDispose<TransactionsResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.transactionsData();
});
