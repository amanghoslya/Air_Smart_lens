import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../Screens/Home_Screen/Provider/qrProvider.dart';
import '../../core/Data/responseModel/QrCodeResModel.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../parts.dart';
import '../sheets.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';

// ---------------------------------------------------------------- Scan QR

ScreenView scanScreen(BuildContext context, AppState s) {
  final mine = [
    for (final c in s.myQR)
      if (s.qrInfo(c) != null) s.qrInfo(c)!,
  ];
  return ScreenView([
    const Hd('Scan QR', right: BagBtn()),
    const _Camera(),
    const Muted(
      'Scan any lens QR code to resolve its power, add it straight to your cart, and place your order.',
      align: TextAlign.center,
      margin: EdgeInsets.only(top: 10),
    ),
    _ApiSavedQrList(s: s),
    if (mine.isNotEmpty) ...[
      const Sec('QR codes you made · tap to open'),
      Gap([for (final i in mine) _CodeCard(i)]),
    ],
    const Muted('Make your own on any product page: Generate QR code.', margin: EdgeInsets.only(top: 10)),
    const Sec("QR won't read? Enter code or QR ID"),
    const _TypeCode(),
  ], foot: s.cart.isNotEmpty ? Btn('Check out (${s.cart.length})', onTap: () => s.go('cart')) : null);
}

class _Camera extends ConsumerStatefulWidget {
  const _Camera();
  @override
  ConsumerState<_Camera> createState() => _CameraState();
}

class _CameraState extends ConsumerState<_Camera> {
  // widget tests have no camera plugin
  static final bool _noCamera = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  late final MobileScannerController _ctl = MobileScannerController(
    autoStart: !_noCamera,
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _busy = false;
  bool _done = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture cap) async {
    if (_done || _busy) return;
    final s = AppScope.read(context);
    for (final b in cap.barcodes) {
      final v = b.rawValue?.trim();
      if (v == null || v.isEmpty) continue;
      _busy = true;
      final ok = await resolveAndAddScannedQr(ref, s, v);
      if (!mounted) return;
      if (ok) {
        _done = true;
        _ctl.stop();
      } else {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _busy = false;
        });
      }
      return;
    }
  }

  Widget _hint(BuildContext context, String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: Colors.white),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Camera. Point it at a lens QR code.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 1,
          child: ColoredBox(
            color: const Color(0xFF15181E),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_noCamera)
                  _hint(context, 'Point the camera at a lens QR code: a printed label, or the back of a Vishal envelope')
                else
                  MobileScanner(
                    controller: _ctl,
                    onDetect: _onDetect,
                    errorBuilder: (context, e) => _hint(
                      context,
                      e.errorCode == MobileScannerErrorCode.permissionDenied
                          ? 'The camera is not allowed. Allow it in the phone settings, or type the code under the QR below.'
                          : 'The camera could not start. Type the code under the QR below.',
                    ),
                    placeholderBuilder: (context) => _hint(context, 'Point the camera at a lens QR code: a printed label, or the back of a Vishal envelope'),
                  ),
                const IgnorePointer(child: CustomPaint(painter: _Corners())),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: IgnorePointer(
                    child: Text(
                      'Point the camera at a lens QR code: a printed label, or the back of a Vishal envelope',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.white, shadows: [Shadow(blurRadius: 6)]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Corners extends CustomPainter {
  const _Corners();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final m = size.width * .18, l = size.width * .12;
    final r = Rect.fromLTRB(m, m, size.width - m, size.height - m);
    for (final (o, dx, dy) in [(r.topLeft, 1.0, 1.0), (r.topRight, -1.0, 1.0), (r.bottomLeft, 1.0, -1.0), (r.bottomRight, -1.0, -1.0)]) {
      canvas.drawLine(o, o + Offset(dx * l, 0), p);
      canvas.drawLine(o, o + Offset(0, dy * l), p);
    }
  }

  @override
  bool shouldRepaint(_Corners old) => false;
}

class _ApiSavedQrList extends ConsumerWidget {
  final AppState s;
  const _ApiSavedQrList({required this.s});

  String _rxText(QrCodeRecord rec) {
    final r = rec.rx;
    if (r == null) return '';
    final parts = <String>[
      'SPH ${fmt((r.sph ?? 0).toDouble())}',
      if ((r.cyl ?? 0) != 0) 'CYL ${fmt((r.cyl ?? 0).toDouble())}',
      if ((r.axis ?? 0) != 0) '×${r.axis}°',
      if ((r.add ?? 0) != 0) 'ADD ${fmt((r.add ?? 0).toDouble())}',
    ];
    return parts.join(' · ');
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, AppState s, QrCodeRecord rec) async {
    final id = rec.id;
    if (id == null || id.isEmpty) return;
    final name = rec.label?.isNotEmpty == true ? rec.label! : (rec.productName ?? rec.brand ?? 'this QR code');
    final ok = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete QR code?',
      message: 'Are you sure you want to delete "$name"?',
    );
    if (ok == true) {
      await deleteSavedQr(ref, s, id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final asyncQrs = ref.watch(qrListProvider);

    return asyncQrs.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: LoaderLens(size: 56)),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Sec('Saved QR codes · tap to add to cart'),
            Gap([
              for (final rec in items)
                Pressable(
                  onTap: () => openAndAddSavedQrRecord(ref, s, rec),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(14), boxShadow: c.e1),
                    child: Row(
                      children: [
                        QrView(rec.toQrPayload(), size: 72),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rec.productName ?? rec.brand ?? 'Saved lens QR',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
                              ),
                              if (rec.label?.isNotEmpty == true)
                                Text(
                                  rec.label!,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.ink2),
                                ),
                              Text(
                                '${rec.eye == 'R' ? 'Right eye' : rec.eye == 'L' ? 'Left eye' : 'BE · both eyes'}${rec.lensType != null ? ' · ${rec.lensType}' : ''}',
                                style: TextStyle(fontSize: 11.5, color: c.ink2),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _rxText(rec),
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                              ),
                            ],
                          ),
                        ),
                        if (rec.id != null && rec.id!.isNotEmpty)
                          IconBtn(
                            Ic.trash,
                            size: 18,
                            label: 'Delete QR code',
                            onTap: () => _confirmDelete(context, ref, s, rec),
                          ),
                      ],
                    ),
                  ),
                ),
            ]),
          ],
        );
      },
    );
  }
}

/// `.env`: a code card, the QR on the left and the lens, range and power beside it. Tap to open it.
class _CodeCard extends ConsumerWidget {
  final QrInfo i;
  const _CodeCard(this.i);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppScope.of(context);
    final c = context.c;
    return Semantics(
      button: true,
      label: '${i.name}, ${i.pw.join(', ')}',
      child: Pressable(
        onTap: () => resolveAndAddScannedQr(ref, s, i.code),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(14), boxShadow: c.e1),
          child: Row(
            children: [
              QrView(i.code, size: 76),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i.name,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${LensType.names[i.p.ptype]} · ${i.range}${i.p.ptype == LensType.prog && i.eye != 'P' ? ' · ${i.eyeTxt}' : ''}',
                      style: TextStyle(fontSize: 12, color: c.ink2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      i.pw.join(' · '),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
                    ),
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

class _TypeCode extends ConsumerStatefulWidget {
  const _TypeCode();
  @override
  ConsumerState<_TypeCode> createState() => _TypeCodeState();
}

class _TypeCodeState extends ConsumerState<_TypeCode> {
  final _t = TextEditingController();
  final _f = FocusNode();
  @override
  void dispose() {
    _t.dispose();
    _f.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final s = AppScope.read(context);
    final ok = await resolveAndAddScannedQr(ref, s, _t.text.trim());
    if (!ok && mounted) _f.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _t,
            focusNode: _f,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _open(),
            style: TextStyle(fontSize: 14, color: c.ink, fontFeatures: kTabular),
            decoration: InputDecoration(
              hintText: 'QR ID, JSON payload, or VOC1|...',
              hintStyle: TextStyle(color: c.ink2),
              filled: true,
              fillColor: c.card,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SBtn('Open', onTap: _open, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
      ],
    );
  }
}
