import 'package:flutter/material.dart';

import 'lens3d.dart' show LoaderLens;

/// Put after the last item of a paged list. It calls [onLoadMore] for the next page only when the
/// user scrolls: when a scroll brings the end of the list within [extent], or when the user drags a
/// list too short to scroll. It never loads a page by itself. While a page loads it shows a small
/// loader. Works in a vertical list and in a horizontal strip.
class PageEndLoader extends StatefulWidget {
  final bool hasMore;
  final bool loading;
  final VoidCallback onLoadMore;

  /// How close to the end, in pixels, the next page is asked for.
  final double extent;

  /// Shown while loading; a small centred loader by default.
  final Widget? loader;

  const PageEndLoader({super.key, required this.hasMore, required this.loading, required this.onLoadMore, this.extent = 300, this.loader});

  @override
  State<PageEndLoader> createState() => _PageEndLoaderState();
}

class _PageEndLoaderState extends State<PageEndLoader> {
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (_pos != p) {
      _pos?.removeListener(_check);
      _pos?.isScrollingNotifier.removeListener(_check);
      _pos = p;
      _pos?.addListener(_check);
      _pos?.isScrollingNotifier.addListener(_check);
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    _pos?.isScrollingNotifier.removeListener(_check);
    super.dispose();
  }

  /// Runs when the list moves and when a scroll starts or stops; acts only during a scroll, so a
  /// page that arrives (or a list that stays short) never asks for the next one by itself.
  void _check() {
    if (!widget.hasMore || widget.loading) return;
    final p = _pos;
    if (p == null || !p.hasContentDimensions || !p.isScrollingNotifier.value) return;
    if (p.pixels >= p.maxScrollExtent - widget.extent) widget.onLoadMore();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return widget.loader ??
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Center(child: LoaderLens(size: 52)),
          );
    }
    return const SizedBox.shrink();
  }
}
