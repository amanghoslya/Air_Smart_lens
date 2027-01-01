import 'package:air_smart_lens/core/SavedGroup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Screens/Home_Screen/Provider/cartListProvider.dart';
import '../Screens/Home_Screen/Provider/cartSyncProvider.dart' show CartException, cartErrorText;
import '../Screens/Home_Screen/Provider/getSaveLetterProvider.dart';
import '../core/AuthService/AuthServiceProvider.dart';
import '../core/Data/responseModel/getSaveletterResModel.dart';
import '../state/app_state.dart';
import 'icons.dart';
import 'theme.dart';
import 'widgets.dart';

/// The Saved for later list of the Cart and the Save for later screen. What was one line in the cart is one card
/// here, and moves back (or is removed) as one. [empty] shows when nothing is saved.
class SavedLines extends ConsumerStatefulWidget {
  final AppState s;
  final List<ListElement> items;
  final EdgeInsets titleMargin;
  final Widget empty;
  const SavedLines({super.key, required this.s, required this.items, required this.titleMargin, this.empty = const SizedBox.shrink()});

  @override
  ConsumerState<SavedLines> createState() => _SavedLinesState();
}

class _SavedLinesState extends ConsumerState<SavedLines> {
  final Set<String> _busyIds = {};
  final Set<String> _removedIds = {};
  final Set<String> _open = {}; // cards that show all their powers

  @override
  void didUpdateWidget(SavedLines old) {
    super.didUpdateWidget(old);
    // once the server's list is without a moved item its id is forgotten, so the item shows if it is saved again
    final now = {for (final x in widget.items) x.id};
    _removedIds.removeWhere((id) => !now.contains(id));
  }

  /// Sends every power of the card, one call each, also when the screen is left meanwhile. The lists are read again
  /// only after the last one, so the line never shows in two halves.
  Future<void> _send(SavedGroup g, Future<({bool? error, String? message})> Function(String id) call, {required String done, required String failed}) async {
    final ids = g.ids;
    if (ids.isEmpty || ids.any(_busyIds.contains)) return;
    final container = ProviderScope.containerOf(context, listen: false), s = widget.s;
    setState(() => _busyIds.addAll(ids));
    final gone = <String>{};
    String text;
    try {
      String? msg;
      for (final id in ids) {
        final res = await call(id);
        if (res.error == true) throw CartException(res.message ?? failed);
        gone.add(id);
        msg = res.message;
      }
      text = ids.length == 1 ? (msg ?? done) : done;
    } catch (e) {
      text = cartErrorText(e, failed);
    }
    if (mounted) {
      setState(() {
        _busyIds.removeAll(ids);
        _removedIds.addAll(gone);
      });
    }
    container.invalidate(getSaveLetterProvider);
    container.invalidate(cartListProvider);
    s.toast(text);
  }

  void _move(SavedGroup g) {
    final service = ref.read(authServiceProvider);
    _send(g, (id) async {
      final r = await service.savedToCart(id);
      return (error: r.error, message: r.message);
    }, done: 'Moved to cart', failed: 'Could not move to cart');
  }

  void _delete(SavedGroup g) {
    final service = ref.read(authServiceProvider);
    _send(g, (id) async {
      final r = await service.deleteSaved(id);
      return (error: r.error, message: r.message);
    }, done: 'Removed from saved for later', failed: 'Could not remove saved item');
  }

  /// POWER / QTY of every power, drawn like the table of a cart line.
  Widget _table(AppColors c, SavedGroup g) {
    const cap = 4;
    final key = g.first.id ?? '';
    final open = _open.contains(key);
    Widget row(String a, String b, {bool head = false, bool total = false}) {
      final st = TextStyle(
        fontSize: head ? 10.5 : 12.5,
        fontWeight: head || total ? FontWeight.w600 : FontWeight.w400,
        letterSpacing: head ? .5 : 0,
        color: head ? c.ink2 : c.ink,
        fontFeatures: kTabular,
      );
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: head || total ? c.sunk : null,
          border: head ? null : Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            Expanded(flex: 17, child: Text(a, style: st)),
            const SizedBox(width: 8),
            Expanded(flex: 10, child: Text(b, style: st)),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('POWER', 'QTY', head: true),
          for (final x in open ? g.items : g.items.take(cap)) row(SavedGroup.power(x), SavedGroup.qty(x)),
          if (g.items.length > cap)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              alignment: Alignment.centerLeft,
              child: LinkBtn(
                open ? 'Show fewer' : 'Show all ${g.items.length} powers',
                size: 12,
                onTap: () => setState(() => open ? _open.remove(key) : _open.add(key)),
              ),
            ),
          row('${g.items.length} powers', g.total, total: true),
        ],
      ),
    );
  }

  Widget _card(AppColors c, SavedGroup g) {
    final item = g.first;
    final many = g.items.length > 1;
    final ids = g.ids;
    final isBusy = ids.any(_busyIds.contains);
    final subParts = [
      g.isBulk ? 'Bulk' : 'Parcel',
      if (many) ...[
        '${g.items.length} powers',
        g.total,
      ] else ...[
        if (SavedGroup.power(item).isNotEmpty) SavedGroup.power(item),
        if (SavedGroup.qty(item).isNotEmpty) SavedGroup.qty(item),
      ],
    ];
    final move = LinkBtn(
      isBusy ? 'Moving...' : 'Move to cart',
      size: 12.5,
      onTap: isBusy || ids.isEmpty ? () {} : () => _move(g),
    );
    return Opacity(
      opacity: isBusy ? .55 : .85,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: c.e1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                      if (!many) ...[const SizedBox(height: 4), move],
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
                    onTap: ids.isEmpty ? () {} : () => _delete(g),
                  ),
              ],
            ),
            if (many) ...[
              _table(c, g),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(alignment: Alignment.centerLeft, child: move),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final groups = SavedGroup.of([
      for (final x in widget.items)
        if (x.id == null || !_removedIds.contains(x.id)) x,
    ]);
    if (groups.isEmpty) return widget.empty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Sec('Saved for later · ${groups.length}', margin: widget.titleMargin),
        Gap([for (final g in groups) _card(c, g)]),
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
