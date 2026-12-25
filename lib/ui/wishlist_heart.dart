import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Screens/Browse_Screen/Provider/wishlistProvider.dart';
import '../core/AuthService/AuthServiceProvider.dart';
import '../core/Data/responseModel/WishlistFetchedResModel.dart' as wl;
import '../core/models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';

/// The API `_id` of a lens, or null for a lens from the app's own price file (those are keyed
/// brand|name|..., which the server does not know).
String? wishApiId(Product p) {
  final id = p.apiId?.trim() ?? '';
  return id.isEmpty || id.contains('|') ? null : id;
}

/// Whether the API lens [p] is in Favorites: this session's own taps first, then the server
/// (the list's `is_wishlisted`, or GET /customer/wishlist).
bool apiLensWished(AppState s, Product p, String id, List<wl.Product>? wishlist) =>
    s.wishApi[id] ?? (p.apiWished == true || (wishlist?.any((w) => w.id?.trim() == id) ?? false));

/// How many lenses Favorites holds: GET /customer/wishlist, with this session's taps applied
/// (a lens just removed no longer counts, one just saved counts at once).
int favLensCount(AppState s, List<wl.Product>? wishlist) {
  final ids = {
    for (final w in wishlist ?? const <wl.Product>[])
      if (w.id != null && s.wishApi[w.id!.trim()] != false) w.id!.trim(),
  };
  for (final e in s.wishApi.entries) {
    if (e.value) ids.add(e.key);
  }
  return ids.length;
}

/// A lens's heart (brand cards, the product page, Favorites); [builder] draws it.
///
/// A lens from the API is filled when it is in Favorites ([apiLensWished]). A tap saves it with
/// POST /customer/wishlist/add, or takes it out with POST /customer/wishlist/remove when filled:
/// the heart changes at once and goes back, with the server's message, if the call fails. After
/// the call the wishlist (Home's heart, Favorites) and the brand lists (their `is_wishlisted`) are
/// fetched again. A lens from the app's own price file keeps the phone-only heart it had.
class WishlistHeart extends ConsumerWidget {
  final Product p;
  final Widget Function(bool on, VoidCallback onTap) builder;
  const WishlistHeart({super.key, required this.p, required this.builder});

  /// Lenses whose call is still running: a second tap waits for the first.
  static final _busy = <String>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppScope.of(context);
    final id = wishApiId(p);
    if (id == null) return builder(s.wish.contains(p.id), () => s.toggleWish(p.id));
    final on = apiLensWished(s, p, id, ref.watch(wishlistProvider).valueOrNull);
    return builder(on, () => _toggle(context, s, id, add: !on));
  }

  Future<void> _toggle(BuildContext context, AppState s, String id, {required bool add}) async {
    if (!_busy.add(id)) return;
    // The container, not the widget's ref: the card may be gone by the time the server answers.
    final container = ProviderScope.containerOf(context, listen: false);
    final before = s.wishApi[id];
    s.setWishApi(id, add);
    try {
      await postWishlist(container.read(authServiceProvider), id, add: add);
      // The Brand screen's list is not fetched again: its pages would start over from page 1,
      // and the heart already shows this tap through `s.wishApi`.
      container.invalidate(wishlistProvider);
      s.toast(add ? 'Saved to favorites' : 'Removed from favorites');
    } catch (e) {
      s.unsetWishApi(id, before);
      s.toast(wishlistErrorText(e, add: add));
    } finally {
      _busy.remove(id);
    }
  }
}
