import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Screens/Home_Screen/Provider/cartSyncProvider.dart';
import '../core/format.dart';
import '../core/models.dart';
import '../core/quantity.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'theme.dart';
import 'widgets.dart';

/// A bottom sheet in the app's frosted style.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) {
  final c = context.c;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: c.scrim.withValues(alpha: c.scrim.a * .7),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .88),
            decoration: BoxDecoration(
              color: c.glass2,
              border: Border(top: BorderSide(color: c.glassEdge)),
            ),
            padding: EdgeInsets.fromLTRB(18, 10, 18, 18 + MediaQuery.paddingOf(ctx).bottom),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  AppScope(
                    state: AppScope.read(context),
                    child: Builder(builder: builder),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget sheetTitle(BuildContext context, String t) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        t,
        style: TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w600, fontSize: 24, color: context.c.ink),
      ),
    );

Widget sheetFoot(List<Widget> buttons) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          for (var i = 0; i < buttons.length; i++) ...[if (i > 0) const SizedBox(width: 10), buttons[i]],
        ],
      ),
    );

// ---------------------------------------------------------------- Type

/// Type: key in any value. The phone's number pad has no minus or plus key, so
/// the sign is chosen with − / + buttons outside the box (25 Oct); the box holds
/// only the number. It is rounded to the nearest 0.25.
void showTypeSheet(BuildContext context) {
  final s = AppScope.read(context);
  showAppSheet(context, (_) => _TypeSheet(s));
}

class _TypeSheet extends StatefulWidget {
  final AppState s;
  const _TypeSheet(this.s);
  @override
  State<_TypeSheet> createState() => _TypeSheetState();
}

class _TypeSheetState extends State<_TypeSheet> {
  late final cols = widget.s.rxCols.where((c) => !widget.s.fOff(c)).toList(); // nothing to type for a switched-off power
  late final Rx t = widget.s.padTarget;
  late final Map<String, int> sg = {
    for (final c in ['sph', 'cyl'])
      c: t.field(c) > 0
          ? 1
          : t.field(c) < 0
              ? -1
              : widget.s.pickSign.round(),
  };
  late final Map<String, TextEditingController> ctl = {
    for (final c in cols) c: TextEditingController(text: c == 'axis' ? '${t.axis}' : t.field(c).abs().toStringAsFixed(2)),
  };
  late final Map<String, FocusNode> fn = {
    for (final c in cols)
      c: FocusNode()
        ..addListener(() {
          final n = fn[c]!;
          if (n.hasFocus) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ctl[c]!.selection = TextSelection(baseOffset: 0, extentOffset: ctl[c]!.text.length);
            });
          }
        }),
  };

  @override
  void initState() {
    super.initState();
    // the box of the field being set takes the keyboard (the first box when that field is not typed)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (fn[widget.s.field] ?? fn[cols.first])?.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in ctl.values) {
      c.dispose();
    }
    for (final f in fn.values) {
      f.dispose();
    }
    super.dispose();
  }

  String get _axisLab => widget.s.lens == LensType.kt ? 'Axis (45°, 90°, 135° or 180°)' : 'Axis (5° steps)';

  void _onInput(String c, String v) {
    if (c != 'sph' && c != 'cyl') return;
    int? sign;
    if (RegExp('[-−–]').hasMatch(v)) {
      sign = -1;
    } else if (v.contains('+')) {
      sign = 1;
    }
    if (sign == null) return;
    final clean = v.replaceAll(RegExp('[-−–+]'), '');
    ctl[c]!.value = TextEditingValue(
      text: clean,
      selection: TextSelection.collapsed(offset: clean.length),
    );
    setState(() => sg[c] = sign!);
  }

  void _done() {
    final out = <String, double>{};
    for (final c in cols) {
      final raw = ctl[c]!.text.replaceAll(RegExp('[−–]'), '-').replaceAll(RegExp(r'[\s+]'), '').replaceFirst(',', '.');
      final v = double.tryParse(raw);
      if (v == null || v.isNaN) continue;
      out[c] = v;
    }
    Navigator.of(context).pop();
    widget.s.applyTyped(out, sg);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lab = {'sph': 'Sphere (SPH)', 'cyl': 'Cylinder (CYL)', 'axis': _axisLab, 'add': 'Addition (ADD)'};
    Widget signBtn(String f, int v) => Semantics(
          button: true,
          label: v < 0 ? 'Minus' : 'Plus',
          selected: sg[f] == v,
          child: GestureDetector(
            onTap: () {
              setState(() => sg[f] = v);
              fn[f]!.requestFocus();
            },
            child: Container(
              width: 40,
              height: 44,
              decoration: BoxDecoration(
                color: sg[f] == v ? c.navy : c.card2,
                border: Border.all(color: sg[f] == v ? c.navy : c.line),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                v < 0 ? Icons.remove : Icons.add,
                size: 20,
                color: sg[f] == v ? c.onNavy : c.ink2,
              ),
            ),
          ),
        );
    Widget row(String f) {
      final signed = f == 'sph' || f == 'cyl';
      return Row(
        children: [
          Expanded(
            child: Text(lab[f]!, style: TextStyle(fontSize: 14, color: c.ink)),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (signed) ...[signBtn(f, -1), const SizedBox(width: 4), signBtn(f, 1)],
                if (f == 'add')
                  SizedBox(
                    width: 40,
                    height: 44,
                    child: Center(
                      child: Text(
                        '+',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: c.ink2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            child: TextField(
              controller: ctl[f],
              focusNode: fn[f],
              keyboardType: f == 'axis' ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
              textInputAction: f == cols.last ? TextInputAction.done : TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-−–]'))],
              onChanged: (v) => _onInput(f, v),
              // 5 Nov: Enter (Next on the keyboard) moves to the next box; on the last box it is Done
              onSubmitted: (_) => f == cols.last ? _done() : fn[cols[cols.indexOf(f) + 1]]!.requestFocus(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink, fontFeatures: kTabular),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: c.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: c.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: c.ink, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sheetTitle(context, widget.s.eyeLab),
        Muted(
          'Choose − or + first, then type the number from the slip. It is rounded to the nearest 0.25.'
          '${widget.s.lockInfo?.li != null ? ' A power outside this range moves to the nearest one in it.' : ''}',
          margin: const EdgeInsets.only(bottom: 12),
        ),
        Gap([for (final f in cols) row(f)]),
        sheetFoot([Btn('Cancel', ghost: true, onTap: () => Navigator.of(context).pop()), Btn('Done', onTap: _done)]),
      ],
    );
  }
}

// ---------------------------------------------------------------- Change quantity

void showQtySheet(BuildContext context, int i) {
  final s = AppScope.read(context);
  showAppSheet(context, (_) => _QtySheet(s, i));
}

class _QtySheet extends StatefulWidget {
  final AppState s;
  final int i;
  const _QtySheet(this.s, this.i);
  @override
  State<_QtySheet> createState() => _QtySheetState();
}

class _QtySheetState extends State<_QtySheet> {
  late final CartLine line = widget.s.cart[widget.i];
  late final String k = widget.s.product(line.pid!).ptype != LensType.prog
      ? 'H'
      : (line.qR != 0 && line.qL != 0
          ? 'P'
          : line.qR != 0
              ? 'R'
              : 'L');
  late double n = k == 'R'
      ? line.qR
      : k == 'L'
          ? line.qL
          : line.qty;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sheetTitle(context, 'Change quantity'),
        Muted(shortName(s.product(line.pid!)), margin: const EdgeInsets.only(bottom: 8)),
        InfoBox(
          margin: EdgeInsets.zero,
          child: QtyCtl(kind: k, n: n, onStep: (d) => setState(() => n = qStepN(k, n, d))),
        ),
        sheetFoot([
          Btn('Cancel', ghost: true, onTap: () => Navigator.of(context).pop()),
          Btn(
            'Save',
            onTap: () {
              final container = ProviderScope.containerOf(context, listen: false);
              Navigator.of(context).pop();
              // the new quantity goes to the server's cart too: checkout orders what the server has
              changeCartLine(container, s, line, (x) => AppState.applyLineQty(x, k, n), done: 'Quantity changed');
            },
          ),
        ]),
      ],
    );
  }
}

// ---------------------------------------------------------------- Pre-order

void showPreorderSheet(BuildContext context, int pid, int li) {
  final s = AppScope.read(context);
  showAppSheet(context, (_) => _PreorderSheet(s, pid, li));
}

class _PreorderSheet extends StatefulWidget {
  final AppState s;
  final int pid, li;
  const _PreorderSheet(this.s, this.pid, this.li);
  @override
  State<_PreorderSheet> createState() => _PreorderSheetState();
}

class _PreorderSheetState extends State<_PreorderSheet> {
  int q = 10;
  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final p = s.product(widget.pid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sheetTitle(context, 'Pre-order'),
        Muted('${shortName(p)} · ${rg(p.lines[widget.li].range)}', margin: const EdgeInsets.only(bottom: 8)),
        InfoBox(
          margin: EdgeInsets.zero,
          child: QtyCtl(kind: 'P', n: q.toDouble(), label: 'Pairs', sub: '', onStep: (d) => setState(() => q = (q + d).clamp(1, 9999))),
        ),
        const Muted('Sent when the stock reaches the warehouse. You can cancel a pre-order until then.', margin: EdgeInsets.only(top: 12)),
        sheetFoot([
          Btn('Cancel', ghost: true, onTap: () => Navigator.of(context).pop()),
          Btn(
            'Pre-order $q pairs',
            onTap: () {
              Navigator.of(context).pop();
              s.placePreOrder(widget.pid, widget.li, q);
            },
          ),
        ]),
      ],
    );
  }
}

/// Reusable Yes/No confirmation popup dialog.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  Color? accent,
  String noLabel = 'No',
  String yesLabel = 'Yes',
}) {
  final c = context.c;
  final tone = accent ?? c.bad; // the app's own red, for what cannot be undone
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.line),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accent == null ? c.badSoft : c.sunk,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: tone, size: 28),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: c.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                color: c.ink2,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: BorderSide(color: c.line, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                    child: Text(
                      noLabel,
                      style: TextStyle(
                        color: c.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      backgroundColor: tone,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      yesLabel,
                      style: TextStyle(
                        color: c.onNavy,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// Confirmation popup dialog for signing out.
Future<bool?> showSignOutDialog(BuildContext context, AppState s) async {
  final c = context.c;
  final ok = await showConfirmDialog(
    context,
    icon: Icons.logout_rounded,
    accent: c.navy, // the colour of the app's main buttons, light and dark
    title: s.tr('Sign out'),
    message: 'Are you sure you want to sign out?',
  );
  if (ok == true) s.signOut();
  return ok;
}

/// Saves a new staff login: [phone] is 10 digits, [switches] are show prices, show availability,
/// add to cart, place order. Throws with a message to show when it fails.
typedef StaffLoginCreate = Future<void> Function(String name, String phone, List<bool> switches);

/// Popup for adding a staff login: full name, mobile number and the four switches.
/// It stays open, with the error, until [onCreate] succeeds.
Future<void> showAddStaffLoginDialog(BuildContext context, AppState s, {required StaffLoginCreate onCreate, required String Function(Object e) errorText}) {
  final c = context.c;
  return showDialog<void>(
    context: context,
    barrierColor: c.scrim.withValues(alpha: c.scrim.a * .7),
    builder: (_) => _AddStaffLoginDialog(s: s, onCreate: onCreate, errorText: errorText),
  );
}

class _AddStaffLoginDialog extends StatefulWidget {
  final AppState s;
  final StaffLoginCreate onCreate;
  final String Function(Object e) errorText;
  const _AddStaffLoginDialog({required this.s, required this.onCreate, required this.errorText});
  @override
  State<_AddStaffLoginDialog> createState() => _AddStaffLoginDialogState();
}

class _AddStaffLoginDialogState extends State<_AddStaffLoginDialog> {
  static const _labels = ['Show prices', 'Show availability', 'Add to cart', 'Place order'];
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _switches = [true, true, true, false];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  String get _digits => _mobile.text.replaceAll(RegExp(r'\D'), '');
  bool get _valid => _name.text.trim().isNotEmpty && _digits.length == 10;

  Future<void> _create() async {
    if (!_valid || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onCreate(_name.text.trim(), _digits, List<bool>.of(_switches));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = widget.errorText(e);
        });
      }
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.c.ink2)),
      );

  Widget _field(
    TextEditingController ctl,
    String hint, {
    bool autofocus = false,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    TextInputAction action = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
  }) {
    final c = context.c;
    OutlineInputBorder border(Color col, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: col, width: w));
    return TextField(
      controller: ctl,
      autofocus: autofocus,
      keyboardType: keyboard,
      inputFormatters: formatters,
      textInputAction: action,
      readOnly: _busy,
      textCapitalization: keyboard == null ? TextCapitalization.words : TextCapitalization.none,
      onChanged: (_) => setState(() {}),
      onSubmitted: onSubmitted,
      style: TextStyle(fontSize: 15, color: c.ink),
      cursorColor: c.ink,
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: TextStyle(color: c.mute, fontSize: 15),
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        enabledBorder: border(c.line, 1),
        focusedBorder: border(c.ink, 1.5),
      ),
    );
  }

  Widget _pillBtn(String text, {required bool filled, VoidCallback? onTap}) {
    final c = context.c;
    return Opacity(
      opacity: onTap == null ? .4 : 1,
      child: Material(
        color: filled ? c.navy : Colors.transparent,
        shape: StadiumBorder(side: filled ? BorderSide.none : BorderSide(color: c.ink)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            child: Text(
              text,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: filled ? c.onNavy : c.ink),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final close = _busy ? null : () => Navigator.of(context).pop();
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: c.line)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // header: title, subtitle and a round close button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add a staff login',
                            style: TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w600, fontSize: 30, height: 1.05, color: c.ink),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'They sign in with their own mobile number and a one-time code.',
                            style: TextStyle(fontSize: 12.5, height: 1.35, color: c.ink2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: 'Close',
                      child: Material(
                        color: Colors.transparent,
                        shape: CircleBorder(side: BorderSide(color: c.ink, width: 1.2)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: close,
                          child: SizedBox(width: 36, height: 36, child: Icon(Icons.close_rounded, size: 20, color: c.ink)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _label('Full name'),
                _field(_name, 'Enter full name', autofocus: true),
                const SizedBox(height: 16),
                _label('Mobile number'),
                _field(
                  _mobile,
                  '98290 41672',
                  keyboard: TextInputType.phone,
                  formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                  action: TextInputAction.done,
                  onSubmitted: (_) => _create(),
                ),
                const SizedBox(height: 18),
                // the four switches
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Permissions', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink2)),
                      const SizedBox(height: 6),
                      for (var j = 0; j < _labels.length; j++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(child: Text(_labels[j], style: TextStyle(fontSize: 14, color: c.ink))),
                              Semantics(
                                label: _labels[j],
                                toggled: _switches[j],
                                child: Toggle(
                                  on: _switches[j],
                                  onTap: _busy
                                      ? null
                                      : () {
                                          widget.s.sound.toggle();
                                          setState(() => _switches[j] = !_switches[j]);
                                        },
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(_error!, style: TextStyle(fontSize: 13, height: 1.35, color: c.bad)),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _pillBtn('Cancel', filled: false, onTap: close),
                    const SizedBox(width: 10),
                    _pillBtn(_busy ? 'Creating…' : 'Create staff login', filled: true, onTap: _valid && !_busy ? _create : null),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
