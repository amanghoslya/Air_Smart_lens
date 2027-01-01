import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/RxOrderProvider.dart';
import '../../Screens/Home_Screen/Provider/addToCartProvider.dart' show postCartItems;
import '../../Screens/Home_Screen/Provider/powerProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/BodyModel/AddToCartBodyModel.dart';
import '../../core/Data/BodyModel/RxRequestBodyModel.dart' as rx_body;
import '../../core/Data/responseModel/RxOrderResModel.dart' as rx_res;
import '../../core/format.dart';
import '../../core/models.dart';
import '../../state/app_state.dart';
import '../art.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import 'order_screens.dart' show OrdersScreenWidget;
import 'parcel_screens.dart' show sendToCart, typeName;

/// RX orders are progressive only: the RX progressive made at the lab to the
/// customer's power. Below, the shop's RX orders and their lab stage.
ScreenView rxHomeScreen(BuildContext context, AppState s) {
  final c = context.c;
  // the demo's lens and price; a signed-in customer sees the lab lens and its price once the power is set
  final rxp = s.signedIn ? null : s.catalog.where((p) => p.rx).firstOrNull;
  final pr = rxp != null ? s.fromPrice(rxp) : null;
  return ScreenView([
    Hd(s.tr('RX order'), right: const BagBtn()),
    Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RX progressive, made at the lab.',
            style: TextStyle(fontFamily: kSerif, fontSize: 21, fontWeight: FontWeight.w600, height: 1.15, color: c.ink),
          ),
          const SizedBox(height: 6),
          Text(
            "For progressive powers we don't stock. Made to your power: sphere 0 to ±2.00, cylinder up to 2.00 at any axis (made in 10° steps), ADD +1.00 to +3.00. RX lenses take a few working days.",
            style: TextStyle(fontSize: 12.5, color: c.ink2),
          ),
        ],
      ),
    ),
    if (rxp != null)
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: RowCard(
          thumb: ThumbBox(child: ProductArt(rxp)),
          title: shortName(rxp),
          sub: rxp.name,
          extra: [if (pr != null && s.showPrice) PriceLineText(price: money(pr))],
        ),
      ),
    Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(children: [Btn('Enter the RX power', onTap: () => s.rxType(LensType.prog))]),
    ),
    _RxHomeOrdersSection(s: s),
  ]);
}

class _RxHomeOrdersSection extends ConsumerWidget {
  final AppState s;
  const _RxHomeOrdersSection({required this.s});

  String _lineText(rx_res.Line l) {
    final parts = <String>[
      if (l.eye != null && l.eye!.isNotEmpty) l.eye!.toUpperCase(),
      if (l.sph != null) 'SPH ${fmt(l.sph!)}',
      if (l.cyl != null) 'CYL ${fmt(l.cyl!)}',
      if (l.axis != null) 'AXIS ${l.axis}°',
      if (l.add != null) 'ADD +${l.add! % 1 == 0 ? l.add!.toInt() : l.add}',
      if (l.pairs != null) '${l.pairs} pair${l.pairs == 1 ? '' : 's'}',
    ];
    return parts.join(' · ');
  }

  String _dateText(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _pillKind(String? statusKey) {
    final k = (statusKey ?? '').toLowerCase();
    if (k.contains('complete') || k.contains('deliver') || k.contains('confirm') || k.contains('approv')) return 'ok';
    if (k.contains('cancel') || k.contains('reject')) return 'bad';
    return 'warn';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final rxAsync = ref.watch(rxOrdersProvider);

    void openAll() {
      OrdersScreenWidget.startOnRx = true;
      s.go('orders');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeadRow(
          'Your RX orders',
          right: LinkBtn('View all', onTap: openAll),
        ),
        rxAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: LoaderLens(size: 56)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text('Failed to load RX orders', style: TextStyle(fontSize: 13, color: c.ink2)),
                const SizedBox(height: 8),
                SBtn('Retry', onTap: () => ref.invalidate(rxOrdersProvider)),
              ],
            ),
          ),
          data: (res) {
            final requests = res.data?.requests ?? const <rx_res.Request>[];
            if (requests.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: EmptyState('No RX orders yet', 'Your RX orders will appear here.'),
              );
            }
            final latest = requests.take(2).toList();
            return Gap([
              for (final req in latest)
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              (req.requestNumber?.trim().isNotEmpty == true) ? req.requestNumber! : (req.id ?? 'RX Order'),
                              style: TextStyle(fontWeight: FontWeight.w600, color: c.ink),
                            ),
                          ),
                          if (req.status != null && req.status!.trim().isNotEmpty) Pill(req.status!, kind: _pillKind(req.statusKey)),
                        ],
                      ),
                      if (req.createdAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(_dateText(req.createdAt), style: TextStyle(fontSize: 11.5, color: c.mute)),
                        ),
                      if (req.lines != null && req.lines!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in req.lines!)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    _lineText(line),
                                    style: TextStyle(fontSize: 12, color: c.ink, fontFeatures: kTabular),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      if (req.reference != null && req.reference!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Ref: ${req.reference!.trim()}', style: TextStyle(fontSize: 12, color: c.ink2)),
                        ),
                      if (req.note != null && req.note!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text('Note: ${req.note!.trim()}', style: TextStyle(fontSize: 12, color: c.ink2)),
                        ),
                    ],
                  ),
                ),
            ]);
          },
        ),
      ],
    );
  }
}

/// RX details: the RX progressive with its price when the power is in its range;
/// otherwise an RX request that staff check with the lab.
ScreenView rxDetailsScreen(BuildContext context, AppState s) {
  final c = context.c;
  final lt = s.lens;
  final d = s.rxd;
  final pw = s.rxL != null ? 'R ${powerTxt(s.rx, lt)} · L ${powerTxt(s.rxL!, lt)}' : 'R and L ${powerTxt(s.rx, lt)}';
  Widget pickRow({required bool on, required Widget thumb, required String title, required String sub, required Widget price, required VoidCallback onTap}) =>
      RowCard(
        onTap: onTap,
        thumb: thumb,
        title: title,
        sub: sub,
        extra: [Padding(padding: const EdgeInsets.only(top: 4), child: price)],
        trailing: RadioDot(on: on),
        border: on ? Border.all(color: c.ink, width: 1.5) : null,
      );
  return ScreenView([
    const Hd('RX details', right: BagBtn()),
    Transform.translate(
      offset: const Offset(0, -6),
      child: Muted('${typeName[lt]} · $pw', align: TextAlign.center, margin: const EdgeInsets.only(bottom: 4)),
    ),
    const Sec('Lens', margin: EdgeInsets.only(top: 4, bottom: 8)),
    Gap([
      Consumer(
        builder: (context, ref, _) {
          final found = _labLens(ref, s);
          final lens = found.lens;
          return pickRow(
            on: true,
            onTap: () => s.rxPick(-1),
            thumb: const IconThumb(Ic.rx),
            title: lens == null ? 'RX request' : lens.name,
            sub: lens == null ? 'Staff check with the lab and call you with the price and date' : 'The lab makes this power. RX lenses take a few working days',
            price: lens?.price != null && s.showPrice
                ? PriceLineText(price: money(lens!.price!), suffix: ' / pair')
                : Text(found.checking ? 'Checking the price…' : 'Price on call', style: TextStyle(fontSize: 12, color: c.ink2)),
          );
        },
      ),
    ]),
    const Sec('Patient reference (optional)'),
    StateField(initial: d.ref, hint: 'e.g. Mrs Sharma, job 214', onChanged: (v) => s.rxd.ref = v, label: 'Patient reference'),
    const Sec('Notes for the lab (optional)'),
    StateField(initial: d.note, hint: 'e.g. fitting height 18 mm, thin edge', onChanged: (v) => s.rxd.note = v, label: 'Notes for the lab'),
    NoteBox.text(
      'RX lenses are made after the order is confirmed and cannot be cancelled once at the lab. Staff call within the working day.',
    ),
  ], foot: _SubmitRxRequestButton(s: s));
}

/// An ADD as it is, 1.25 too (it was rounded to 1 before); a whole one without decimals.
num _rxAdd(double v) => v == v.roundToDouble() ? v.toInt() : v;

typedef _LabLens = ({String right, String left, String name, num? price});

/// The lab lens for the RX power on the screen (GET /customer/rx/find for each eye). Null while it is being checked,
/// when the lab does not cover one of the eyes, and when the check failed: then the power goes as an RX request.
({_LabLens? lens, bool checking}) _labLens(WidgetRef ref, AppState s) {
  if (!s.signedIn) return (lens: null, checking: false);
  final r = ref.watch(rxLensProvider(rxEye(s.rx))), l = ref.watch(rxLensProvider(rxEye(s.rxL ?? s.rx)));
  if ((r.isLoading && !r.hasValue) || (l.isLoading && !l.hasValue)) return (lens: null, checking: true);
  final a = r.valueOrNull, b = l.valueOrNull;
  if (a?.productId == null || b?.productId == null) return (lens: null, checking: false);
  final pa = a!.pricePerPair, pb = b!.pricePerPair;
  final names = {a.name, b.name}..remove('');
  return (
    lens: (
      right: a.productId!,
      left: b.productId!,
      name: names.isEmpty ? 'RX progressive' : names.join(' · '),
      price: pa != null && pb != null ? (pa + pb) / 2 : pa ?? pb, // each eye is half a pair
    ),
    checking: false,
  );
}

class _SubmitRxRequestButton extends ConsumerWidget {
  final AppState s;
  const _SubmitRxRequestButton({required this.s});

  /// The lab covers the power: both lenses go to the server's cart, each with its eye.
  Future<void> _add(WidgetRef ref, _LabLens lens) {
    AddToCartBodyItem item(String id, String eye, Rx x) => AddToCartBodyItem(
          productId: id,
          sph: x.sph,
          cyl: x.cyl,
          axis: x.cyl == 0 ? null : x.axis,
          add: x.add == 0 ? null : x.add,
          quantity: 1,
          unit: 'piece',
          eye: eye,
          reference: s.rxd.ref.trim(),
          note: s.rxd.note.trim(),
        );
    return sendToCart(
      ref,
      s,
      () => postCartItems(
        ref.read(authServiceProvider),
        items: [item(lens.right, 'R', s.rx), item(lens.left, 'L', s.rxL ?? s.rx)],
        unit: 'piece',
        orderType: 'parcel',
      ),
      () {
        s.sound.add();
        s.rxd = RxDetails();
        s.rxDone('cart');
        s.toast('RX order added to the cart');
      },
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    if (s.loader != null) return;
    final lt = s.lens;
    final r = s.rx;
    final l = s.rxL ?? s.rx;
    final body = rx_body.RxRequestBodyModel(
      lines: [
        rx_body.Line(
          eye: 'R',
          sph: r.sph,
          cyl: r.cyl,
          axis: r.axis,
          add: _rxAdd(r.add),
          pairs: 1,
        ),
        rx_body.Line(
          eye: 'L',
          sph: l.sph,
          cyl: l.cyl,
          axis: l.axis,
          add: _rxAdd(l.add),
          pairs: 1,
        ),
      ],
      lensHint: typeName[lt] ?? lt,
      reference: s.rxd.ref.trim(),
      note: s.rxd.note.trim(),
    );

    s.showLoader('Submitting RX request...', null);
    try {
      final res = await ref.read(authServiceProvider).createRxRequestData(body);
      s.hideLoader();
      if (res.error == true) {
        s.toast(res.message ?? 'Could not submit RX request.');
        return;
      }
      s.sound.add();
      s.rxd = RxDetails();
      ref.invalidate(rxOrdersProvider);
      s.rxDone('rxhome');
      s.toast(res.message ?? 'RX request submitted');
    } catch (e) {
      s.hideLoader();
      s.toast('Could not submit RX request: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final found = _labLens(ref, s);
    final lens = found.lens;
    if (lens != null) return Btn('Add to cart', loading: s.adding, onTap: () => _add(ref, lens));
    return Btn('Submit RX request', loading: found.checking, onTap: () => _submit(context, ref));
  }
}
