import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;

import '../Screens/Home_Screen/Provider/powerProvider.dart' show loadPowerStock;
import '../core/format.dart';
import '../core/js_compat.dart';
import '../core/models.dart';
import '../core/quantity.dart';
import '../state/app_state.dart';
import 'theme.dart';

String gridKey(GridRow r, double col) => '${r.key}|${jsNum(col)}';

/// A power grid of one range: rows of powers by columns of CYL (single vision) or ADD (KT and progressive). The
/// header row and the first column stay in place while the body scrolls. Each box is a number field, so the
/// phone's own number keyboard opens; Next moves to the next box. Used by bulk ordering (whole numbers) and by
/// the power chart inside a range (29 Oct; halves allowed).
///
/// Boxes show the status of their power (30 Oct): N/A (not kept, cannot be typed in), sold out (striped: typing
/// pre-orders it), low stock (a small dot). Hatched: not in this range.
class PowerGridView extends StatefulWidget {
  final AppState s;
  final Product p;
  final int li;
  final PowerGrid gr;
  final Map<String, double> values; // stored quantity per box (pairs, or lenses for one eye)
  final int mul; // shown = stored × mul (pieces of single vision / KT)
  final bool decimals; // the power chart takes halves
  final ValueChanged<String> onSelect;
  final void Function(String k, double shown) onType;
  final void Function(String k, double shown)? onLeave; // round on leaving a box
  final double maxHeight;
  const PowerGridView({
    super.key,
    required this.s,
    required this.p,
    required this.li,
    required this.gr,
    required this.values,
    required this.onSelect,
    required this.onType,
    this.onLeave,
    this.mul = 1,
    this.decimals = false,
    this.maxHeight = 330,
  });
  @override
  State<PowerGridView> createState() => _PowerGridViewState();
}

/// The bulk grid. Only the boxes on screen are built, as plain text, and one text field moves to the box that is
/// tapped. (Before, every box had a text field of its own, over two thousand in a wide range, and all of them
/// were rebuilt on each tap, each digit and each step of the keyboard's slide, so the keyboard opened late.)
class _PowerGridViewState extends State<PowerGridView> {
  /// The status of box [k]; a login that may not see availability gets no statuses.
  StockStatus _st(String k) => widget.s.showQuantity ? widget.s.stock.cellStock(widget.p, widget.li, k) : const StockStatus('in');

  /// The stock of every power of this lens, read from the server when its grid opens.
  void _loadStock() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) loadPowerStock(ProviderScope.containerOf(context, listen: false), widget.s, widget.p);
      });

  static const cellW = 46.0, rowH = 37.0, headH = 31.0;
  final _h = ScrollController(), _v = ScrollController(), _hHead = ScrollController(), _vCol = ScrollController();

  /// The one text field: its box, text and focus. It stays the same field when it moves, so the keyboard stays open.
  final _ctl = TextEditingController();
  final _fn = FocusNode();
  final _fieldKey = GlobalKey();
  String? _active;

  /// The rows and columns to draw: those on screen and one more on each side.
  final _window = ValueNotifier<({int r0, int r1, int c0, int c1})>((r0: 0, r1: 0, c0: 0, c1: 0));
  Size _view = Size.zero;

  // Worked out once per grid, not on every redraw.
  double? _firstW;
  Widget? _headRow, _firstCol;
  AppColors? _headFor;

  @override
  void initState() {
    super.initState();
    _loadStock();
    _h.addListener(() {
      if (_hHead.hasClients) _hHead.jumpTo(_h.offset);
      _setWindow();
    });
    _v.addListener(() {
      if (_vCol.hasClients) _vCol.jumpTo(_v.offset);
      _setWindow();
    });
    _fn.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(PowerGridView old) {
    super.didUpdateWidget(old);
    if (old.p.id != widget.p.id) _loadStock();
    if (!identical(old.gr, widget.gr)) {
      _firstW = null;
      _headRow = _firstCol = null;
      _setWindow();
    }
    // Clear (or the trash below the grid) while a box is being typed in: the box empties too
    final k = _active;
    if (k != null && _shown(k).isEmpty && _typed > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active == k && _shown(k).isEmpty && _typed > 0) _ctl.clear();
      });
    }
  }

  @override
  void dispose() {
    _fn.removeListener(_onFocus);
    _fn.dispose();
    _ctl.dispose();
    _h.dispose();
    _v.dispose();
    _hHead.dispose();
    _vCol.dispose();
    _window.dispose();
    super.dispose();
  }

  double get _typed => double.tryParse(_ctl.text.replaceAll(',', '.')) ?? 0;

  String _shown(String k) {
    final q = widget.values[k];
    return q != null && q > 0 ? nfmt(q * widget.mul) : '';
  }

  void _setWindow() {
    final rows = widget.gr.rows.length, cols = widget.gr.cols.length;
    final y = _v.hasClients ? _v.offset : 0.0, x = _h.hasClients ? _h.offset : 0.0;
    int lim(double v, int hi) => v.floor().clamp(0, hi);
    _window.value = (
      r0: lim(y / rowH - 1, rows),
      r1: lim((y + _view.height) / rowH + 2, rows),
      c0: lim(x / cellW - 1, cols),
      c1: lim((x + _view.width) / cellW + 2, cols),
    );
  }

  /// The row and column of box [k].
  (int, int)? _placeOf(String k) {
    for (var i = 0; i < widget.gr.rows.length; i++) {
      for (var j = 0; j < widget.gr.cols.length; j++) {
        if (gridKey(widget.gr.rows[i], widget.gr.cols[j]) == k) return (i, j);
      }
    }
    return null;
  }

  bool _open(String k) => widget.gr.cells.contains(k) && _st(k).state != 'na';

  /// The next box that takes a quantity, in reading order; null after the last one.
  String? _nextOf(String k) {
    var found = false;
    for (final r in widget.gr.rows) {
      for (final col in widget.gr.cols) {
        final key = gridKey(r, col);
        if (found && _open(key)) return key;
        if (key == k) found = true;
      }
    }
    return null;
  }

  void _onFocus() {
    if (_fn.hasFocus || _active == null) return;
    final k = _active!;
    final v = _typed;
    if (mounted) setState(() => _active = null);
    widget.onLeave?.call(k, v);
  }

  void _openKeyboard() {
    final field = _fieldKey.currentState;
    if (field is TextSelectionGestureDetectorBuilderDelegate) {
      (field as TextSelectionGestureDetectorBuilderDelegate).editableTextKey.currentState?.requestKeyboard();
    }
  }

  /// Puts the text field in box [k] and opens the keyboard at once.
  void _edit(String k) {
    final was = _active;
    final v = _typed;
    final text = _shown(k);
    setState(() => _active = k);
    _ctl.value = TextEditingValue(text: text, selection: TextSelection(baseOffset: 0, extentOffset: text.length));
    _fn.requestFocus();
    if (was != null && was != k) _openKeyboard(); // it may have been closed with the phone's Back key
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (was != null && was != k) widget.onLeave?.call(was, v);
      if (_active != k) return;
      widget.onSelect(k);
      _fieldKey.currentContext?.findRenderObject()?.showOnScreen(duration: const Duration(milliseconds: 120));
    });
  }

  void _next() {
    final n = _active == null ? null : _nextOf(_active!);
    n == null ? _fn.unfocus() : _edit(n);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final gr = widget.gr;
    final labelStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular);
    final head = gr.isAdd ? 'SPH/CYL · ADD' : 'SPH · CYL';
    double widthOf(String text, TextStyle style) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width + 13;
      tp.dispose();
      return w;
    }

    final firstW = _firstW ??= [
      for (final r in gr.rows) widthOf(r.label, labelStyle),
      widthOf(head, labelStyle.copyWith(fontSize: 11)),
    ].fold<double>(58.0, (a, w) => w > a ? w : a);
    final total = headH + gr.rows.length * rowH;
    final height = total + 2 > widget.maxHeight ? widget.maxHeight : total + 2;
    final border = BorderSide(color: c.line);
    final headStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.ink2, fontFeatures: kTabular);
    final numStyle = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle()).merge(
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.25, fontFeatures: kTabular),
    );
    final hintStyle = numStyle.copyWith(color: c.mute, fontWeight: FontWeight.w400);

    Widget cell(GridRow r, double col) {
      final k = gridKey(r, col);
      final box = BoxDecoration(
        border: Border(bottom: border, right: border),
      );
      if (!gr.cells.contains(k)) {
        return Semantics(
          label: 'Not in this range',
          child: Container(
            width: cellW,
            height: rowH,
            decoration: box,
            child: CustomPaint(painter: Hatch(c.line)),
          ),
        );
      }
      final cs = _st(k);
      if (cs.state == 'na') {
        return Semantics(
          label: 'N/A: not kept in this power',
          child: Container(
            width: cellW,
            height: rowH,
            decoration: box.copyWith(color: c.sunk),
            alignment: Alignment.center,
            child: Text(
              'N/A',
              style: TextStyle(fontSize: 10, letterSpacing: .4, fontWeight: FontWeight.w600, color: c.mute),
            ),
          ),
        );
      }
      final on = k == _active;
      final text = _shown(k);
      final has = text.isNotEmpty;
      final so = cs.state == 'zero';
      final label =
          '${r.label} ${fmt(col)}${so ? (widget.p.apiId != null ? ', sold out' : ', sold out: typing here pre-orders it') : cs.low ? ', low stock' : ''}';
      return Container(
        width: cellW,
        height: rowH,
        decoration: box.copyWith(
          color: on
              ? c.card
              : so && has
                  ? c.warnSoft
                  : has
                      ? c.sunk
                      : Colors.transparent,
        ),
        foregroundDecoration: on ? BoxDecoration(border: Border.all(color: c.ink, width: 2)) : null,
        child: Stack(
          children: [
            if (so && !has && !on) Positioned.fill(child: CustomPaint(painter: Hatch(c.warnSoft, gap: 9, width: 6))),
            if (cs.low)
              Positioned(
                top: 4.5,
                right: 4.5,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(color: c.warn, shape: BoxShape.circle),
                ),
              ),
            Positioned.fill(
              child: Semantics(
                label: label,
                child: on
                    ? null // the text field lies over this box
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _edit(k),
                        child: Center(
                          child: Text(has ? text : '·', maxLines: 1, style: has ? numStyle.copyWith(color: so ? c.warn : c.ink) : hintStyle),
                        ),
                      ),
              ),
            ),
          ],
        ),
      );
    }

    Widget field(String k) => Center(
          child: TextField(
            key: _fieldKey,
            controller: _ctl,
            focusNode: _fn,
            keyboardType: TextInputType.numberWithOptions(decimal: widget.decimals),
            textInputAction: _nextOf(k) == null ? TextInputAction.done : TextInputAction.next,
            inputFormatters: widget.decimals
                ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d?')), LengthLimitingTextInputFormatter(5)]
                : [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            textAlign: TextAlign.center,
            style: numStyle.copyWith(color: _st(k).state == 'zero' ? c.warn : c.ink),
            cursorWidth: 1.5,
            decoration: InputDecoration(border: InputBorder.none, isCollapsed: true, hintText: '·', hintStyle: hintStyle),
            onChanged: (_) => widget.onType(k, _typed),
            // Next moves on without giving up the focus, so the keyboard does not close and open again
            onEditingComplete: _next,
          ),
        );

    if (!identical(_headFor, c)) {
      _headFor = c;
      _headRow = _firstCol = null;
    }
    _headRow ??= Row(
      children: [
        for (final col in gr.cols)
          Container(
            width: cellW,
            height: headH,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.card2,
              border: Border(bottom: border),
            ),
            child: Text(fmt(col), style: headStyle),
          ),
      ],
    );
    _firstCol ??= Column(
      children: [
        for (final r in gr.rows)
          Container(
            width: firstW,
            height: rowH,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: c.card2,
              border: Border(bottom: border, right: border),
            ),
            child: Text(r.label, maxLines: 1, softWrap: false, style: labelStyle),
          ),
      ],
    );

    final at = _active == null ? null : _placeOf(_active!);
    return Container(
      height: height,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(14), boxShadow: c.e1),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: headH,
            child: Row(
              children: [
                Container(
                  width: firstW,
                  height: headH,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: c.card2,
                    border: Border(bottom: border, right: border),
                  ),
                  child: Text(head, maxLines: 1, style: headStyle),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _hHead,
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: _headRow,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: firstW,
                  child: SingleChildScrollView(
                    controller: _vCol,
                    physics: const NeverScrollableScrollPhysics(),
                    child: _firstCol,
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      if (_view == Size.zero) {
                        _view = box.biggest;
                        _setWindow();
                      } else if (_view != box.biggest) {
                        _view = box.biggest;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _setWindow();
                        });
                      }
                      return Scrollbar(
                        controller: _v,
                        child: SingleChildScrollView(
                          controller: _v,
                          child: SingleChildScrollView(
                            controller: _h,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: gr.cols.length * cellW,
                              height: gr.rows.length * rowH,
                              child: ValueListenableBuilder(
                                valueListenable: _window,
                                builder: (context, w, _) => Stack(
                                  children: [
                                    for (var i = w.r0; i < w.r1 && i < gr.rows.length; i++)
                                      for (var j = w.c0; j < w.c1 && j < gr.cols.length; j++)
                                        Positioned(
                                          key: ValueKey((i, j)),
                                          left: j * cellW,
                                          top: i * rowH,
                                          child: cell(gr.rows[i], gr.cols[j]),
                                        ),
                                    // built even when its box is scrolled away, so the keyboard stays open
                                    if (_active != null && at != null)
                                      Positioned(
                                        key: const ValueKey('field'),
                                        left: at.$2 * cellW,
                                        top: at.$1 * rowH,
                                        width: cellW,
                                        height: rowH,
                                        child: field(_active!),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Diagonal hatching: powers outside the range, and sold-out boxes.
class Hatch extends CustomPainter {
  final Color color;
  final double gap, width;
  Hatch(this.color, {this.gap = 5 * 1.414, this.width = 1});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = width;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Hatch old) => old.color != color || old.gap != gap || old.width != width;
}

/// `legendHTML()`: Low stock · Sold out: pre-order · N/A: not kept.
class GridLegend extends StatelessWidget {
  /// The grid of a lens from the server: a sold-out power goes to Saved for later there, it is not a pre-order.
  final bool api;
  const GridLegend({super.key, this.api = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget key(Widget sw, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            sw,
            const SizedBox(width: 6),
            Text(t, style: TextStyle(fontSize: 11.5, color: c.ink2)),
          ],
        );
    BoxDecoration sq(Color bg) => BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: c.line),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          key(
            Container(
              width: 16,
              height: 12,
              decoration: sq(c.card2),
              alignment: Alignment.center,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: c.warn, shape: BoxShape.circle),
              ),
            ),
            'Low stock',
          ),
          key(
            Container(
              width: 16,
              height: 12,
              decoration: sq(c.card2),
              child: CustomPaint(painter: Hatch(c.warnSoft, gap: 6, width: 4)),
            ),
            api ? 'Sold out: saved for later' : 'Sold out: pre-order',
          ),
          key(
            Container(
              width: 22,
              height: 12,
              decoration: sq(c.sunk),
              alignment: Alignment.center,
              child: Text(
                'N/A',
                style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: c.mute),
              ),
            ),
            'Not kept',
          ),
        ],
      ),
    );
  }
}

/// `pwBlocks(T, lt)`: the chosen power, field by field: SPH, CYL (with axis for KT and progressive), ADD.
class PowerBlocks extends StatelessWidget {
  final Rx t;
  final String lt;
  const PowerBlocks(this.t, this.lt, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final f = <(String, String)>[
      ('SPH', fmt(t.sph)),
      if (t.cyl != 0) ('CYL', fmt(t.cyl)),
      if (t.cyl != 0 && lt != LensType.sv) ('AXIS', '${t.axis}°'),
      if (lt != LensType.sv) ('ADD', fmt(t.add)),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final x in f)
          Container(
            constraints: const BoxConstraints(minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(10), boxShadow: c.e1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  x.$1,
                  style: TextStyle(fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w600, color: c.mute),
                ),
                Text(
                  x.$2,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.ink, fontFeatures: kTabular),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// `.pcsel`: the selected box of a grid: its power, its quantity, and whether it is sold out.
class SelectedBox extends StatelessWidget {
  final Product p;
  final int li;
  final String? k;
  final String qtyWord; // '' when nothing typed
  final StockStatus? st;
  final Rx? power;
  final String empty;
  final String title;
  const SelectedBox({
    super.key,
    required this.p,
    required this.li,
    required this.k,
    required this.qtyWord,
    this.st,
    this.power,
    required this.empty,
    this.title = 'Selected',
  });
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final so = st?.state == 'zero';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(12)),
      child: k == null || power == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TAP A BOX', style: AppText.eyebrow(c)),
                const SizedBox(height: 4),
                Text(empty, style: AppText.small(c)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${qtyWord.isNotEmpty ? '$title · $qtyWord' : title}${so ? ' · sold out${p.apiId != null ? '' : ', pre-order'}${st!.eta != null ? ' · back in ${st!.eta}' : ''}' : ''}'
                      .toUpperCase(),
                  style: AppText.eyebrow(c),
                ),
                const SizedBox(height: 6),
                PowerBlocks(power!, p.ptype),
              ],
            ),
    );
  }
}
