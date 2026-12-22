import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/mediaResModel.dart';
import 'package:air_smart_lens/core/Network/paged_list.dart';

/// Posters and videos for Home's "Posters and videos" row (GET /customer/media, both types),
/// [kPageSize] at a time; the next page loads when the row is scrolled to its end.
/// Kept after Home closes, as before.
class MediaNotifier extends PagedListNotifier<MediaResModel, MediaItem> {
  @override
  bool get keepAlive => true;

  @override
  Future<MediaResModel> fetchPage(int page, int limit) => ref.read(authServiceProvider).getMediaData(page: page, limit: limit);

  @override
  List<MediaItem> itemsOf(MediaResModel res) => [
        for (final m in res.data?.list ?? const <MediaItem>[])
          if (m.visible && m.cover != null) m,
      ];

  @override
  int countOf(MediaResModel res) => res.data?.list?.length ?? 0;

  @override
  PageInfo pageInfoOf(MediaResModel res) => (total: res.data?.total, totalPages: res.data?.totalPages, hasNext: null);

  @override
  Object? keyOf(MediaItem item) => item.id;
}

final mediaProvider = AsyncNotifierProvider.autoDispose<MediaNotifier, PagedList<MediaResModel, MediaItem>>(MediaNotifier.new);
