// import 'dart:ui' as ui;

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../Screens/Browse_Screen/Provider/getProfileProvider.dart';
// import '../Screens/Browse_Screen/Provider/wishlistProvider.dart';
// import '../Screens/Home_Screen/Provider/NotificationUnreadCountProvider.dart';
// import '../Screens/Home_Screen/Provider/NotificationsProvider.dart';
// import '../Screens/Home_Screen/Provider/OrderListProvider.dart';
// import '../Screens/Home_Screen/Provider/brandsProvider.dart';
// import '../Screens/Home_Screen/Provider/cartListProvider.dart';
// import '../Screens/Home_Screen/Provider/cartSyncProvider.dart';
// import '../Screens/Home_Screen/Provider/catalogProvider.dart';
// import '../Screens/Home_Screen/Provider/getSaveLetterProvider.dart';
// import '../Screens/Home_Screen/Provider/mediaProvider.dart';
// import '../Screens/Home_Screen/Provider/productDetailsProvider.dart';
// import '../Screens/Home_Screen/Provider/rangesProvider.dart';

// import '../state/app_scope.dart';
// import 'drawer.dart';
// import 'icons.dart';
// import 'lens3d.dart';
// import 'screens/registry.dart';
// import 'theme.dart';
// import 'widgets.dart';

// /// What a screen draws: its blocks (each padded 18 px unless [Bleed]), and the
// /// optional footer bar of buttons.
// class ScreenView {
//   final List<Widget> blocks;
//   final Widget? foot;
//   final bool bleed; // the whole screen runs edge to edge (welcome)
//   final bool scroll;
//   const ScreenView(this.blocks, {this.foot, this.bleed = false, this.scroll = true});
// }

// /// The app frame: current screen, footer, floating tab bar, toast, loader,
// /// and the side menu.
// class AppShell extends ConsumerStatefulWidget {
//   const AppShell({super.key});

//   static const tabH = 66.0;

//   @override
//   ConsumerState<AppShell> createState() => _AppShellState();
// }

// class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
//   String? _lastScreen;
//   DateTime? _profileAt;

//   static bool _inApp(String screen) => screen != 'login' && screen != 'welcome' && screen != 'loading';

//   /// Reads the profile again (permissions, credit). Not on every screen: at most once a minute, and always when
//   /// the app comes back to the front.
//   void _refreshProfile({bool now = false}) {
//     final at = _profileAt;
//     if (!now && at != null && DateTime.now().difference(at) < const Duration(minutes: 1)) return;
//     _profileAt = DateTime.now();
//     ref.invalidate(getProfileProvider);
//   }

//   /// Brands and posters stay loaded while the app is open; if they could not be loaded (no internet when the app
//   /// was opened) they are asked for again when Home opens.
//   void _retryFailed() {
//     if (ref.exists(brandsProvider) && ref.read(brandsProvider).hasError) ref.invalidate(brandsProvider);
//     if (ref.exists(mediaProvider) && ref.read(mediaProvider).hasError) ref.invalidate(mediaProvider);
//   }

//   /// After Sign out: what was loaded for this customer is thrown away, so the next one never sees it.
//   void _forgetCustomer() {
//     clearCartSync();
//     _profileAt = null;
//     for (final p in <ProviderOrFamily>[
//       cartListProvider,
//       getSaveLetterProvider,
//       getProfileProvider,
//       wishlistProvider,
//       brandsProvider,
//       catalogProvider,
//       lensOptionsProvider,
//       lensResultsProvider,
//       filteredLensCatalogProvider,
//       bulkCatalogProvider,
//       brandCatalogProvider,
//       brandTypeCountsProvider,
//       rangesProvider,
//       rangeProductsProvider,
//       mediaProvider,
//       productDetailsProvider,
//       orderListProvider,
//       notificationsProvider,
//       notificationUnreadCountProvider,
//     ]) {
//       ref.invalidate(p);
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed && mounted) {
//       final s = AppScope.read(context);
//       if (_inApp(s.screen)) {
//         _refreshProfile(now: true);
//         ref.invalidate(cartListProvider);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final s = AppScope.of(context);
//     if (_lastScreen != s.screen) {
//       final from = _lastScreen;
//       _lastScreen = s.screen;
//       Future.microtask(() {
//         if (!mounted) return;
//         if (_inApp(s.screen)) {
//           _refreshProfile(now: from == 'login');
//           if (s.screen == 'home' || s.screen == 'brands') _retryFailed();
//           // the cart opens with what the phone has, and the server's cart is read again behind it
//           if (s.screen == 'cart' && !s.anyBusy) ref.invalidate(cartListProvider);
//         } else if (from != null && _inApp(from)) {
//           _forgetCustomer();
//         }
//       });
//     }
//     if (_inApp(s.screen)) {
//       // One place keeps the phone's cart the same as the server's, whichever screen changed it.
//       ref.listen(cartListProvider, (_, next) {
//         final res = next.valueOrNull;
//         if (next.isLoading || next.hasError || res == null || res.error) return;
//         syncCartFromApi(s, res.data.items);
//       });
//       ref.listen(getProfileProvider, (_, next) {
//         final d = next.valueOrNull?.data;
//         if (next.isLoading || d == null) return;
//         s.applyProfileCustomer(
//           name: d.companyName?.trim().isNotEmpty == true ? d.companyName : d.name,
//           tier: d.pricingTier,
//           limit: d.creditLimit ?? d.totalLimit,
//           outstanding: d.outstanding,
//         );
//       });
//     }
//     final c = context.c;
//     final tab = s.activeTab;
//     final view = buildScreen(context, s);

//     Widget body;
//     if (view.bleed) {
//       body = view.blocks.first;
//     } else {
//       final children = [
//         for (final b in view.blocks) b is Bleed || (b is Strip && b.bleed) ? b : Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: b),
//       ];
//       final safeBottom = MediaQuery.paddingOf(context).bottom;
//       body = view.scroll
//           ? ListView(
//               key: PageStorageKey('${s.screen}#${s.viewEpoch}'),
//               padding: EdgeInsets.only(top: 4, bottom: 22 + (tab != null ? AppShell.tabH + safeBottom : (view.foot == null ? safeBottom : 0))),
//               children: children,
//             )
//           : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
//     }

//     final darkIcons = !c.dark && !view.bleed;
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: (darkIcons ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light).copyWith(
//         statusBarColor: Colors.transparent,
//         systemNavigationBarColor: c.paper,
//         systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
//       ),
//       child: Listener(
//         // 3 Nov: any touch counts as activity (stops the cart nudge, starts its 5 minutes again)
//         onPointerDown: (_) => s.activity(),
//         behavior: HitTestBehavior.translucent,
//         child: PopScope(
//           canPop: s.screen == 'welcome' || (s.screen == 'home' && s.hist.isEmpty),
//           onPopInvokedWithResult: (didPop, _) {
//             if (didPop) return;
//             if (s.drawerOpen) {
//               s.closeDrawer();
//             } else if (s.loader == null && !s.adding) {
//               s.back();
//             }
//           },
//           child: Scaffold(
//             backgroundColor: c.paper,
//             resizeToAvoidBottomInset: true,
//             body: Stack(
//               children: [
//                 Positioned.fill(
//                   child: SafeArea(
//                     top: !view.bleed,
//                     bottom: false,
//                     child: Column(
//                       children: [
//                         Expanded(
//                           child: KeyedSubtree(key: ValueKey('${s.screen}#${s.viewEpoch}'), child: body),
//                         ),
//                         if (view.foot != null)
//                           Container(
//                             color: c.paper,
//                             padding: EdgeInsets.fromLTRB(18, 10, 18, 14 + (tab == null ? MediaQuery.paddingOf(context).bottom : 0)),
//                             margin: EdgeInsets.only(bottom: tab != null ? AppShell.tabH + MediaQuery.paddingOf(context).bottom : 0),
//                             child: Row(children: [view.foot!]),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 if (tab != null) Positioned(left: 0, right: 0, bottom: 0, child: _TabBar(active: tab)),
//                 if (s.toastMsg != null)
//                   Positioned(
//                     left: 18,
//                     right: 18,
//                     bottom: (tab != null ? AppShell.tabH + 12 : 16) + MediaQuery.paddingOf(context).bottom,
//                     child: _Toast(key: ValueKey(s.toastId), text: s.toastMsg!),
//                   ),
//                 const Positioned.fill(child: ConfettiLayer()),
//                 // Add to cart: the button itself shows the loader; nothing else can be tapped until it ends
//                 if (s.adding) const Positioned.fill(child: AbsorbPointer(child: SizedBox.expand())),
//                 if (s.loader != null) Positioned.fill(child: _Loader(text: s.loader!.text)),
//                 const Positioned.fill(child: SideMenu()),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _TabBar extends StatelessWidget {
//   final String active;
//   const _TabBar({required this.active});
//   @override
//   Widget build(BuildContext context) {
//     final s = AppScope.of(context);
//     final c = context.c;
//     const tabs = [('home', 'Home', Ic.home), ('shop', 'Shop', Ic.bag), ('orders', 'Orders', Ic.orders), ('account', 'Account', Ic.account)];
//     return ClipRect(
//       child: BackdropFilter(
//         filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
//         child: Container(
//           decoration: BoxDecoration(
//             color: c.glass,
//             border: Border(top: BorderSide(color: c.glassLine)),
//           ),
//           padding: EdgeInsets.fromLTRB(10, 8, 10, 14 + MediaQuery.paddingOf(context).bottom),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               for (final t in tabs)
//                 Semantics(
//                   button: true,
//                   selected: active == t.$1,
//                   child: GestureDetector(
//                     behavior: HitTestBehavior.opaque,
//                     onTap: () => s.tab(t.$1),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           SvgIcon(t.$3, size: 21, color: active == t.$1 ? c.ink : c.mute),
//                           const SizedBox(height: 3),
//                           Text(
//                             s.tr(t.$2),
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: active == t.$1 ? c.ink : c.mute,
//                               fontWeight: active == t.$1 ? FontWeight.w600 : FontWeight.w400,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _Toast extends StatelessWidget {
//   final String text;
//   const _Toast({super.key, required this.text});
//   @override
//   Widget build(BuildContext context) {
//     final c = context.c;
//     return Semantics(
//       liveRegion: true,
//       child: Material(
//         color: Colors.transparent,
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
//           decoration: BoxDecoration(
//             color: c.navy,
//             borderRadius: BorderRadius.circular(14),
//             boxShadow: [BoxShadow(color: c.shade, blurRadius: 40, offset: const Offset(0, 18), spreadRadius: -14)],
//           ),
//           child: Text(text, style: TextStyle(fontSize: 13, color: c.onNavy)),
//         ),
//       ),
//     );
//   }
// }

// /// The loader: the glass lens spinning over a soft paper veil, with one line
// /// saying what is happening. In the real app it shows only while waiting for the server.
// class _Loader extends StatefulWidget {
//   final String text;
//   const _Loader({required this.text});
//   @override
//   State<_Loader> createState() => _LoaderState();
// }

// class _LoaderState extends State<_Loader> with SingleTickerProviderStateMixin {
//   late final AnimationController _dots = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
//   @override
//   void dispose() {
//     _dots.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = context.c;
//     final reduced = MediaQuery.of(context).disableAnimations;
//     return Semantics(
//       liveRegion: true,
//       label: widget.text,
//       child: TweenAnimationBuilder<double>(
//         tween: Tween(begin: 0, end: 1),
//         duration: const Duration(milliseconds: 180),
//         builder: (context, o, child) => Opacity(opacity: o, child: child),
//         child: ClipRect(
//           child: BackdropFilter(
//             filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
//             child: Container(
//               color: c.paper.withValues(alpha: .88),
//               alignment: Alignment.center,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const LoaderLens(),
//                   const SizedBox(height: 4),
//                   AnimatedBuilder(
//                     animation: _dots,
//                     builder: (context, _) {
//                       final n = reduced ? -1 : (_dots.value * 4).floor() % 4;
//                       final dots = n < 0 ? '…' : '.' * n;
//                       return Text.rich(
//                         TextSpan(
//                           children: [
//                             TextSpan(text: widget.text),
//                             TextSpan(text: dots.padRight(3, ' ')),
//                           ],
//                         ),
//                         style: TextStyle(fontSize: 13, color: c.ink2, letterSpacing: .13),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/AuthService/AuthServiceProvider.dart';
import '../core/Data/responseModel/getProfileResModel.dart' as profile_res;
import '../Screens/Browse_Screen/Provider/getProfileProvider.dart';
import '../Screens/Browse_Screen/Provider/wishlistProvider.dart';
import '../Screens/Home_Screen/Provider/NotificationUnreadCountProvider.dart';
import '../Screens/Home_Screen/Provider/NotificationsProvider.dart';
import '../Screens/Home_Screen/Provider/OrderListProvider.dart';
import '../Screens/Home_Screen/Provider/brandsProvider.dart';
import '../Screens/Home_Screen/Provider/cartListProvider.dart';
import '../Screens/Home_Screen/Provider/cartSyncProvider.dart';
import '../Screens/Home_Screen/Provider/catalogProvider.dart';
import '../Screens/Home_Screen/Provider/getSaveLetterProvider.dart';
import '../Screens/Home_Screen/Provider/mediaProvider.dart';
import '../Screens/Home_Screen/Provider/productDetailsProvider.dart';
import '../Screens/Home_Screen/Provider/rangesProvider.dart';

import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'drawer.dart';
import 'icons.dart';
import 'lens3d.dart';
import 'screens/registry.dart';
import 'theme.dart';
import 'widgets.dart';

/// What a screen draws: its blocks (each padded 18 px unless [Bleed]), and the
/// optional footer bar of buttons.
class ScreenView {
  final List<Widget> blocks;
  final Widget? foot;
  final bool bleed; // the whole screen runs edge to edge (welcome)
  final bool scroll;
  const ScreenView(this.blocks, {this.foot, this.bleed = false, this.scroll = true});
}

/// The app frame: current screen, footer, floating tab bar, toast, loader,
/// and the side menu.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  static const tabH = 66.0;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  String? _lastScreen;
  DateTime? _profileAt;

  /// Staff logins only: the owner can change what this login may do at any time, so it is read again every
  /// [_staffEvery] while the app is open, and on each screen change. (For the very same second the server would
  /// have to send a push notification.)
  static const _staffEvery = Duration(seconds: 10);
  Timer? _staffTimer;
  DateTime? _staffAt;
  bool _staffBusy = false;
  bool _front = true;

  static bool _inApp(String screen) => screen != 'login' && screen != 'welcome' && screen != 'loading';

  /// Reads the profile again (permissions, credit). Not on every screen: at most once a minute, and always when
  /// the app comes back to the front.
  void _refreshProfile({bool now = false}) {
    final at = _profileAt;
    if (!now && at != null && DateTime.now().difference(at) < const Duration(minutes: 1)) return;
    _profileAt = DateTime.now();
    ref.invalidate(getProfileProvider);
  }

  void _applyPermissions(AppState s, profile_res.Data? d) {
    final p = d?.permissions ?? d?.subcustomerPermissions;
    if (p == null) return;
    final couldSeePrice = s.showPrice;
    final changed = s.applyProfilePermissions(
      allowOrder: p.allowOrder,
      allowCart: p.allowCart,
      showQuantity: p.showQuantity,
      hidePrice: p.hidePrice,
      checkoutAs: p.checkoutAs,
    );
    // The lists already loaded may have come without prices (or with them): they are read again.
    if (changed && couldSeePrice != s.showPrice) {
      for (final x in <ProviderOrFamily>[
        lensOptionsProvider,
        lensResultsProvider,
        filteredLensCatalogProvider,
        bulkCatalogProvider,
        brandCatalogProvider,
        rangesProvider,
        rangeProductsProvider,
        productDetailsProvider,
        wishlistProvider,
        cartListProvider,
        orderListProvider,
      ]) {
        ref.invalidate(x);
      }
    }
  }

  /// Reads this staff login's permissions. Nothing on screen shows a loader; a failed call is tried again next time.
  Future<void> _checkStaff() async {
    if (!mounted || !_front || _staffBusy) return;
    final s = AppScope.read(context);
    if (!_inApp(s.screen) || s.persona == 'owner' || !s.signedIn) return;
    final at = _staffAt;
    if (at != null && DateTime.now().difference(at) < const Duration(seconds: 2)) return;
    _staffAt = DateTime.now();
    _staffBusy = true;
    try {
      final res = await ref.read(authServiceProvider).getProfileData();
      if (!mounted || !_inApp(s.screen) || s.persona == 'owner') return;
      _applyPermissions(s, res.data);
    } catch (_) {
    } finally {
      _staffBusy = false;
    }
  }

  /// Brands and posters stay loaded while the app is open; if they could not be loaded (no internet when the app
  /// was opened) they are asked for again when Home opens.
  void _retryFailed() {
    if (ref.exists(brandsProvider) && ref.read(brandsProvider).hasError) ref.invalidate(brandsProvider);
    if (ref.exists(mediaProvider) && ref.read(mediaProvider).hasError) ref.invalidate(mediaProvider);
  }

  /// After Sign out: what was loaded for this customer is thrown away, so the next one never sees it.
  void _forgetCustomer() {
    clearCartSync();
    _profileAt = null;
    for (final p in <ProviderOrFamily>[
      cartListProvider,
      getSaveLetterProvider,
      getProfileProvider,
      wishlistProvider,
      brandsProvider,
      catalogProvider,
      lensOptionsProvider,
      lensResultsProvider,
      filteredLensCatalogProvider,
      bulkCatalogProvider,
      brandCatalogProvider,
      brandTypeCountsProvider,
      rangesProvider,
      rangeProductsProvider,
      mediaProvider,
      productDetailsProvider,
      orderListProvider,
      notificationsProvider,
      notificationUnreadCountProvider,
    ]) {
      ref.invalidate(p);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _staffTimer = Timer.periodic(_staffEvery, (_) => _checkStaff());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _staffTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _front = state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;
    if (state == AppLifecycleState.resumed && mounted) {
      final s = AppScope.read(context);
      if (_inApp(s.screen)) {
        _refreshProfile(now: true);
        ref.invalidate(cartListProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (_lastScreen != s.screen) {
      final from = _lastScreen;
      _lastScreen = s.screen;
      Future.microtask(() {
        if (!mounted) return;
        if (_inApp(s.screen)) {
          _refreshProfile(now: from == 'login');
          _checkStaff();
          if (s.screen == 'home' || s.screen == 'brands') _retryFailed();
          // the cart opens with what the phone has, and the server's cart is read again behind it
          if (s.screen == 'cart' && !s.anyBusy) ref.invalidate(cartListProvider);
        } else if (from != null && _inApp(from)) {
          _forgetCustomer();
        }
      });
    }
    if (_inApp(s.screen)) {
      // One place keeps the phone's cart the same as the server's, whichever screen changed it.
      ref.listen(cartListProvider, (_, next) {
        final res = next.valueOrNull;
        if (next.isLoading || next.hasError || res == null || res.error) return;
        syncCartFromApi(s, res.data.items);
      });
      ref.listen(getProfileProvider, (_, next) {
        final d = next.valueOrNull?.data;
        if (next.isLoading || d == null) return;
        s.applyProfileCustomer(
          name: d.companyName?.trim().isNotEmpty == true ? d.companyName : d.name,
          tier: d.pricingTier,
          limit: d.creditLimit ?? d.totalLimit,
          outstanding: d.outstanding,
        );
        _applyPermissions(s, d);
      });
    }
    final c = context.c;
    final tab = s.activeTab;
    final view = buildScreen(context, s);

    Widget body;
    if (view.bleed) {
      body = view.blocks.first;
    } else {
      final children = [
        for (final b in view.blocks) b is Bleed || (b is Strip && b.bleed) ? b : Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: b),
      ];
      final safeBottom = MediaQuery.paddingOf(context).bottom;
      body = view.scroll
          ? ListView(
              key: PageStorageKey('${s.screen}#${s.viewEpoch}'),
              padding: EdgeInsets.only(top: 4, bottom: 22 + (tab != null ? AppShell.tabH + safeBottom : (view.foot == null ? safeBottom : 0))),
              children: children,
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    }

    final darkIcons = !c.dark && !view.bleed;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (darkIcons ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: c.paper,
        systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
      ),
      child: Listener(
        // 3 Nov: any touch counts as activity (stops the cart nudge, starts its 5 minutes again)
        onPointerDown: (_) => s.activity(),
        behavior: HitTestBehavior.translucent,
        child: PopScope(
          canPop: s.screen == 'welcome' || (s.screen == 'home' && s.hist.isEmpty),
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (s.drawerOpen) {
              s.closeDrawer();
            } else if (s.loader == null && !s.adding) {
              s.back();
            }
          },
          child: Scaffold(
            backgroundColor: c.paper,
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                Positioned.fill(
                  child: SafeArea(
                    top: !view.bleed,
                    bottom: false,
                    child: Column(
                      children: [
                        Expanded(
                          child: KeyedSubtree(key: ValueKey('${s.screen}#${s.viewEpoch}'), child: body),
                        ),
                        if (view.foot != null)
                          Container(
                            color: c.paper,
                            padding: EdgeInsets.fromLTRB(18, 10, 18, 14 + (tab == null ? MediaQuery.paddingOf(context).bottom : 0)),
                            margin: EdgeInsets.only(bottom: tab != null ? AppShell.tabH + MediaQuery.paddingOf(context).bottom : 0),
                            child: Row(children: [view.foot!]),
                          ),
                      ],
                    ),
                  ),
                ),
                if (tab != null) Positioned(left: 0, right: 0, bottom: 0, child: _TabBar(active: tab)),
                if (s.toastMsg != null)
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: (tab != null ? AppShell.tabH + 12 : 16) + MediaQuery.paddingOf(context).bottom,
                    child: _Toast(key: ValueKey(s.toastId), text: s.toastMsg!),
                  ),
                const Positioned.fill(child: ConfettiLayer()),
                // Add to cart: the button itself shows the loader; nothing else can be tapped until it ends
                if (s.adding) const Positioned.fill(child: AbsorbPointer(child: SizedBox.expand())),
                if (s.loader != null) Positioned.fill(child: _Loader(text: s.loader!.text)),
                const Positioned.fill(child: SideMenu()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final String active;
  const _TabBar({required this.active});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = context.c;
    const tabs = [('home', 'Home', Ic.home), ('shop', 'Shop', Ic.bag), ('orders', 'Orders', Ic.orders), ('account', 'Account', Ic.account)];
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            color: c.glass,
            border: Border(top: BorderSide(color: c.glassLine)),
          ),
          padding: EdgeInsets.fromLTRB(10, 8, 10, 14 + MediaQuery.paddingOf(context).bottom),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final t in tabs)
                Semantics(
                  button: true,
                  selected: active == t.$1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => s.tab(t.$1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgIcon(t.$3, size: 21, color: active == t.$1 ? c.ink : c.mute),
                          const SizedBox(height: 3),
                          Text(
                            s.tr(t.$2),
                            style: TextStyle(
                              fontSize: 11,
                              color: active == t.$1 ? c.ink : c.mute,
                              fontWeight: active == t.$1 ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toast extends StatelessWidget {
  final String text;
  const _Toast({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: c.navy,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: c.shade, blurRadius: 40, offset: const Offset(0, 18), spreadRadius: -14)],
          ),
          child: Text(text, style: TextStyle(fontSize: 13, color: c.onNavy)),
        ),
      ),
    );
  }
}

/// The loader: the glass lens spinning over a soft paper veil, with one line
/// saying what is happening. In the real app it shows only while waiting for the server.
class _Loader extends StatefulWidget {
  final String text;
  const _Loader({required this.text});
  @override
  State<_Loader> createState() => _LoaderState();
}

class _LoaderState extends State<_Loader> with SingleTickerProviderStateMixin {
  late final AnimationController _dots = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  @override
  void dispose() {
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final reduced = MediaQuery.of(context).disableAnimations;
    return Semantics(
      liveRegion: true,
      label: widget.text,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 180),
        builder: (context, o, child) => Opacity(opacity: o, child: child),
        child: ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(
              color: c.paper.withValues(alpha: .88),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 4),
                  AnimatedBuilder(
                    animation: _dots,
                    builder: (context, _) {
                      final n = reduced ? -1 : (_dots.value * 4).floor() % 4;
                      final dots = n < 0 ? '…' : '.' * n;
                      return Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: widget.text),
                            TextSpan(text: dots.padRight(3, ' ')),
                          ],
                        ),
                        style: TextStyle(fontSize: 13, color: c.ink2, letterSpacing: .13),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
