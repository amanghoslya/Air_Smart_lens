import 'package:air_smart_lens/core/orderWindow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Screens/Browse_Screen/Provider/getProfileProvider.dart';
import '../Screens/Home_Screen/Provider/OrderListProvider.dart';
import '../Screens/Home_Screen/Provider/cartSyncProvider.dart' show cartErrorText;
import '../core/AuthService/AuthServiceProvider.dart';
import '../core/Data/responseModel/OrderListResModel.dart';
import '../core/format.dart';
import '../core/js_compat.dart';
import 'theme.dart';
import 'widgets.dart';

/// Change order on an order card: lower the quantity of a line or remove it, as on the website. The order keeps its
/// number. Looks like the Cancel order box.
void showChangeOrderDialog(BuildContext context, ListElement order, String orderNum) => showDialog<void>(
      context: context,
      builder: (_) => _ChangeOrderDialog(order: order, orderNum: orderNum),
    );

class _ChangeOrderDialog extends ConsumerStatefulWidget {
  final ListElement order;
  final String orderNum;
  const _ChangeOrderDialog({required this.order, required this.orderNum});

  @override
  ConsumerState<_ChangeOrderDialog> createState() => _ChangeOrderDialogState();
}

class _ChangeOrderDialogState extends ConsumerState<_ChangeOrderDialog> {
  late final List<OrderLineEdit> _lines = [for (final x in widget.order.items ?? const <Item>[]) OrderLineEdit.of(x)];
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    String? wrong;
    if (!canChangeOrder(widget.order)) {
      wrong = 'This order can no longer be changed.';
    } else if (!_lines.any((x) => x.changed)) {
      wrong = 'Lower a quantity or remove a line to change the order.';
    } else if (_lines.every((x) => x.qty <= 0)) {
      wrong = 'To remove every line, use Cancel order.';
    }
    if (wrong != null) return setState(() => _error = wrong);

    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final id = (widget.order.id ?? '').isNotEmpty ? widget.order.id! : (widget.order.orderNumber ?? '');
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final res = await container.read(authServiceProvider).changeOrder(id: id, items: [for (final x in _lines) x.toJson()]);
      if (res.error == true) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = res.message ?? 'Could not change the order. Try again.';
          });
        }
        return;
      }
      container.invalidate(orderListProvider);
      container.invalidate(getProfileProvider); // the credit comes back
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(res.message?.trim().isNotEmpty == true ? res.message! : 'Order updated'),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = cartErrorText(e, 'Something went wrong. Please try again.');
        });
      }
    }
  }

  Widget _line(OrderLineEdit x, bool isDark) {
    final p = x.item.productId;
    final name = [p?.brand, p?.lensType, p?.coating].map((v) => v?.trim() ?? '').where((v) => v.isNotEmpty).join(' · ');
    final cyl = x.item.cyl ?? 0;
    final add = x.item.add is num ? x.item.add as num : 0;
    final power = [
      'SPH ${fmt(x.item.sph ?? 0)}',
      if (cyl != 0) 'CYL ${fmt(cyl)}',
      if (cyl != 0 && (x.item.axis ?? 0) != 0) '${x.item.axis}°',
      if (add != 0) 'ADD ${fmt(add.toDouble())}',
      'Ordered: ${jsNum(x.original)} ${x.unit}${x.original == 1 ? '' : 's'}',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2430) : const Color(0xFFFAF8F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFF0ECE4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? 'Lens' : name,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF111827)),
          ),
          const SizedBox(height: 2),
          Text(power, style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white60 : const Color(0xFF6B7280))),
          const SizedBox(height: 8),
          Row(
            children: [
              _round(Icons.remove, 'Less', isDark, _saving || x.qty <= 0 ? null : () => setState(x.less)),
              SizedBox(
                width: 48,
                child: Text(
                  jsNum(x.qty),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF111827)),
                ),
              ),
              _round(Icons.add, 'More', isDark, _saving || x.qty >= x.original ? null : () => setState(x.more)),
              const Spacer(),
              if (x.qty > 0)
                LinkBtn('Remove', size: 12.5, onTap: _saving ? () {} : () => setState(() => x.qty = 0))
              else
                const Text('Removed', style: TextStyle(fontSize: 12.5, color: Color(0xFFE53935))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _round(IconData icon, String label, bool isDark, VoidCallback? onTap) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Opacity(
            opacity: onTap == null ? .4 : 1,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isDark ? const Color(0xFF475569) : const Color(0xFFD1D5DB)),
              ),
              child: Icon(icon, size: 16, color: isDark ? Colors.white70 : const Color(0xFF374151)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isDark = c.dark;
    final divider = Divider(height: 1, color: isDark ? const Color(0xFF262D3D) : const Color(0xFFF1F5F9));
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          color: isDark ? const Color(0xFF161922) : Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Change order',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF111827)),
              ),
              const SizedBox(height: 4),
              Text('Order ${widget.orderNum}', style: TextStyle(fontSize: 13, color: isDark ? Colors.white60 : const Color(0xFF6B7280))),
              const SizedBox(height: 14),
              divider,
              const SizedBox(height: 14),
              Text(
                'You can lower a quantity or remove a line until 5:00 pm. To add a lens, place a new order.',
                style: TextStyle(fontSize: 12.5, height: 1.4, color: isDark ? Colors.white70 : const Color(0xFF374151)),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Gap([for (final x in _lines) _line(x, isDark)], gap: 8),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C))),
              ],
              const SizedBox(height: 16),
              divider,
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: _saving ? null : () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2430) : Colors.white,
                        border: Border.all(color: isDark ? const Color(0xFF475569) : const Color(0xFFD1D5DB)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Close',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : const Color(0xFF374151)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _saving ? null : _save,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(color: isDark ? Colors.white : c.navy, borderRadius: BorderRadius.circular(999)),
                      child: _saving
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: isDark ? Colors.black : c.onNavy, strokeWidth: 2),
                            )
                          : Text(
                              'Save changes',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.black : c.onNavy),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
