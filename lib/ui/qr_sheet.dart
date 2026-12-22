import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../Screens/Home_Screen/Provider/qrProvider.dart';
import '../core/Data/responseModel/QrCodeResModel.dart';
import '../core/brands.dart';
import '../core/format.dart';
import '../core/logic.dart';
import '../core/models.dart';
import '../services/qr_label.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'art.dart';
import 'parts.dart';
import 'sheets.dart';
import 'theme.dart';
import 'widgets.dart';

const _qrTypeNames = LensType.names;

/// Shares a printable A6 PDF for any [qrPayload] + [LabelText].
Future<void> shareProductQrPdf(
  BuildContext context,
  AppState s, {
  required String qrPayload,
  required Product product,
  required int li,
  required String eyeTxt,
  required List<String> powerLines,
}) async {
  final t = LabelText(
    name: '${bname(product.brand)} ${coatShort(product)} ${product.index}${product.variant.isNotEmpty ? ' · ${product.variant}' : ''}',
    typeAndRange: '${_qrTypeNames[product.ptype] ?? product.ptype} · ${product.lines.isNotEmpty ? rg(product.lines[li.clamp(0, product.lines.length - 1)].range) : 'Standard'}',
    eyeTxt: eyeTxt,
    pw: powerLines,
  );
  Uint8List? jpg;
  final env = envOf(product, li);
  if (env != null && s.data.envelopes.contains(env)) {
    try {
      jpg = (await rootBundle.load('assets/images/envelopes/$env.jpg')).buffer.asUint8List();
    } catch (_) {}
  }
  final name = labelFileName(t);
  final bytes = labelPdf(qrPayload, t, envelopeJpeg: jpg);
  final box = context.mounted ? context.findRenderObject() as RenderBox? : null;
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
        fileNameOverrides: [name],
        subject: 'QR label: ${t.name}',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  } catch (_) {
    s.toast('The PDF could not be shared here.');
  }
}

/// Opens the QR generator sheet for [product]. Users can adjust the power (`SPH`, `CYL`, `Axis`,
/// `ADD`, `Eye`) and optional customer `Label`, save to `POST /customer/qr`, and preview/share
/// the Flutter-generated QR code containing the power.
void showProductQrSheet(
  BuildContext context,
  Product product, {
  Rx? initialRx,
  Rx? initialRxL,
  String initialEye = 'P',
}) {
  final s = AppScope.read(context);
  showAppSheet(
    context,
    (_) => _ProductQrSheet(
      s: s,
      product: product,
      initialRx: initialRx,
      initialRxL: initialRxL,
      initialEye: initialEye,
    ),
  );
}

class _ProductQrSheet extends ConsumerStatefulWidget {
  final AppState s;
  final Product product;
  final Rx? initialRx;
  final Rx? initialRxL;
  final String initialEye;
  const _ProductQrSheet({
    required this.s,
    required this.product,
    this.initialRx,
    this.initialRxL,
    this.initialEye = 'P',
  });

  @override
  ConsumerState<_ProductQrSheet> createState() => _ProductQrSheetState();
}

class _ProductQrSheetState extends ConsumerState<_ProductQrSheet> {
  late String _eye;
  late Rx _rx;
  Rx? _rxL;
  final TextEditingController _labelCtl = TextEditingController();
  bool _saving = false;
  String? _error;
  ({QrCodeRecord record, String payload})? _generated;

  List<PowerBlock> get _boxes => [for (final l in widget.product.lines) ...l.boxes];

  bool get _hasCyl => _boxes.isEmpty || _boxes.any((b) => b.c[0] != 0 || b.c[1] != 0);

  List<double> _sphVals() {
    if (_boxes.isEmpty) return spanVals([-10, 6], 0.25);
    return ({for (final b in _boxes) ...spanVals(b.s, b.ss ?? 0.25)}.toList()..sort());
  }

  List<double> _cylVals(double sph) {
    if (_boxes.isEmpty) return spanVals([-4, 4], 0.25);
    final v = {
      for (final b in _boxes)
        if (inSpan(sph, b.s, b.ss ?? 0.25))
          ...spanVals(b.c, b.cs ?? 0.25).where((c) => !b.cross || sph.abs() < c.abs() - eps),
    }.toList()
      ..sort();
    return v.isEmpty ? const [0.0] : v;
  }

  List<int> _axisVals(double sph, double cyl) {
    if (widget.product.ptype == LensType.sv || cyl == 0) return const [];
    final fixed = {
      for (final b in _boxes)
        if (b.ax != null && b.ax != 0 && blockHas(b, sph, cyl)) b.ax!,
    }.toList()
      ..sort();
    if (fixed.isNotEmpty) return fixed;
    if (widget.product.ptype == LensType.kt) return ktAxes;
    return [for (var a = 5; a <= 180; a += 5) a];
  }

  List<double> _addVals() {
    if (widget.product.ptype == LensType.sv) return const [];
    final hasLimits = _boxes.any((b) => b.addMin != null || b.addMax != null);
    if (!hasLimits) return adds;
    final out = {
      for (final b in _boxes) ...adds.where((a) => a >= (b.addMin ?? 1.0) - eps && a <= (b.addMax ?? 3.0) + eps),
    }.toList()
      ..sort();
    return out.isNotEmpty ? out : adds;
  }

  Rx _snapRx(Rx seed) {
    final sphList = _sphVals();
    final sph = sphList.isEmpty ? seed.sph : AppState.nearestIn(seed.sph, sphList);
    final cylList = _cylVals(sph);
    final cyl = cylList.isEmpty ? seed.cyl : AppState.nearestIn(seed.cyl, cylList);
    final axList = _axisVals(sph, cyl);
    final ax = axList.isEmpty ? seed.axis : axList.reduce((a, b) => (b - seed.axis).abs() < (a - seed.axis).abs() ? b : a);
    final adList = _addVals();
    final add = adList.isEmpty ? seed.add : AppState.nearestIn(seed.add, adList);
    return Rx(sph: sph, cyl: cyl, axis: ax, add: add);
  }

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _eye = p.ptype == LensType.prog && (widget.initialEye == 'R' || widget.initialEye == 'L') ? widget.initialEye : 'P';
    _rx = _snapRx(widget.initialRx ?? widget.s.rx);
    _rxL = widget.initialRxL != null ? _snapRx(widget.initialRxL!) : null;
  }

  @override
  void dispose() {
    _labelCtl.dispose();
    super.dispose();
  }

  void _stepSph(int dir) {
    final list = _sphVals();
    if (list.isEmpty) return;
    final i = list.indexWhere((v) => (v - _rx.sph).abs() < eps);
    final next = (i < 0 ? 0 : i + dir).clamp(0, list.length - 1);
    setState(() => _rx = _snapRx(_rx.copyWith(sph: list[next])));
  }

  void _stepCyl(int dir) {
    final list = _cylVals(_rx.sph);
    if (list.isEmpty) return;
    final i = list.indexWhere((v) => (v - _rx.cyl).abs() < eps);
    final next = (i < 0 ? 0 : i + dir).clamp(0, list.length - 1);
    setState(() => _rx = _snapRx(_rx.copyWith(cyl: list[next])));
  }

  void _stepAxis(int dir) {
    final list = _axisVals(_rx.sph, _rx.cyl);
    if (list.isEmpty) return;
    final i = list.indexOf(_rx.axis);
    final next = (i < 0 ? 0 : i + dir) % list.length;
    setState(() => _rx = _rx.copyWith(axis: list[next < 0 ? list.length - 1 : next]));
  }

  void _stepAdd(int dir) {
    final list = _addVals();
    if (list.isEmpty) return;
    final i = list.indexWhere((v) => (v - _rx.add).abs() < eps);
    final next = (i < 0 ? 0 : i + dir).clamp(0, list.length - 1);
    setState(() => _rx = _rx.copyWith(add: list[next]));
  }

  String _eyeText() {
    if (widget.product.ptype != LensType.prog) return 'BE · both eyes';
    if (_eye == 'R') return 'Right eye only';
    if (_eye == 'L') return 'Left eye only';
    return 'BE · both eyes';
  }

  Future<void> _generate() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await createAndSaveProductQr(
        ref,
        product: widget.product,
        eye: _eye,
        rx: _rx,
        rxL: _rxL,
        label: _labelCtl.text,
      );
      final li = math.max(0, widget.s.logic.exactLine(widget.product, _rx));
      if (widget.product.apiId == null) {
        final code = widget.s.logic.qrCodeFor(widget.product, li, _rx, _eye, uL: _rxL);
        widget.s.rememberQR(code);
        if (!mounted) return;
        setState(() {
          _generated = (record: result.record, payload: code);
          _saving = false;
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _generated = result;
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = qrErrorText(e);
        _saving = false;
      });
    }
  }

  Widget _stepperRow(String label, String value, VoidCallback? onMinus, VoidCallback? onPlus) {
    final c = context.c;
    Widget stepBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
          onTap: onTap,
          child: Opacity(
            opacity: onTap == null ? .35 : 1,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.card2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.line),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: c.ink),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: c.ink2)),
          ),
          stepBtn(Icons.remove, onMinus),
          SizedBox(
            width: 82,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink, fontFeatures: kTabular),
            ),
          ),
          stepBtn(Icons.add, onPlus),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = widget.product;
    final generated = _generated;

    if (generated != null) {
      final pw = _rxL != null
          ? ['R ${powerTxt(_rx, p.ptype)}', 'L ${powerTxt(_rxL!, p.ptype)}']
          : [powerTxt(_rx, p.ptype)];
      final li = math.max(0, widget.s.logic.exactLine(p, _rx));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sheetTitle(context, 'QR code ready'),
          const Muted(
            'Scan this QR anytime from Scan QR to load this lens and power straight into your cart.',
            margin: EdgeInsets.only(bottom: 12),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.line),
            ),
            child: Column(
              children: [
                Text(
                  'VISHAL OPTICAL CO.',
                  style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w600, color: const Color(0xFF9A9CA3)),
                ),
                const SizedBox(height: 4),
                Text(
                  shortName(p),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1B2130)),
                ),
                Text(
                  '${_qrTypeNames[p.ptype] ?? p.ptype}${p.lines.isNotEmpty ? ' · ${rg(p.lines[li.clamp(0, p.lines.length - 1)].range)}' : ''}',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF5D6370)),
                ),
                Text(_eyeText(), style: const TextStyle(fontSize: 12.5, color: Color(0xFF5D6370))),
                if (generated.record.label?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      generated.record.label!,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1B2130)),
                    ),
                  ),
                const SizedBox(height: 6),
                for (final line in pw)
                  Text(
                    line,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1B2130), fontFeatures: kTabular),
                  ),
                const SizedBox(height: 12),
                QrView(generated.payload, size: 184),
              ],
            ),
          ),
          sheetFoot([
            Btn('New power', ghost: true, onTap: () => setState(() => _generated = null)),
            Btn(
              'Download PDF',
              onTap: () => shareProductQrPdf(
                context,
                widget.s,
                qrPayload: generated.payload,
                product: p,
                li: li,
                eyeTxt: _eyeText(),
                powerLines: pw,
              ),
            ),
          ]),
        ],
      );
    }

    final sphList = _sphVals();
    final cylList = _cylVals(_rx.sph);
    final axList = _axisVals(_rx.sph, _rx.cyl);
    final addList = _addVals();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sheetTitle(context, 'Generate QR code'),
        Muted(
          '${shortName(p)} · set the power to encode into the QR.',
          margin: const EdgeInsets.only(bottom: 10),
        ),
        if (p.ptype == LensType.prog)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Seg(
              items: const [('P', 'BE · both eyes'), ('R', 'Right eye'), ('L', 'Left eye')],
              value: _eye,
              onTap: (v) => setState(() => _eye = v),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line),
          ),
          child: Column(
            children: [
              _stepperRow(
                'Sphere (SPH)',
                fmt(_rx.sph),
                sphList.length > 1 ? () => _stepSph(-1) : null,
                sphList.length > 1 ? () => _stepSph(1) : null,
              ),
              if (_hasCyl)
                _stepperRow(
                  'Cylinder (CYL)',
                  fmt(_rx.cyl),
                  cylList.length > 1 ? () => _stepCyl(-1) : null,
                  cylList.length > 1 ? () => _stepCyl(1) : null,
                ),
              if (axList.isNotEmpty)
                _stepperRow(
                  'Axis',
                  '${_rx.axis}°',
                  axList.length > 1 ? () => _stepAxis(-1) : null,
                  axList.length > 1 ? () => _stepAxis(1) : null,
                ),
              if (addList.isNotEmpty)
                _stepperRow(
                  'Addition (ADD)',
                  fmt(_rx.add),
                  addList.length > 1 ? () => _stepAdd(-1) : null,
                  addList.length > 1 ? () => _stepAdd(1) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _labelCtl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Label (optional)',
            hintText: 'e.g. Mr Sharma',
            filled: true,
            fillColor: c.card,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: c.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: c.line),
            ),
          ),
        ),
        if (_error != null)
          NoteBox.text(_error!, kind: 'bad', margin: const EdgeInsets.only(top: 10)),
        sheetFoot([
          Btn('Cancel', ghost: true, onTap: () => Navigator.of(context).pop()),
          Btn(_saving ? 'Generating...' : 'Generate QR', onTap: _saving ? null : _generate),
        ]),
      ],
    );
  }
}
