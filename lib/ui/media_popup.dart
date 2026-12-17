import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/Data/responseModel/mediaResModel.dart';
import 'icons.dart';

/// Opens a marketing video (GET /customer/media) in a popup and plays it.
/// A video without a file falls back to showing its thumbnail.
Future<void> showVideoPopup(BuildContext context, MediaItem m) {
  final url = m.videoUrl;
  if (url == null) return showPosterPopup(context, m);
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (_) => _VideoDialog(url: url, title: m.title?.trim() ?? '', thumbnail: m.thumbnailUrl),
  );
}

/// Opens a poster's pictures in a popup (swipe between them, pinch to zoom).
Future<void> showPosterPopup(BuildContext context, MediaItem m) {
  final images = m.posterImages;
  if (images.isEmpty) return Future.value();
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (_) => _PosterDialog(images: images, title: m.title?.trim() ?? ''),
  );
}

// ---------------------------------------------------------------- shared header

class _Header extends StatelessWidget {
  final String title;
  const _Header(this.title);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
              icon: SvgIcon(Ic.x, size: 20, color: Colors.white),
            ),
          ],
        ),
      );
}

// ---------------------------------------------------------------- video

class _VideoDialog extends StatefulWidget {
  final String url, title;
  final String? thumbnail;
  const _VideoDialog({required this.url, required this.title, this.thumbnail});
  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late final VideoPlayerController _c;

  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c.initialize().then((_) {
      if (mounted) _c.play();
    }).catchError((Object _) {
      // value.hasError is set; the builder shows the message
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool _ended(VideoPlayerValue v) =>
      v.isInitialized && v.duration > Duration.zero && v.position >= v.duration && !v.isPlaying;

  void _toggle(VideoPlayerValue v) {
    if (!v.isInitialized) return;
    if (v.isPlaying) {
      _c.pause();
    } else if (_ended(v)) {
      _c.seekTo(Duration.zero).then((_) => _c.play());
    } else {
      _c.play();
    }
  }

  static String _time(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = size.width - 32;
    final maxH = size.height * 0.68;
    return Dialog(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: _c,
        builder: (context, v, _) {
          final ratio = v.isInitialized && v.aspectRatio > 0 ? v.aspectRatio : 16 / 9;
          var w = maxW;
          var h = w / ratio;
          if (h > maxH) {
            h = maxH;
            w = h * ratio;
          }
          final boxW = w.clamp(280.0, maxW);

          Widget body;
          if (v.hasError) {
            body = const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'This video could not be played. Please check your internet and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                ),
              ),
            );
          } else if (!v.isInitialized) {
            body = Stack(
              fit: StackFit.expand,
              children: [
                if (widget.thumbnail != null && widget.thumbnail!.trim().isNotEmpty)
                  Image.network(
                    widget.thumbnail!.trim(),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                const Center(
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                  ),
                ),
              ],
            );
          } else {
            body = GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _toggle(v),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(child: AspectRatio(aspectRatio: ratio, child: VideoPlayer(_c))),
                  if (v.isBuffering && v.isPlaying)
                    const SizedBox(
                      width: 34,
                      height: 34,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                    ),
                  if (!v.isPlaying)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(color: Color(0xEBFFFFFF), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: _ended(v)
                          ? const Icon(Icons.replay_rounded, size: 26, color: Color(0xFF1B2130))
                          : SvgIcon(Ic.play, size: 22, color: const Color(0xFF1B2130)),
                    ),
                ],
              ),
            );
          }

          return SizedBox(
            width: boxW,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(widget.title.isEmpty ? 'Video' : widget.title),
                SizedBox(height: h, child: body),
                if (v.isInitialized && !v.hasError)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _toggle(v),
                          child: v.isPlaying
                              ? const Icon(Icons.pause_rounded, size: 24, color: Colors.white)
                              : const Icon(Icons.play_arrow_rounded, size: 24, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: VideoProgressIndicator(
                            _c,
                            allowScrubbing: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            colors: const VideoProgressColors(
                              playedColor: Colors.white,
                              bufferedColor: Color(0x66FFFFFF),
                              backgroundColor: Color(0x33FFFFFF),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_time(v.position)} / ${_time(v.duration)}',
                          style: const TextStyle(fontSize: 11.5, color: Colors.white70, fontFeatures: [FontFeature.tabularFigures()]),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- poster

class _PosterDialog extends StatefulWidget {
  final List<String> images;
  final String title;
  const _PosterDialog({required this.images, required this.title});
  @override
  State<_PosterDialog> createState() => _PosterDialogState();
}

class _PosterDialogState extends State<_PosterDialog> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final many = widget.images.length > 1;
    return Dialog(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(widget.title.isEmpty ? 'Poster' : widget.title),
          SizedBox(
            height: size.height * 0.68,
            child: PageView.builder(
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.network(
                  widget.images[i],
                  fit: BoxFit.contain,
                  semanticLabel: widget.title.isEmpty ? 'Poster' : widget.title,
                  loadingBuilder: (_, child, p) => p == null
                      ? child
                      : const Center(
                          child: SizedBox(
                            width: 34,
                            height: 34,
                            child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                          ),
                        ),
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('Picture could not be loaded', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: many
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.images.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _i ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _i ? Colors.white : const Color(0x55FFFFFF),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  )
                : const SizedBox(height: 6),
          ),
        ],
      ),
    );
  }
}
