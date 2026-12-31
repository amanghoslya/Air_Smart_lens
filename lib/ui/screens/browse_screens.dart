import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Screens/Browse_Screen/Provider/getProfileProvider.dart';
import '../../Screens/Browse_Screen/Provider/wishlistProvider.dart';
import '../../core/Data/responseModel/getProfileResModel.dart';
import '../../Screens/Home_Screen/Provider/brandsProvider.dart';
import '../../Screens/Home_Screen/Provider/catalogProvider.dart';
import '../../Screens/Home_Screen/Provider/smartSearchProvider.dart';
import '../../core/Data/responseModel/catalogResModel.dart' as catalog_res;
import '../../core/Data/responseModel/brandsResModel.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/search.dart';
import '../../state/app_state.dart';
import '../art.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../parts.dart';
import '../sheets.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import '../wishlist_heart.dart';
import 'parcel_screens.dart' show typeName;

// ---------------------------------------------------------------- account

ScreenView accountScreen(BuildContext context, AppState s) => ScreenView([
      AccountScreenWidget(s: s),
    ]);

class AccountScreenWidget extends ConsumerStatefulWidget {
  final AppState s;
  const AccountScreenWidget({super.key, required this.s});

  @override
  ConsumerState<AccountScreenWidget> createState() => _AccountScreenWidgetState();
}

class _AccountScreenWidgetState extends ConsumerState<AccountScreenWidget> {
  @override
  void initState() {
    super.initState();
    refreshWishlistOnOpen(ref, this);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final c = context.c;
    final profileAsync = ref.watch(getProfileProvider);
    final favLenses = favLensCount(s, ref.watch(wishlistProvider).valueOrNull);

    return profileAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Account', right: BagBtn(), noBack: true),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading profile...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: c.ink2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      error: (e, st) => _buildContent(context, null, favLenses),
      data: (res) => _buildContent(context, res.data, favLenses),
    );
  }

  Widget _buildContent(BuildContext context, Data? profile, int favLenses) {
    final s = widget.s;
    final c = context.c;
    final name = (profile?.companyName?.trim().isNotEmpty == true
            ? profile!.companyName
            : profile?.name?.trim().isNotEmpty == true
                ? profile!.name
                : null) ??
        (s.signedIn ? s.apiCustomer?.name ?? 'My account' : s.cust.name);
    final tier = (profile?.pricingTier?.trim().isNotEmpty == true ? profile!.pricingTier : null) ?? (s.signedIn ? s.apiCustomer?.tier ?? '' : s.cust.tier);
    final limit = profile?.creditLimit ?? profile?.totalLimit ?? s.apiCustomer?.limit ?? 0;
    final outstanding = profile?.outstanding ?? s.apiCustomer?.outstanding;
    final head = limit - (outstanding ?? 0);

    Widget item(String t, String sub, VoidCallback onTap) => RowCard(title: t, sub: sub, chevron: true, onTap: onTap);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Hd('Account', right: BagBtn(), noBack: true),
        GestureDetector(
          onTap: () => s.go('profile'),
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Display(name, margin: const EdgeInsets.only(top: 4, bottom: 6)),
              Muted(
                '${tier.isEmpty ? '' : '$tier · '}${s.persona == 'owner' ? 'Owner' : s.persona == 'staff' ? 'Staff login' : 'Sub-customer'}',
                small: false,
                margin: const EdgeInsets.only(bottom: 14),
              ),
            ],
          ),
        ),
        // if (s.persona != 'sub')
        //   CardBox(
        //     margin: const EdgeInsets.only(bottom: 12),
        //     padding: const EdgeInsets.all(16),
        //     child: Tots([
        //       TotRow('Credit limit', money(limit)),
        //       TotRow('Outstanding', money(outstanding)),
        //       TotRow('Available', money(head), valueColor: c.good),
        //     ]),
        //   ),
        Gap([
          item(
            'Profile',
            'Personal and business details',
            () => s.go('profile'),
          ),
          if (s.persona != 'sub') ...[
            item(
              'Ledger',
              outstanding == null ? 'Statement' : 'Statement, closing balance ${money(outstanding)}',
              () => s.go('ledger'),
            ),
            item('Invoices', 'PDFs of every bill', () => s.go('invoices')),
            item(
              'Transactions',
              'Payments and credit notes',
              () => s.go('transactions'),
            ),
          ],
          item('Favorites', s.favSubFor(favLenses), () => s.go('wishlist')),
          if (s.persona == 'owner')
            item(
              'Staff logins',
              'Show prices · show availability · add to cart · place order',
              () => s.go('stafflogins'),
            ),
          item(
            'Language',
            s.lang == 'hi' ? 'हिंदी' : 'English',
            () => s.go('language'),
          ),
          RowCard(
            title: 'Sound and vibration',
            sub: 'Clicks on the power dial, add to cart, order placed',
            trailing: Toggle(on: s.fb),
            onTap: s.toggleSound,
          ),
          item(
            'Contact us',
            'Call, WhatsApp group or support ticket',
            () => s.go('contact'),
          ),
          item(
            'Everything else',
            'Pre-orders, price list, posters, videos, certificates, web login, FAQ',
            s.openDrawer,
          ),
          item('Sign out', '', () => showSignOutDialog(context, s)),
        ]),
      ],
    );
  }
}

// ---------------------------------------------------------------- brands

/// Every brand, no lens-type chips (removed 18 Dec 2026: the screen lists all brands).
ScreenView brandsScreen(BuildContext context, AppState s) {
  return ScreenView([
    Hd(s.tr('Brands'), right: SearchBtn(onTap: s.toSearch)),
    const SizedBox(height: 4),
    ApiBrandsGrid(s: s),
  ]);
}

class ApiBrandsGrid extends ConsumerWidget {
  final AppState s;
  const ApiBrandsGrid({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;

    List<BrandItem> localBrands() => [
          for (final b in s.brands)
            BrandItem(
              id: b,
              name: bname(b),
              productCount: brandProducts(b, s.catalog).length,
            ),
        ];

    Widget skeleton() => LayoutBuilder(
          builder: (context, cons) {
            final w = (cons.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < 6; i++)
                  SizedBox(
                    width: w,
                    child: AspectRatio(
                      aspectRatio: 4 / 5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.card2,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );

    Widget buildGrid(List<BrandItem> items, {bool useLocalFallback = false}) {
      if (items.isEmpty) {
        return const Muted('No brands found.', margin: EdgeInsets.only(top: 24));
      }

      return LayoutBuilder(
        builder: (context, cons) {
          final w = (cons.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                SizedBox(
                  width: w,
                  child: _BrandCard(
                    s: s,
                    item: item,
                    useLocalFallback: useLocalFallback,
                  ),
                ),
            ],
          );
        },
      );
    }

    return ref.watch(brandsProvider).when(
          loading: skeleton,
          error: (e, st) => buildGrid(localBrands(), useLocalFallback: true),
          data: (list) => list.isEmpty ? buildGrid(localBrands(), useLocalFallback: true) : buildGrid(list),
        );
  }
}

class _BrandCard extends StatelessWidget {
  final AppState s;
  final BrandItem item;
  final bool useLocalFallback;
  const _BrandCard({
    required this.s,
    required this.item,
    this.useLocalFallback = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final b = item.key;
    final im = brandImage[b];
    final url = item.picture;
    final name = (item.name?.trim().isNotEmpty == true) ? item.name!.trim() : bname(b);
    final ps = brandProducts(b, s.catalog);
    final hasImage = (url != null && url.isNotEmpty) || im != null;

    Widget fallback() {
      if (im != null) {
        return BrandImg(im, alignment: const Alignment(0, -.5), semantic: name);
      } else if (ps.isNotEmpty) {
        return Center(
          child: FractionallySizedBox(widthFactor: .58, child: LensArt(tint: coatTint(ps.first))),
        );
      } else {
        return Center(
          child: FractionallySizedBox(widthFactor: .62, child: LensArt(tint: c.ink2)),
        );
      }
    }

    String countLabel;
    if (!useLocalFallback && item.productCount != null) {
      final n = item.productCount!;
      countLabel = '$n product${n == 1 ? '' : 's'}';
    } else if (ps.isNotEmpty) {
      countLabel = '${ps.length} lenses';
    } else {
      final n = item.productCount ?? 0;
      countLabel = '$n product${n == 1 ? '' : 's'}';
    }

    return Pressable(
      onTap: () => s.openBrand(b, info: item),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Container(
          decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url != null && url.isNotEmpty)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.5),
                  loadingBuilder: (_, child, p) => p == null ? child : const SizedBox(),
                  errorBuilder: (ctx, err, st) => fallback(),
                )
              else
                fallback(),
              if (hasImage)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x000A0C10), Color(0x000A0C10), Color(0x9E0A0C10)],
                      stops: [0, .5, 1],
                    ),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: kSerif,
                              fontWeight: FontWeight.w600,
                              fontSize: 21,
                              color: hasImage ? Colors.white : c.ink,
                            ),
                          ),
                          Text(
                            countLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: (hasImage ? Colors.white : c.ink).withValues(alpha: .85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const ArrowCircle(size: 26),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.bhero`: the photo header of a brand page (also About us).

class BrandHero extends StatelessWidget {
  final String? image;
  final String? imageUrl; // picture from the API; wins over the local `image`
  final Product? lensFor;
  final String title, sub;
  final VoidCallback onBack;
  const BrandHero({super.key, this.image, this.imageUrl, this.lensFor, required this.title, required this.sub, required this.onBack});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      height: 210,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: c.card2),
          if (imageUrl != null)
            Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -.4),
              loadingBuilder: (_, child, p) => p == null ? child : const SizedBox(),
              errorBuilder: (ctx, err, st) => image != null ? BrandImg(image!, alignment: const Alignment(0, -.4)) : const SizedBox(),
            )
          else if (image != null)
            BrandImg(image!, alignment: const Alignment(0, -.4)),
          if (imageUrl == null && image == null && lensFor != null)
            Center(
              child: SizedBox(width: 120, child: LensArt(tint: coatTint(lensFor!))),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x000A0C10), Color(0x000A0C10), Color(0xAD0A0C10)],
                stops: [0, .35, 1],
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 14,
            child: Semantics(
              button: true,
              label: 'Back',
              child: GestureDetector(
                onTap: onBack,
                child: const ArrowCircle(size: 36, icon: Ic.back),
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w600, fontSize: 36, height: 1, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 12, color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

ScreenView brandScreen(BuildContext context, AppState s) {
  final b = s.brand ?? s.brands.first;
  // what the API sent for this brand (the card that was tapped); null when opened some other way
  final info = s.brandInfo != null && s.brandInfo!.key == b ? s.brandInfo : null;
  return ScreenView([
    Bleed(child: ApiBrandScreenView(s: s, brandKey: b, info: info)),
  ]);
}

class ApiBrandScreenView extends ConsumerStatefulWidget {
  final AppState s;
  final String brandKey;
  final BrandItem? info;
  const ApiBrandScreenView({super.key, required this.s, required this.brandKey, this.info});

  @override
  ConsumerState<ApiBrandScreenView> createState() => _ApiBrandScreenViewState();
}

class _ApiBrandScreenViewState extends ConsumerState<ApiBrandScreenView> {
  bool _loadedOnce = false;
  ScrollPosition? _pos;

  /// The query whose list is on screen ('All' or the open tab); scrolling to the end loads its next page.
  BrandCatalogQuery? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (_pos != p) {
      _pos?.removeListener(_onScroll);
      _pos?.isScrollingNotifier.removeListener(_onScroll);
      _pos = p;
      _pos?.addListener(_onScroll);
      _pos?.isScrollingNotifier.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_onScroll);
    _pos?.isScrollingNotifier.removeListener(_onScroll);
    super.dispose();
  }

  /// Loads the next page only while the user scrolls near the end; never by itself.
  void _onScroll() {
    final p = _pos;
    final q = _shown;
    if (p == null || q == null || !p.hasContentDimensions || !p.isScrollingNotifier.value) return;
    if (p.pixels >= p.maxScrollExtent - 300) {
      ref.read(brandCatalogProvider(q).notifier).loadMore();
    }
  }

  /// Notes which list is on screen, so scrolling loads that list's next page.
  void _setShown(BrandCatalogQuery q) => _shown = q;

  String _cardTitle(Product p) {
    if (p.apiId != null && p.name.trim().isNotEmpty) return p.name.trim();
    return widget.brandKey == 'KOPPERX' ? shortName(p) : '${coatShort(p)} ${p.index}${p.variant.isNotEmpty ? ' · ${p.variant}' : ''}';
  }

  Widget _buildFullScreenLoader(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Stack(
        children: [
          Positioned(
            top: 10,
            left: 14,
            child: Semantics(
              button: true,
              label: 'Back',
              child: GestureDetector(
                onTap: widget.s.back,
                child: const ArrowCircle(size: 36, icon: Ic.back),
              ),
            ),
          ),
          const Center(child: LoaderLens(size: 96)),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, int count, List<Product> ps) {
    final b = widget.brandKey;
    final info = widget.info;
    final displayName = info?.name?.trim().isNotEmpty == true ? info!.name!.trim() : bname(b);

    return BrandHero(
      image: brandImage[b],
      imageUrl: info?.picture,
      lensFor: ps.isNotEmpty ? ps.first : null,
      title: displayName,
      sub: info != null
          ? '${[
              info.description,
              brandLine[b],
            ].whereType<String>().where((x) => x.trim().isNotEmpty).toSet().join(' · ')} · $count product${count == 1 ? '' : 's'}'
          : '${brandLine[b] ?? ''} · $count product${count == 1 ? '' : 's'}',
      onBack: widget.s.back,
    );
  }

  /// A tab's name: the app's name for its lens type, or the catalog's own name for a type the app has no name
  /// for ('RX').
  static String _tabName(String t) => t == 'All' ? 'All lenses' : (typeName[t] ?? t);

  /// The lens type to give a lens from tab [tab] when the catalog's own type is not one of the app's.
  static String _fallbackType(String tab) => LensType.all.contains(tab) ? tab : LensType.sv;

  Widget _buildTabBar(BuildContext context, List<String> types, String tab, int? Function(String t) countOf) {
    final c = context.c;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: Strip(
          bleed: false,
          gap: 18,
          children: [
            for (final t in types)
              GestureDetector(
                onTap: () => widget.s.setBrandTab(t),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: tab == t ? c.ink : Colors.transparent, width: 2)),
                  ),
                  child: Text(
                    '${_tabName(t)}${countOf(t) == null ? '' : ' (${countOf(t)})'}',
                    style: TextStyle(fontSize: 13, color: tab == t ? c.ink : c.ink2, fontWeight: tab == t ? FontWeight.w600 : FontWeight.w400),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedPage(
    BuildContext context, {
    required int heroCount,
    required List<Product> allProducts,
    required List<Product> show,
    required List<String> types,
    required String tab,
    bool listLoading = false,
    bool loadingMore = false,
    int? listTotal,
    int? Function(String t)? countOf,
  }) {
    final c = context.c;
    final n = listTotal ?? show.length;
    // Without counts from the API (the local catalog): counted from that catalog.
    final count = countOf ?? (String t) => t == 'All' ? allProducts.length : allProducts.where((p) => p.ptype == t).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHero(context, heroCount, allProducts),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTabBar(context, types, tab, count),
              if (listLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: LoaderLens(size: 84)),
                )
              else if (show.isEmpty)
                const Muted('No lenses to order for this brand yet.', margin: EdgeInsets.only(top: 14))
              else ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '$n ${tab == 'All' ? (n == 1 ? 'lens' : 'lenses') : '${typeName[tab]?.toLowerCase() ?? tab} ${n == 1 ? 'lens' : 'lenses'}'}',
                    style: AppText.small(c),
                  ),
                ),
                Gap([
                  for (final p in show) BrandProductCard(p, _cardTitle(p)),
                ]),
                if (loadingMore)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: LoaderLens(size: 56)),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final b = widget.brandKey;
    final info = widget.info;
    final displayName = info?.name?.trim().isNotEmpty == true ? info!.name!.trim() : bname(b);
    final allQuery = (brandKey: b, brandName: displayName, appLensType: 'All');
    final allAsync = ref.watch(brandCatalogProvider(allQuery));
    // Loads alongside the first page: how many of the brand's lenses the catalog has of each type.
    final typeCounts = ref.watch(brandTypeCountsProvider((brandKey: b, brandName: displayName))).valueOrNull;

    return allAsync.when(
      loading: () => _buildFullScreenLoader(context),
      error: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hd(displayName, right: const BagBtn()),
          LoadFailed('the lenses', onRetry: () => ref.invalidate(brandCatalogProvider(allQuery))),
        ],
      ),
      data: (allPage) {
        final allProducts = [
          for (final el in allPage.items) s.registerApiProduct(el, fallbackLensType: LensType.sv),
        ];
        // One tab per lens type the brand has, with the catalog's count. Until the counts arrive (or if they
        // fail) only "All lenses", plus the tab already open, without a count: the lenses' own types can't be
        // used, since a type the app has no key for (RX) is read as single vision.
        int? countOf(String t) {
          if (t == 'All') return allPage.total;
          for (final x in typeCounts ?? const <BrandTypeCount>[]) {
            if (x.tab == t) return x.count;
          }
          return null;
        }

        final types = typeCounts != null ? ['All', for (final x in typeCounts) x.tab] : ['All', if (s.btab != 'All') s.btab];
        final tab = types.contains(s.btab) ? s.btab : 'All';
        final heroCount = info?.productCount ?? allPage.total ?? allProducts.length;

        if (tab == 'All') {
          _loadedOnce = true;
          _setShown(allQuery);
          return _buildLoadedPage(
            context,
            heroCount: heroCount,
            allProducts: allProducts,
            show: allProducts,
            types: types,
            tab: tab,
            loadingMore: allPage.isLoadMore,
            listTotal: allPage.total,
            countOf: countOf,
          );
        }

        final tabQuery = (brandKey: b, brandName: displayName, appLensType: tab);
        final tabAsync = ref.watch(brandCatalogProvider(tabQuery));

        return tabAsync.when(
          loading: () {
            if (!_loadedOnce) return _buildFullScreenLoader(context);
            return _buildLoadedPage(
              context,
              heroCount: heroCount,
              allProducts: allProducts,
              show: const [],
              types: types,
              tab: tab,
              listLoading: true,
              countOf: countOf,
            );
          },
          error: (_, __) {
            _loadedOnce = true;
            final filtered = allProducts.where((p) => p.ptype == tab).toList();
            return _buildLoadedPage(
              context,
              heroCount: heroCount,
              allProducts: allProducts,
              show: filtered,
              types: types,
              tab: tab,
              countOf: countOf,
            );
          },
          data: (tabPage) {
            _loadedOnce = true;
            _setShown(tabQuery);
            final tabProducts = [for (final el in tabPage.items) s.registerApiProduct(el, fallbackLensType: _fallbackType(tab))];
            return _buildLoadedPage(
              context,
              heroCount: heroCount,
              allProducts: allProducts,
              show: tabProducts,
              types: types,
              tab: tab,
              loadingMore: tabPage.isLoadMore,
              listTotal: tabPage.total,
              countOf: countOf,
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------- search

ScreenView searchScreen(BuildContext context, AppState s) {
  final raw = s.q.trim();
  final q = raw.toLowerCase().replaceAll('−', '-');
  final pw = RegExp(r'^([+-]?\d+(?:\.\d+)?)\s*[\/, ]\s*([+-]?\d+(?:\.\d+)?)$').firstMatch(q);
  final rc = RegExp(r'^([+-]\d+)([+-]\d+)$').firstMatch(q);
  var hits = <Product>[];
  if (pw != null) {
    final sph = double.parse(pw.group(1)!), cyl = double.parse(pw.group(2)!);
    hits = s.catalog
        .where((p) => !p.rx && List.generate(p.lines.length, (i) => i).any((li) => s.logic.lineMatches(p, li, Rx(sph: sph, cyl: cyl, axis: 90, add: 2))))
        .toList();
  } else if (rc != null) {
    String norm(String x) => x.toLowerCase().replaceAll(RegExp(r'\s'), '').replaceAll('.00', '').replaceAll(RegExp(r'\.(?=\D|$)'), '');
    hits = s.catalog.where((p) => p.lines.any((l) => norm(l.range).contains('${rc.group(1)}${rc.group(2)}'))).toList();
  } else if (q.isNotEmpty) {
    // 6 Nov: trade short forms (BC, PC, PG, HC, V2, LRB, O2/DC, BBC) match whole tags, see core/search.dart
    hits = s.catalog.where((p) => lensMatch(p, q)).toList();
  }
  return ScreenView([
    const Hd('Search', right: BagBtn()),
    SearchBox(key: const ValueKey('search'), initial: s.q, hint: 'BC, PG, V2, 1.67 or −2.00/−0.50', onChanged: s.setQuery),
    if (pw != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: RowCard(
          thumb: const IconThumb(Ic.rx),
          title: 'Order ${fmt(double.parse(pw.group(1)!))} / ${fmt(double.parse(pw.group(2)!))} as a parcel order',
          sub: 'Opens the parcel order with this power',
          chevron: true,
          onTap: () => s.orderPower(double.parse(pw.group(1)!), double.parse(pw.group(2)!)),
        ),
      ),
    if (q.isNotEmpty)
      _SmartSearchResults(s: s, query: raw)
    else ...[
      const Sec('Try'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final x in const ['BC', 'PC', 'PG', 'HC', 'V2', 'LRB', 'BBC', 'opal', '1.67', 'KT', '−2.00/−0.50', '−6−2'])
            ChipBtn(x, onTap: () => s.trySearch(x)),
        ],
      ),
    ],
  ]);
}

class _SmartSearchResults extends ConsumerStatefulWidget {
  final AppState s;
  final String query;
  const _SmartSearchResults({required this.s, required this.query});

  @override
  ConsumerState<_SmartSearchResults> createState() => _SmartSearchResultsState();
}

class _SmartSearchResultsState extends ConsumerState<_SmartSearchResults> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _triggerSearch(immediate: true);
  }

  @override
  void didUpdateWidget(covariant _SmartSearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _triggerSearch();
    }
  }

  void _triggerSearch({bool immediate = false}) {
    _debounce?.cancel();
    final q = widget.query.trim();
    if (q.isEmpty) return;
    if (immediate) {
      Future.microtask(() {
        if (mounted) ref.read(smartSearchProvider.notifier).search(query: q);
      });
    } else {
      _debounce = Timer(const Duration(milliseconds: 350), () {
        if (mounted) ref.read(smartSearchProvider.notifier).search(query: q);
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = ref.watch(smartSearchProvider);

    if (state.isLoading && state.items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
          ),
        ),
      );
    }

    if (state.error != null && state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Column(
            children: [
              Text('Could not fetch search results.', style: TextStyle(fontSize: 13, color: c.ink2)),
              const SizedBox(height: 10),
              Row(mainAxisSize: MainAxisSize.min, children: [SBtn('Retry', onTap: () => _triggerSearch(immediate: true))]),
            ],
          ),
        ),
      );
    }

    final items = state.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Sec('${state.total} product${state.total == 1 ? '' : 's'}'),
        Gap([
          for (final item in items)
            RowCard(
              thumb: ThumbBox(
                child: (item.brandImage != null && item.brandImage!.isNotEmpty)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          item.brandImage!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => SvgIcon(Ic.rx, size: 22, color: c.ink2),
                        ),
                      )
                    : SvgIcon(Ic.rx, size: 22, color: c.ink2),
              ),
              title: item.productName ?? item.productCode ?? 'Product',
              sub:
                  '${item.lensType ?? ''}${item.rangeLabel != null && item.rangeLabel!.isNotEmpty ? ' · ${rg(item.rangeLabel!)}' : ''}${item.diameter != null ? ' · ${item.diameter} mm' : ''}',
              chevron: true,
              onTap: () {
                final p = widget.s.registerApiProduct(
                  catalog_res.ListElement(
                    id: item.id,
                    brand: item.brand,
                    brandImage: item.brandImage,
                    index: item.index,
                    base: item.base,
                    coating: item.coating,
                    diameter: item.diameter,
                    lensType: item.lensType,
                    productName: item.productName,
                    productCode: item.productCode,
                    minSph: item.minSph,
                    maxSph: item.maxSph,
                    minCyl: item.minCyl,
                    maxCyl: item.maxCyl,
                    rangeLabel: item.rangeLabel,
                    customerPrice: item.customerPrice,
                    isNegotiated: item.isNegotiated,
                    available: item.available,
                  ),
                  fallbackLensType: LensType.sv,
                );
                widget.s.openProduct(p.id);
              },
            ),
        ]),
        if (state.isLoadMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
            ),
          )
        else if (state.hasNextPage)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: SBtn(
                'Load more',
                onTap: () => ref.read(smartSearchProvider.notifier).loadMore(),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- favorites

ScreenView wishlistScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Favorites', right: BagBtn()),
      WishlistBody(s: s),
    ]);

/// Favorites: powers and ranges saved on this phone, then the lenses from GET /customer/wishlist,
/// fetched every time Favorites opens.
class WishlistBody extends ConsumerStatefulWidget {
  final AppState s;
  const WishlistBody({super.key, required this.s});

  @override
  ConsumerState<WishlistBody> createState() => _WishlistBodyState();
}

class _WishlistBodyState extends ConsumerState<WishlistBody> {
  @override
  void initState() {
    super.initState();
    refreshWishlistOnOpen(ref, this);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final c = context.c;
    final wishAsync = ref.watch(wishlistProvider);
    // A lens just removed with its heart leaves the list at once, before the wishlist is fetched again.
    final ps = [
      for (final w in wishAsync.valueOrNull ?? const [])
        if (w.id == null || s.wishApi[w.id!.trim()] != false) s.registerApiProduct(wishlistCatalogItem(w), fallbackLensType: LensType.sv),
    ];
    final rs = s.favRanges;
    final pw = s.favPowers;
    final loading = wishAsync.isLoading && !wishAsync.hasValue;
    final failed = wishAsync.hasError && !wishAsync.hasValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pw.isNotEmpty) ...[
          const Sec('Powers'),
          Gap([
            for (final i in pw)
              RowCard(
                thumb: ThumbBox(child: ProductArt(i.p, li: i.li)),
                titleWidget: Text(
                  i.pw.join(' · '),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                ),
                sub: '${shortName(i.p)} · ${i.range}${i.p.ptype == LensType.prog ? ' · ${i.eyeTxt}' : ''}',
                onTap: () => s.openScan(i.code),
                trailing: IconBtn(Ic.heart, size: 19, filled: true, label: 'Remove from favorites', onTap: () => s.togglePowerFav(i.code)),
              ),
          ]),
        ],
        if (rs.isNotEmpty) ...[
          const Sec('Ranges'),
          Gap([
            for (final (pid, li) in rs) RangeRow(s.product(pid), li, withName: true),
          ]),
        ],
        if ((ps.isNotEmpty || loading || failed) && (rs.isNotEmpty || pw.isNotEmpty)) const Sec('Lenses'),
        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: LoaderLens(size: 90)),
          )
        else if (failed)
          NoteBox(
            kind: 'bad',
            margin: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Could not load your favorite lenses. Check the internet and try again.'),
                const SizedBox(height: 10),
                SBtn('Try again', onTap: () => ref.invalidate(wishlistProvider)),
              ],
            ),
          )
        else if (ps.isNotEmpty)
          Gap([
            for (final p in ps)
              RowCard(
                thumb: ThumbBox(child: ProductArt(p)),
                title: shortName(p),
                sub: [typeName[p.ptype], if (p.apiAvailable == false) 'Not available now'].whereType<String>().join(' · '),
                dim: p.apiAvailable == false,
                extra: [
                  if (s.showPrice && s.fromPrice(p) != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'From ${money(s.fromPrice(p)!)}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                      ),
                    ),
                ],
                onTap: () => s.openProduct(p.id),
                trailing: WishlistHeart(
                  p: p,
                  builder: (on, onTap) => IconBtn(Ic.heart, size: 19, filled: on, label: on ? 'Remove from favorites' : 'Save to favorites', onTap: onTap),
                ),
              ),
          ])
        else if (rs.isEmpty && pw.isEmpty)
          const EmptyState('Nothing saved yet', 'Tap the heart on any lens, on one of its ranges, or on a power you have added.'),
      ],
    );
  }
}
