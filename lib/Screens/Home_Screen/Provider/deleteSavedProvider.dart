import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/deleteSavedResModel.dart';

final deleteSavedProvider = FutureProvider.family.autoDispose<DeleteSavedResModel, String>((ref, savedId) async {
  final service = ref.read(authServiceProvider);
  return await service.deleteSaved(savedId);
});
