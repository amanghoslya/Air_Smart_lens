import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';

/// Posters and videos for Home's "Posters and videos" row (GET /customer/media, both types).
final mediaProvider = FutureProvider<List<MediaItem>>((ref) async {
  final res = await ref.read(authServiceProvider).getMediaData(page: 1, limit: 20);
  return [for (final m in res.data?.list ?? const <MediaItem>[]) if (m.visible && m.cover != null) m];
});
