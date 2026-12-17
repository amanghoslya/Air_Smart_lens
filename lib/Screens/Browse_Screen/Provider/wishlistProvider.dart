import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/WishlistFetchedResModel.dart' as wl;
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;

/// The lenses saved to Favorites (GET /customer/wishlist), for Favorites and Home's heart.
/// Disposed when no screen shows it; see [refreshWishlistOnOpen] for fetching it on every visit.
final wishlistProvider = FutureProvider.autoDispose<List<wl.Product>>((ref) async {
  final res = await ref.read(authServiceProvider).getWishlistData();
  return res.data?.products ?? const <wl.Product>[];
});

/// Call from `initState` of a screen part that watches [wishlistProvider], so the wishlist is
/// fetched every time that screen opens. Going from Home to Favorites (or back) hands the
/// provider from one screen to the next in the same frame, so it is never disposed and watching
/// it alone would show the old answer: when it is already loaded, it is fetched again after the
/// first frame (the old list stays on screen until the new one arrives). When it is not loaded,
/// watching it fetches it, so nothing more is done.
void refreshWishlistOnOpen(WidgetRef ref, State<StatefulWidget> state) {
  if (!ref.exists(wishlistProvider)) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (state.mounted) ref.invalidate(wishlistProvider);
  });
}

class WishlistException implements Exception {
  final String message;
  const WishlistException(this.message);
  @override
  String toString() => message;
}

/// A short message for a failed save to (or removal from) Favorites, for a toast.
String wishlistErrorText(Object e, {required bool add}) {
  if (e is WishlistException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return add ? 'Could not save this lens to favorites. Try again.' : 'Could not remove this lens from favorites. Try again.';
}

/// POST /customer/wishlist/add ([add]) or /customer/wishlist/remove for the lens with this API `_id`.
/// Throws [WishlistException] when the server answers with `error: true`.
Future<void> postWishlist(AuthService service, String productId, {required bool add}) async {
  final res = add ? await service.addToWishlistData(productId) : await service.removeFromWishlistData(productId);
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw WishlistException(m.isNotEmpty ? m : (add ? 'Could not save this lens to favorites.' : 'Could not remove this lens from favorites.'));
  }
}

/// A wishlist item in the catalog's shape, so `AppState.registerApiProduct` can turn it into a
/// [Product] that opens, prices and orders like any other API lens.
catalog_res.ListElement wishlistCatalogItem(wl.Product w) {
  final brand = w.brand?.trim() ?? '';
  final brandName = w.brandName?.trim() ?? '';
  // `brand` is the key the catalog uses (e.g. KOPPERX); if it is a database id, use the name instead.
  final isObjectId = RegExp(r'^[a-f0-9]{24}$', caseSensitive: false).hasMatch(brand);
  final price = w.priceOnRequest == true ? null : (w.customerPrice ?? w.pricePerPair);
  return catalog_res.ListElement(
    id: w.id,
    brand: brand.isEmpty || isObjectId ? (brandName.isNotEmpty ? brandName : null) : brand,
    brandImage: w.brandImage,
    index: w.index,
    base: w.base,
    coating: w.coating,
    lensType: w.lensType,
    diameter: w.diameter,
    productCode: w.productCode,
    valueTier: w.valueTier,
    minSph: w.minSph,
    maxSph: w.maxSph,
    minCyl: w.minCyl,
    maxCyl: w.maxCyl,
    isActive: w.isActive,
    isNegotiated: w.isNegotiated,
    customerPrice: price,
    available: w.available,
    isWishlisted: w.isWishlisted ?? true,
  );
}
