import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/ProfileUpdateResModel.dart';

/// Brands for Home's "Shop by brand" (GET /customer/brands).
final profileUpdateProvider = FutureProvider.autoDispose<ProfileUpdateResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.profileUpdateData();
});
