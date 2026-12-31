import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Screens/Browse_Screen/Provider/creditHistoryProvider.dart';
import '../../Screens/Browse_Screen/Provider/subCustomersProvider.dart';
import '../../Screens/Home_Screen/Provider/cartListProvider.dart';
import '../../Screens/Home_Screen/Provider/deleteSavedProvider.dart';
import '../../Screens/Home_Screen/Provider/getSaveLetterProvider.dart';
import '../../Screens/Home_Screen/Provider/mediaProvider.dart';
import '../../Screens/Home_Screen/Provider/moveToCartProvider.dart';
import '../../Screens/Home_Screen/Provider/priceListProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/responseModel/SubCustomersResModel.dart';
import '../../core/Data/responseModel/creditHistoryResModel.dart';
import '../../core/Data/responseModel/mediaResModel.dart';
import '../../core/brands.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../art.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../media_popup.dart';
import '../sheets.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import 'browse_screens.dart' show BrandHero;
import 'parcel_screens.dart' show typeName;
import 'start_screens.dart' show PlayBadge;
export 'invoices_screen.dart';
export 'transactions_screen.dart';

Widget _miThumb(BuildContext context, String k) => ThumbBox(child: SvgIcon(Ic.mi[k]!, size: 24, color: context.c.ink2));

// ---------------------------------------------------------------- pre-orders

class _PreorderSavedForLaterSection extends ConsumerStatefulWidget {
  final AppState s;
  const _PreorderSavedForLaterSection({required this.s});

  @override
  ConsumerState<_PreorderSavedForLaterSection> createState() => _PreorderSavedForLaterSectionState();
}

class _PreorderSavedForLaterSectionState extends ConsumerState<_PreorderSavedForLaterSection> {
  final Set<String> _busyIds = {};
  final Set<String> _removedIds = {};

  Future<void> _moveToCart(String savedId) async {
    if (_busyIds.contains(savedId)) return;
    setState(() => _busyIds.add(savedId));
    try {
      final res = await ref.read(moveToCartProvider(savedId).future);
      if (!mounted) return;
      if (res.error == true) {
        setState(() => _busyIds.remove(savedId));
        widget.s.toast(res.message ?? 'Could not move to cart');
        return;
      }
      setState(() {
        _busyIds.remove(savedId);
        _removedIds.add(savedId);
      });
      ref.invalidate(getSaveLetterProvider);
      ref.invalidate(cartListProvider);
      widget.s.toast(res.message ?? 'Moved to cart');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyIds.remove(savedId));
      widget.s.toast('Could not move to cart');
    }
  }

  Future<void> _deleteSaved(String savedId) async {
    if (_busyIds.contains(savedId)) return;
    setState(() => _busyIds.add(savedId));
    try {
      final res = await ref.read(deleteSavedProvider(savedId).future);
      if (!mounted) return;
      if (res.error == true) {
        setState(() => _busyIds.remove(savedId));
        widget.s.toast(res.message ?? 'Could not remove saved item');
        return;
      }
      setState(() {
        _busyIds.remove(savedId);
        _removedIds.add(savedId);
      });
      ref.invalidate(getSaveLetterProvider);
      widget.s.toast(res.message ?? 'Removed from saved for later');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyIds.remove(savedId));
      widget.s.toast('Could not remove saved item');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final savedAsync = ref.watch(getSaveLetterProvider);
    final res = savedAsync.valueOrNull;

    if (savedAsync.isLoading && res == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoaderLens(size: 56),
              const SizedBox(height: 12),
              Text('Loading saved items...', style: TextStyle(fontSize: 13, color: c.ink2)),
            ],
          ),
        ),
      );
    }

    if (res == null) return const SizedBox.shrink();

    final items = (res.data?.list ?? const []).where((e) => e.id == null || !_removedIds.contains(e.id)).toList();
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgIcon(Ic.mi['preorder'] ?? Ic.rx, size: 36, color: c.ink2),
              const SizedBox(height: 12),
              Text(
                'No saved items yet',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Items you save for later from your cart will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.ink2),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Sec('Saved for later · ${items.length}', margin: const EdgeInsets.only(top: 10, bottom: 8)),
        Gap([
          for (final item in items)
            () {
              final savedId = item.id ?? '';
              final isBusy = savedId.isNotEmpty && _busyIds.contains(savedId);
              final orderLabel = (item.orderType ?? '').toLowerCase() == 'bulk' ? 'Bulk' : 'Parcel';
              final powerText = (item.power != null && item.power!.trim().isNotEmpty) ? item.power!.trim() : (item.rangeLabel ?? '');
              final qtyText = item.qty != null ? '${item.qty! % 1 == 0 ? item.qty!.toInt() : item.qty} ${item.qtyUnit ?? item.unit ?? ''}'.trim() : '';
              final subParts = [
                orderLabel,
                if (powerText.isNotEmpty) powerText,
                if (qtyText.isNotEmpty) qtyText,
              ];
              return Opacity(
                opacity: isBusy ? .55 : .85,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
                  child: Row(
                    children: [
                      ThumbBox(
                        w: 52,
                        h: 52,
                        child: (item.brandImage != null && item.brandImage!.isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item.brandImage!,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => SvgIcon(Ic.rx, size: 22, color: c.ink2),
                                ),
                              )
                            : SvgIcon(Ic.rx, size: 22, color: c.ink2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name ?? item.productCode ?? 'Saved item',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink),
                            ),
                            Text(
                              subParts.join(' · '),
                              style: TextStyle(fontSize: 11.5, color: c.ink2),
                            ),
                            const SizedBox(height: 4),
                            LinkBtn(
                              isBusy ? 'Moving...' : 'Move to cart',
                              size: 12.5,
                              onTap: isBusy || savedId.isEmpty ? () {} : () => _moveToCart(savedId),
                            ),
                          ],
                        ),
                      ),
                      if (isBusy)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                          ),
                        )
                      else
                        IconBtn(
                          Ic.trash,
                          size: 18,
                          label: 'Remove',
                          onTap: savedId.isEmpty ? () {} : () => _deleteSaved(savedId),
                        ),
                    ],
                  ),
                ),
              );
            }(),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
          child: Text(
            'Saved lines are not ordered. Stock is checked again when you move them back.',
            style: AppText.small(c),
          ),
        ),
      ],
    );
  }
}

ScreenView preorderScreen(BuildContext context, AppState s) {
  final soon = <(int pid, int li)>[];
  for (final p in s.catalog) {
    for (var i = 0; i < p.lines.length; i++) {
      if (p.lines[i].status == 'coming soon') soon.add((p.id, i));
    }
  }
  return ScreenView([
    const Hd('Save for later', right: BagBtn()),
    _PreorderSavedForLaterSection(s: s),
    if (s.pre.isNotEmpty) ...[
      Sec('Your pre-orders · ${s.pre.length}'),
      Gap([
        for (var i = 0; i < s.pre.length; i++)
          RowCard(
            thumb: ThumbBox(child: ProductArt(s.product(s.pre[i].pid), li: s.pre[i].li)),
            title: shortName(s.product(s.pre[i].pid)),
            sub: s.preTxt(s.pre[i]),
            extra: [if (s.pre[i].eta.isNotEmpty) Muted('Expected in ${s.pre[i].eta}')],
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pill('Pre-ordered', kind: 'warn'),
                IconBtn(Ic.trash, size: 19, label: 'Cancel pre-order', onTap: () => s.removePre(i)),
              ],
            ),
          ),
      ]),
    ],
    if (soon.isNotEmpty) Sec('Coming soon · ${soon.length} ranges'),
    Gap([
      for (final x in soon)
        () {
          final p = s.product(x.$1);
          final l = p.lines[x.$2];
          final done = s.pre.any((y) => y.pid == p.id && y.li == x.$2);
          return RowCard(
            thumb: ThumbBox(child: ProductArt(p)),
            title: shortName(p),
            sub: '${typeName[p.ptype]} · ${rg(l.range)}${l.dia != null ? ' · ${l.dia} mm' : ''}',
            extra: [if (l.price != null && s.showPrice) PriceLineText(price: money(s.logic.tier(l.price!)))],
            trailing: done ? const Pill('Pre-ordered', kind: 'warn') : SBtn('Pre-order', onTap: () => showPreorderSheet(context, p.id, x.$2)),
          );
        }(),
    ]),
  ]);
}

// ---------------------------------------------------------------- posters, videos, certificates

ScreenView postersScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Posters', right: BagBtn()),
      const Muted('Print-ready for your shop window, or share straight to WhatsApp.', margin: EdgeInsets.only(bottom: 12)),
      _ApiPostersGrid(s: s),
    ]);

class _ApiPostersGrid extends ConsumerWidget {
  final AppState s;
  const _ApiPostersGrid({required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return ref.watch(mediaProvider).when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: LoaderLens(size: 80)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text('Could not load posters and videos', style: TextStyle(fontSize: 13.5, color: c.ink2)),
                const SizedBox(height: 10),
                SBtn('Retry', onTap: () => ref.invalidate(mediaProvider)),
              ],
            ),
          ),
          data: (page) {
            final items = page.items.where((m) => !m.isVideo).toList();
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: EmptyState('No posters yet', 'New posters will appear here.'),
              );
            }
            return LayoutBuilder(
              builder: (context, cons) {
                final w = (cons.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final MediaItem m in items)
                      SizedBox(
                        width: w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Pressable(
                              onTap: () => m.isVideo ? showVideoPopup(context, m) : showPosterPopup(context, m),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: w,
                                  height: 240,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ColoredBox(
                                        color: c.sunk,
                                        child: (m.cover ?? '').trim().isNotEmpty
                                            ? Image.network(
                                                m.cover!.trim(),
                                                fit: BoxFit.cover,
                                                alignment: m.isVideo ? Alignment.center : Alignment.topCenter,
                                                errorBuilder: (_, __, ___) => const SizedBox(),
                                              )
                                            : const SizedBox(),
                                      ),
                                      if (m.isVideo) const Center(child: PlayBadge(size: 40)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if ((m.title ?? '').trim().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  m.title!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.ink),
                                ),
                              ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: SBtn(
                                    m.isVideo ? 'Play' : 'View',
                                    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                                    onTap: () => m.isVideo ? showVideoPopup(context, m) : showPosterPopup(context, m),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: SBtn(
                                    'Share',
                                    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                                    onTap: () => s.info('Opens WhatsApp share'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
  }
}

ScreenView videosScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Videos', right: BagBtn()),
      const _ApiVideosList(),
    ]);

class _ApiVideosList extends ConsumerWidget {
  const _ApiVideosList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return ref.watch(mediaProvider).when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: LoaderLens(size: 80)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text('Could not load videos', style: TextStyle(fontSize: 13.5, color: c.ink2)),
                const SizedBox(height: 10),
                SBtn('Retry', onTap: () => ref.invalidate(mediaProvider)),
              ],
            ),
          ),
          data: (page) {
            final items = page.items.where((m) => m.isVideo).toList();
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: EmptyState('No videos yet', 'New videos will appear here.'),
              );
            }
            return Gap([
              for (final MediaItem v in items)
                Pressable(
                  onTap: () => showVideoPopup(context, v),
                  child: Container(
                    padding: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 150,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColoredBox(
                                color: c.sunk,
                                child: (v.cover ?? '').trim().isNotEmpty
                                    ? Image.network(
                                        v.cover!.trim(),
                                        fit: BoxFit.cover,
                                        alignment: Alignment.center,
                                        errorBuilder: (_, __, ___) => const SizedBox(),
                                      )
                                    : const SizedBox(),
                              ),
                              const Center(child: PlayBadge(size: 44)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            (v.title ?? '').trim().isNotEmpty ? v.title!.trim() : 'Video',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ]);
          },
        );
  }
}

ScreenView certsScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Certificates', right: BagBtn()),
      const Muted('Show these to your customers. Vishal uploads the real documents; these titles are examples.', margin: EdgeInsets.only(bottom: 12)),
      Gap([
        for (final cert in s.content.certificates)
          RowCard(
            thumb: _miThumb(context, 'award'),
            title: cert.title,
            sub: cert.sub,
            trailing: SBtn('PDF', onTap: () => s.info('PDF downloads here')),
          ),
      ]),
    ]);

// ---------------------------------------------------------------- price list

ScreenView priceListScreen(BuildContext context, AppState s) {
  if (!s.showPrice) {
    return const ScreenView([Hd('Price list'), EmptyState('Prices are hidden', 'Your account orders through your distributor.')]);
  }
  return ScreenView([
    Hd(
      'Price list',
      //  right: LinkBtn('PDF', onTap: () => s.info('PDF downloads here') )
    ),
    // Muted('Your prices as a ${s.cust.tier}, per pair. Updated whenever Vishal changes the price file.', margin: const EdgeInsets.only(bottom: 10)),
    _PriceListBody(s: s),
  ]);
}

class _PriceListBody extends ConsumerStatefulWidget {
  final AppState s;
  const _PriceListBody({required this.s});

  @override
  ConsumerState<_PriceListBody> createState() => _PriceListBodyState();
}

class _PriceListBodyState extends ConsumerState<_PriceListBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(priceListProvider.notifier).fetchPriceList(brand: '');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = ref.watch(priceListProvider);

    final brandChips = state.brands.map((b) => b.name ?? '').where((n) => n.isNotEmpty).toList();

    // Group items by product name so the card design stays identical
    final grouped = <String, List<dynamic>>{};
    for (final item in state.items) {
      final key = '${item.product ?? item.productCode ?? 'Product'}||${item.lensType ?? ''}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (brandChips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Strip(
              bleed: false,
              children: [
                ChipBtn(
                  'All',
                  on: state.brand.isEmpty,
                  onTap: () => ref.read(priceListProvider.notifier).fetchPriceList(brand: ''),
                ),
                for (final x in brandChips)
                  ChipBtn(
                    x,
                    on: x == state.brand,
                    onTap: () => ref.read(priceListProvider.notifier).fetchPriceList(brand: x),
                  ),
              ],
            ),
          ),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: LoaderLens(size: 56)),
          )
        else if (state.error != null && state.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('Could not load price list.', style: TextStyle(fontSize: 13, color: c.ink2)),
            ),
          )
        else ...[
          for (final entry in grouped.entries)
            () {
              final items = entry.value;
              final first = items.first;
              return CardBox(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                radius: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      first.product ?? first.productCode ?? 'Product',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.ink),
                    ),
                    Text(
                      '${first.lensType ?? ''}${first.coating != null && first.coating!.isNotEmpty ? ' · ${first.coating}' : ''}',
                      style: TextStyle(fontSize: 12, color: c.ink2),
                    ),
                    const SizedBox(height: 8),
                    for (final l in items)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: c.line)),
                        ),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(fontSize: 12.5, color: c.ink, fontFeatures: kTabular),
                          child: Row(
                            children: [
                              Expanded(flex: 5, child: Text(rg(l.range ?? ''))),
                              Expanded(flex: 3, child: Text(l.diameter != null ? '${l.diameter} mm' : '')),
                              Expanded(
                                flex: 3,
                                child: l.priceOnRequest == true
                                    ? Text('On request', textAlign: TextAlign.right, style: TextStyle(color: c.ink2))
                                    : l.pricePerPair != null
                                        ? Text(money(l.pricePerPair!.round()), textAlign: TextAlign.right)
                                        : Text('soon', textAlign: TextAlign.right, style: TextStyle(color: c.ink2)),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }(),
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
              padding: const EdgeInsets.only(top: 8, bottom: 12),
              child: Center(
                child: SBtn(
                  'Load more',
                  onTap: () => ref.read(priceListProvider.notifier).loadMore(),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- money

/// Ledger: the live statement from GET /customer/credit-history.
ScreenView ledgerScreen(BuildContext context, AppState s) => ScreenView([LedgerView(s: s)]);

class LedgerView extends ConsumerStatefulWidget {
  final AppState s;
  const LedgerView({super.key, required this.s});

  @override
  ConsumerState<LedgerView> createState() => _LedgerViewState();
}

class _LedgerViewState extends ConsumerState<LedgerView> {
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (_pos != p) {
      _pos?.removeListener(_onScroll);
      _pos = p;
      _pos?.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final p = _pos;
    if (p != null && p.pixels >= p.maxScrollExtent - 200) {
      ref.read(creditHistoryProvider.notifier).loadMore();
    }
  }

  /// Rupees with paise when there are any: ₹37,078.50, ₹252.
  static String _rs(num n) {
    final neg = n < 0;
    final p = (n.abs() * 100).round();
    final f = p % 100;
    return '${neg ? '−' : ''}₹${indianGroup(p ~/ 100)}${f == 0 ? '' : '.${f.toString().padLeft(2, '0')}'}';
  }

  static const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// 23 Nov 2026 · 4:56 pm
  static String _when(DateTime? d) {
    if (d == null) return '';
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${d.day} ${_mon[d.month - 1]} ${d.year} · $h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'am' : 'pm'}';
  }

  static (String, String)? _status(String? st) {
    final v = (st ?? '').trim().toUpperCase();
    if (v.isEmpty) return null;
    final kind = switch (v) {
      'CANCELLED' || 'REJECTED' => 'bad',
      'DELIVERED' || 'COMPLETED' || 'DISPATCHED' => 'good',
      'AWAITING_STOCK' || 'PENDING' => 'warn',
      _ => 'n',
    };
    return (titlecase(v.replaceAll('_', ' ')), kind);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final st = ref.watch(creditHistoryProvider);
    final n = ref.read(creditHistoryProvider.notifier);
    final sum = st.summary;
    final limit = sum?.totalLimit ?? widget.s.cust.limit;
    final owed = sum?.outstanding ?? widget.s.cust.outstanding;
    final avail = sum?.currentBalance ?? (limit - owed);

    Widget entry(CreditHistoryItem r) {
      final debit = r.isDebit;
      final pill = _status(r.order?.status);
      final refNo = (r.referenceNumber ?? r.order?.orderNumber ?? '').trim();
      return CardBox(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (r.title ?? '').trim().isNotEmpty ? r.title!.trim() : (debit ? 'Bill' : 'Credit'),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [if (refNo.isNotEmpty) refNo, _when(r.date)].where((x) => x.isNotEmpty).join(' · '),
                    style: TextStyle(fontSize: 11.5, color: c.ink2),
                  ),
                  if (pill != null) ...[
                    const SizedBox(height: 6),
                    Pill(pill.$1, kind: pill.$2),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${debit ? '+' : '−'} ${_rs(r.amount ?? 0)}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: debit ? c.ink : c.good, fontFeatures: kTabular),
                ),
                if (r.outstanding != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Owed ${_rs(r.outstanding!)}',
                    style: TextStyle(fontSize: 11.5, color: c.ink2, fontFeatures: kTabular),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    final Widget body;
    if (st.isLoading && st.items.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: LoaderLens(size: 90)),
      );
    } else if (st.error != null && st.items.isEmpty) {
      body = NoteBox(
        kind: 'bad',
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(st.error!),
            const SizedBox(height: 10),
            SBtn('Try again', onTap: n.load),
          ],
        ),
      );
    } else if (st.items.isEmpty) {
      body = Muted(
        switch (st.type) {
          'DEBIT' => 'No bills yet.',
          'CREDIT' => 'No payments or credits yet.',
          _ => 'No entries yet.',
        },
        margin: const EdgeInsets.only(top: 24),
        align: TextAlign.center,
      );
    } else {
      body = Gap([
        for (final r in st.items) entry(r),
        if (st.isLoadMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
          )
        else if (st.hasNextPage)
          Center(child: SBtn('Load more', onTap: n.loadMore))
        else if (st.error != null)
          NoteBox.text(st.error!, kind: 'bad', margin: EdgeInsets.zero),
      ]);
    }

    final isInitialLoading = st.isLoading && st.items.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Hd('Ledger'),
        if (!isInitialLoading)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Seg(
              items: const [('ALL', 'All'), ('DEBIT', 'Bills'), ('CREDIT', 'Credits')],
              value: st.type ?? 'ALL',
              onTap: (v) => n.setType(v == 'ALL' ? null : v),
            ),
          ),
        body,
        if (!isInitialLoading)
          const Muted('+ bills raise what you owe. − payments and cancelled orders release credit.', margin: EdgeInsets.only(top: 10)),
      ],
    );
  }
}

ScreenView salesReportScreen(BuildContext context, AppState s) {
  final c = context.c;
  final months = s.content.months;
  final mx = months.map((m) => m.value).reduce((a, b) => a > b ? a : b);
  final tp = months.fold<int>(0, (a, m) => a + m.pairs), tv = months.fold<int>(0, (a, m) => a + m.value);
  final big = TextStyle(fontFamily: kSerif, fontSize: 28, fontWeight: FontWeight.w600, height: 1, color: c.ink, fontFeatures: kTabular);
  return ScreenView([
    Hd('Sales report', right: LinkBtn('PDF', onTap: () => s.info('PDF downloads here'))),
    const Muted('What your shop has bought from Vishal this financial year.', margin: EdgeInsets.only(bottom: 12)),
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 26,
        runSpacing: 10,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(indianGroup(tp), style: big),
              const Muted('pairs'),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(money(tv), style: big),
              const Muted('billed'),
            ],
          ),
        ],
      ),
    ),
    CardBox(
      radius: 14,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < months.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${(months[i].value / 100000).toStringAsFixed(1)}L',
                      style: TextStyle(fontSize: 10, color: c.ink2, fontFeatures: kTabular),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 26),
                      height: (months[i].value / mx * 96).roundToDouble(),
                      decoration: BoxDecoration(
                        color: c.navy,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(5), bottom: Radius.circular(2)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(months[i].month, style: TextStyle(fontSize: 11, color: c.ink2)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(1.3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1.4)},
        children: [
          TableRow(
            decoration: BoxDecoration(color: c.card2),
            children: [
              for (final h in const ['Month', 'Pairs', 'Value'])
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    h,
                    textAlign: h == 'Month' ? TextAlign.left : TextAlign.right,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.ink2),
                  ),
                ),
            ],
          ),
          for (final m in months)
            TableRow(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text('${m.month} 2026', style: TextStyle(fontSize: 12.5, color: c.ink)),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '${m.pairs}',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 12.5, color: c.ink, fontFeatures: kTabular),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    money(m.value),
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 12.5, color: c.ink, fontFeatures: kTabular),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
    const Muted('October is month to date.', margin: EdgeInsets.only(top: 8)),
  ]);
}

ScreenView analysisScreen(BuildContext context, AppState s) {
  final c = context.c;
  final m = s.content.months;
  List<Widget> bars(List<dynamic> a) => [
        for (final x in a)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(x.label as String, style: TextStyle(fontSize: 12.5, color: c.ink)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          Positioned.fill(child: ColoredBox(color: c.sunk)),
                          FractionallySizedBox(
                            widthFactor: (x.percent as int) / 100,
                            child: Container(
                              decoration: BoxDecoration(color: c.navy, borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 40,
                  child: Text(
                    '${x.percent}%',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                  ),
                ),
              ],
            ),
          ),
      ];
  return ScreenView([
    const Hd('Sales analysis'),
    const Muted('Share of your purchases by value, April to October.', margin: EdgeInsets.only(bottom: 12)),
    const HeadRow('By brand', top: 0),
    ...bars(s.content.byBrand),
    const HeadRow('By lens type'),
    ...bars(s.content.byLensType),
    const HeadRow('Most ordered powers'),
    Tots([for (final r in s.content.topPowers) TotRow(r.$1, '${r.$2} pairs')]),
    NoteBox.text('Sep was your best month: ${m[5].pairs} pairs, up ${((m[5].pairs / m[4].pairs - 1) * 100).round()}% on August.'),
  ]);
}

// ---------------------------------------------------------------- settings

/// Staff logins: the live list from GET /customer/sub-customers.
ScreenView staffLoginsScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Staff logins'),
      const Muted('Each login has its own mobile number and four switches. Vishal can set these too.', margin: EdgeInsets.only(bottom: 12)),
      StaffLoginsView(s: s),
    ]);

class StaffLoginsView extends ConsumerStatefulWidget {
  final AppState s;
  const StaffLoginsView({super.key, required this.s});

  @override
  ConsumerState<StaffLoginsView> createState() => _StaffLoginsViewState();
}

class _StaffLoginsViewState extends ConsumerState<StaffLoginsView> {
  static const _sw = ['Show prices', 'Show availability', 'Add to cart', 'Place order'];

  /// Switches changed on this screen, by sub-customer id, ahead of the next fetch.
  final Map<String, List<bool>> _local = {};

  /// Sub-customers with a save in flight; their switches wait for it.
  final Set<String> _busy = {};

  Future<void> _toggle(SubCustomer sc, int j) async {
    final id = sc.id ?? '';
    if (id.isEmpty || _busy.contains(id)) return;
    widget.s.sound.toggle();
    final next = List<bool>.of(_local[id] ?? staffSwitches(sc.permissions));
    next[j] = !next[j];
    final before = _local[id];
    setState(() {
      _local[id] = next;
      _busy.add(id);
    });
    try {
      await updateSubCustomer(ref.read(authServiceProvider), sc, next);
    } catch (e) {
      if (!mounted) return;
      setState(() => before == null ? _local.remove(id) : _local[id] = before);
      widget.s.toast(subCustomerErrorText(e, 'Could not save this change. Try again.'));
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  Future<void> _create(String name, String phone, List<bool> switches) async {
    await createSubCustomer(ref.read(authServiceProvider), name: name, phone: phone, switches: switches);
    if (!mounted) return;
    widget.s.sound.add();
    widget.s.toast('Staff login created for $name');
    ref.invalidate(subCustomersProvider);
  }

  void _openAdd() => showAddStaffLoginDialog(
        context,
        widget.s,
        onCreate: _create,
        errorText: (e) => subCustomerErrorText(e, 'Could not create this staff login. Try again.'),
      );

  Widget _card(SubCustomer sc) {
    final c = context.c;
    final id = sc.id ?? '';
    final on = _local[id] ?? staffSwitches(sc.permissions);
    final busy = _busy.contains(id);
    final name = (sc.name ?? '').trim().isNotEmpty ? sc.name!.trim() : 'Staff login';
    final (pill, kind) = !sc.isActive
        ? ('Inactive', 'bad')
        : on[3]
            ? ('Can place orders', 'good')
            : ('Cannot place orders', 'n');
    return CardBox(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
                    Text(staffPhoneText(sc.phone), style: TextStyle(fontSize: 12, color: c.ink2)),
                  ],
                ),
              ),
              Pill(pill, kind: kind),
            ],
          ),
          for (var j = 0; j < _sw.length; j++)
            TotRow(
              _sw[j],
              '',
              last: j == _sw.length - 1,
              labelWidget: Row(
                children: [
                  Expanded(child: Text(_sw[j], style: TextStyle(fontSize: 13.5, color: c.ink))),
                  Semantics(
                    label: '${_sw[j]} for $name',
                    toggled: on[j],
                    child: Opacity(
                      opacity: busy ? .6 : 1,
                      child: Toggle(on: on[j], onTap: id.isEmpty || busy ? null : () => _toggle(sc, j)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(subCustomersProvider);
    final Widget body = list.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: LoaderLens(size: 90)),
      ),
      error: (e, _) => NoteBox(
        kind: 'bad',
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subCustomerErrorText(e, 'Could not load staff logins.')),
            const SizedBox(height: 10),
            SBtn('Try again', onTap: () => ref.invalidate(subCustomersProvider)),
          ],
        ),
      ),
      data: (items) => items.isEmpty
          ? const Muted('No staff logins yet. Add one below.', margin: EdgeInsets.only(bottom: 12))
          : Column(children: [for (final sc in items) _card(sc)]),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body,
        Row(children: [Btn('Add a staff login', ghost: true, onTap: _openAdd)]),
      ],
    );
  }
}

ScreenView webLoginScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Web login'),
      const Muted(
        'Order from a computer with the same account. Your cart, orders and invoices are the same on both.',
        small: false,
        margin: EdgeInsets.only(bottom: 14),
      ),
      CardBox(
        padding: const EdgeInsets.all(16),
        child: Tots([TotRow('Website', s.content.webAddress), const TotRow('Login', 'Your mobile number'), const TotRow('Code', 'One-time code by SMS')]),
      ),
      const Muted('The web address is a placeholder until the domain is fixed.', margin: EdgeInsets.only(top: 12)),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Btn(
              'Copy web address',
              onTap: () {
                Clipboard.setData(ClipboardData(text: s.content.webAddress));
                s.info('Web address copied');
              },
            ),
          ],
        ),
      ),
    ]);

ScreenView languageScreen(BuildContext context, AppState s) {
  final c = context.c;
  return ScreenView([
    Hd(s.tr('Language')),
    Gap(gap: 8, [
      for (final x in const [('en', 'English', 'English'), ('hi', 'हिंदी', 'Hindi')])
        RadioCard(
          on: s.lang == x.$1,
          onTap: () => s.setLang(x.$1),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${x.$2}\n',
                  style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                ),
                TextSpan(
                  text: x.$3,
                  style: TextStyle(fontSize: 12, color: c.ink2),
                ),
              ],
            ),
          ),
        ),
    ]),
    const Muted(
      'In this model Hindi covers the menu, tab bar and home screen; the full app is translated in the build (Q52).',
      margin: EdgeInsets.only(top: 12),
    ),
  ]);
}

// ---------------------------------------------------------------- help

ScreenView contactScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Contact us'),
      const Display("We're here to help", margin: EdgeInsets.only(top: 4, bottom: 14)),
      Gap([
        for (final r in const [
          ('phone', 'Call the order desk', 'Mon to Sat, 10 am to 7 pm', 'Calls the order desk'),
          ('swap', 'WhatsApp group', 'For quick questions and photos', 'Opens WhatsApp share'),
          ('help', 'Raise a support ticket', 'For app problems; we reply the same day', 'Opens a support ticket'),
          ('team', 'Remote help', 'Our team connects only after your staff approve it', 'Remote help starts only after your staff approve it'),
        ])
          RowCard(thumb: _miThumb(context, r.$1), title: r.$2, sub: r.$3, chevron: true, onTap: () => s.info(r.$4)),
      ]),
      const Muted('Phone numbers and address come from Vishal Optical before launch.', margin: EdgeInsets.only(top: 12)),
    ]);

class _Details extends StatefulWidget {
  final String q, a;
  final bool open;
  const _Details(this.q, this.a, {this.open = false});
  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  late bool open = widget.open;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CardBox(
      radius: 14,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => open = !open),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AnimatedRotation(
                  turns: open ? .25 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: Text('▸ ', style: TextStyle(color: c.ink)),
                ),
                Expanded(
                  child: Text(
                    widget.q,
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: c.ink),
                  ),
                ),
              ],
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(widget.a, style: TextStyle(fontSize: 13, color: c.ink2)),
              ),
          ],
        ),
      ),
    );
  }
}

ScreenView faqScreen(BuildContext context, AppState s) =>
    ScreenView([const Hd('FAQ'), for (var i = 0; i < s.content.faqs.length; i++) _Details(s.content.faqs[i].q, s.content.faqs[i].a, open: i == 0)]);

ScreenView aboutScreen(BuildContext context, AppState s) => ScreenView([
      Bleed(
        child: BrandHero(image: 'vishal2_face', title: 'Vishal Optical Co.', sub: 'Prescription lenses, wholesale', onBack: s.back),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          'Vishal Optical supplies prescription lenses to optical shops: single vision, KT and progressive, across ${s.brands.length} brands and ${s.catalog.length} products.',
        ),
      ),
      const Muted('Vishal Optical supplies the final text and photos.', margin: EdgeInsets.only(top: 12)),
    ]);

ScreenView termsScreen(BuildContext context, AppState s) => ScreenView([
      const Hd('Terms and conditions'),
      for (final t in s.content.terms) _Details(t.$1, t.$2, open: true),
      const Muted('Draft wording for the model; Vishal Optical approves the final terms.'),
    ]);
