import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/PosterAndVideoResModel.dart';


final posterAndVideoProvider = FutureProvider.autoDispose<PosterAndVideoResModel>((ref) async {
  final service = ref.read(authServiceProvider);
  return await service.posterAndVideoData();
});
