import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Screens/Home_Screen/Provider/NotificationAllMarkReadProvider.dart';
import '../../Screens/Home_Screen/Provider/NotificationMarkReadProvider.dart';
import '../../Screens/Home_Screen/Provider/NotificationUnreadCountProvider.dart';
import '../../Screens/Home_Screen/Provider/NotificationsProvider.dart';
import '../../core/Data/responseModel/NotificationsResModel.dart';
import '../../core/Utils/pretty.dio.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../lens3d.dart' show LoaderLens;
import '../shell.dart';
import '../theme.dart';
import '../page_end_loader.dart';
import '../widgets.dart';

ScreenView notificationsScreen(BuildContext context, AppState s) => ScreenView([
      NotificationsScreenWidget(s: s),
    ]);

class NotificationsScreenWidget extends ConsumerStatefulWidget {
  final AppState s;
  const NotificationsScreenWidget({super.key, required this.s});

  @override
  ConsumerState<NotificationsScreenWidget> createState() => _NotificationsScreenWidgetState();
}

enum _NotificationFilter { all, unread }

class _NotificationsScreenWidgetState extends ConsumerState<NotificationsScreenWidget> {
  _NotificationFilter _filter = _NotificationFilter.all;
  final Set<String> _readIds = <String>{};
  final Set<String> _markingIds = <String>{};
  bool _isMarkingAllRead = false;

  static const _filters = [
    (_NotificationFilter.all, 'All'),
    (_NotificationFilter.unread, 'Unread'),
  ];

  bool _isRead(NotificationItem item) {
    final id = item.id ?? '';
    return (item.isRead ?? false) || (id.isNotEmpty && _readIds.contains(id));
  }

  Future<void> _markRead(NotificationItem item) async {
    final id = item.id;
    if (id == null || id.isEmpty || _isRead(item) || _markingIds.contains(id) || _isMarkingAllRead) {
      return;
    }

    setState(() {
      _readIds.add(id);
      _markingIds.add(id);
    });

    final provider = notificationMarkReadProvider(id);
    ref.invalidate(provider);
    final sub = ref.listenManual(provider, (_, __) {});
    try {
      final res = await ref.read(provider.future);
      if (!mounted) return;

      if (res.error == true) {
        setState(() {
          _readIds.remove(id);
          _markingIds.remove(id);
        });
        widget.s.toast(res.message ?? 'Failed to mark notification as read');
        return;
      }

      setState(() {
        _markingIds.remove(id);
        _readIds.add(res.data?.id ?? id);
      });

      ref.invalidate(notificationUnreadCountProvider);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _readIds.remove(id);
        _markingIds.remove(id);
      });
      final msg = e is DioException ? getDioErrorMessage(e) : e.toString();
      widget.s.toast(msg);
    } finally {
      sub.close();
    }
  }

  Future<void> _markAllRead(List<NotificationItem> items) async {
    if (_isMarkingAllRead) return;
    setState(() => _isMarkingAllRead = true);

    ref.invalidate(notificationAllMarkReadProvider);
    final sub = ref.listenManual(notificationAllMarkReadProvider, (_, __) {});
    try {
      final res = await ref.read(notificationAllMarkReadProvider.future);
      if (!mounted) return;

      if (res.error == true) {
        setState(() => _isMarkingAllRead = false);
        widget.s.toast(res.message ?? 'Failed to mark notifications as read');
        return;
      }

      setState(() {
        _isMarkingAllRead = false;
        for (final item in items) {
          final id = item.id;
          if (id != null && id.isNotEmpty) _readIds.add(id);
        }
      });

      ref.invalidate(notificationUnreadCountProvider);
      ref.invalidate(notificationsProvider);
      widget.s.toast(res.message ?? 'All notifications marked as read');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isMarkingAllRead = false);
      final msg = e is DioException ? getDioErrorMessage(e) : e.toString();
      widget.s.toast(msg);
    } finally {
      sub.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final notificationsAsync = ref.watch(notificationsProvider);

    return notificationsAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Notifications', right: BagBtn(cartOnly: true)),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoaderLens(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading notifications...',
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
      error: (e, st) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Hd('Notifications', right: BagBtn(cartOnly: true)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: c.bad),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load notifications',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: c.ink2),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SBtn(
                        'Retry',
                        onTap: () => ref.invalidate(notificationsProvider),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      data: (page) {
        final items = page.items;
        if (items.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Hd('Notifications', right: BagBtn(cartOnly: true)),
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Column(
                  children: [
                    const EmptyState(
                      'No notifications yet',
                      'Updates about your orders, invoices and account will appear here.',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SBtn(
                          'Refresh',
                          onTap: () => ref.invalidate(notificationsProvider),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final localUnreadCount = items.where((x) => !_isRead(x)).length;
        final locallyReadFromServer = items.where((x) => !(x.isRead ?? false) && x.id != null && _readIds.contains(x.id)).length;
        final serverUnread = page.first.data?.unreadCount;
        final remainingServerUnread = serverUnread == null ? 0 : (serverUnread - locallyReadFromServer).clamp(0, serverUnread);
        final unreadCount = math.max(localUnreadCount, remainingServerUnread);
        final filtered = _filter == _NotificationFilter.unread ? items.where((x) => !_isRead(x)).toList() : items;

        final now = DateTime.now();
        final sections = <String, List<NotificationItem>>{};
        for (final item in filtered) {
          final label = _sectionLabel(item.createdAt, now);
          sections.putIfAbsent(label, () => []).add(item);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Hd('Notifications', right: BagBtn(cartOnly: true)),
            Row(
              children: [
                Expanded(
                  child: Text(
                    unreadCount > 0 ? '$unreadCount unread update${unreadCount == 1 ? '' : 's'}' : 'All caught up',
                    style: AppText.small(c),
                  ),
                ),
                if (unreadCount > 0)
                  LinkBtn(
                    _isMarkingAllRead ? 'Marking...' : 'Mark all read',
                    onTap: _isMarkingAllRead ? null : () => _markAllRead(items),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Strip(
              gap: 8,
              padding: const EdgeInsets.only(bottom: 4),
              children: [
                for (final f in _filters)
                  ChipBtn(
                    f.$1 == _NotificationFilter.unread && unreadCount > 0 ? '${f.$2} ($unreadCount)' : f.$2,
                    on: _filter == f.$1,
                    onTap: () => setState(() => _filter = f.$1),
                  ),
              ],
            ),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Column(
                  children: [
                    const EmptyState(
                      'All caught up',
                      'You have read all your recent updates.',
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SBtn(
                          'Show all',
                          onTap: () => setState(() => _filter = _NotificationFilter.all),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              for (final entry in sections.entries) ...[
                Sec(entry.key),
                Gap([
                  for (final item in entry.value)
                    _NotificationCard(
                      item: item,
                      isRead: _isRead(item),
                      now: now,
                      onTap: () => _markRead(item),
                    ),
                ]),
              ],
            // Also under "All caught up": with the Unread filter, older pages may still hold unread updates.
            PageEndLoader(
              hasMore: page.hasMore,
              loading: page.loadingMore,
              onLoadMore: () => ref.read(notificationsProvider.notifier).loadMore(),
            ),
          ],
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final bool isRead;
  final DateTime now;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.isRead,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final unread = !isRead;
    final visual = _typeVisual(c, item.type);
    final badge = _typeBadge(item.type);
    final timeLabel = _formatRelativeTime(item.createdAt, now);
    final metaLine = _buildMetadataLine(item.metadata);

    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: unread ? c.card : c.card2,
          borderRadius: BorderRadius.circular(14),
          boxShadow: unread ? c.e1 : null,
          border: Border.all(
            color: unread ? c.navy.withValues(alpha: c.dark ? 0.28 : 0.16) : c.line,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: unread ? visual.$3 : c.sunk,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: SvgIcon(visual.$1, size: 21, color: unread ? visual.$2 : c.ink2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (unread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(color: c.navy, shape: BoxShape.circle),
                        ),
                      Expanded(
                        child: Text(
                          item.title?.trim().isNotEmpty == true ? item.title!.trim() : 'Notification',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                            height: 1.25,
                            color: c.ink,
                          ),
                        ),
                      ),
                      if (timeLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          timeLabel,
                          style: TextStyle(fontSize: 11, color: unread ? c.ink2 : c.mute),
                        ),
                      ],
                    ],
                  ),
                  if (item.message?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.message!.trim(),
                      style: TextStyle(fontSize: 12, height: 1.4, color: c.ink2),
                    ),
                  ],
                  if (metaLine.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      metaLine,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.ink2,
                        fontFeatures: kTabular,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Pill(badge.$1, kind: badge.$2),
                      if (item.metadata?.orderNumber?.trim().isNotEmpty == true)
                        Text(
                          item.metadata!.orderNumber!.trim(),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: c.ink2,
                            fontFeatures: kTabular,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _sectionLabel(DateTime? dt, DateTime now) {
  if (dt == null) return 'Updates';
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(dt.year, dt.month, dt.day);
  final diffDays = today.difference(date).inDays;
  if (diffDays == 0) return 'Today';
  if (diffDays == 1) return 'Yesterday';
  return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
}

String _formatRelativeTime(DateTime? dt, DateTime now) {
  if (dt == null) return '';
  final diff = now.difference(dt);
  if (diff.inSeconds >= 0 && diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes >= 1 && diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours >= 1 && diff.inHours < 24 && dt.day == now.day && dt.month == now.month && dt.year == now.year) {
    return '${diff.inHours}h ago';
  }
  return '${dt.day} ${_months[dt.month - 1]}';
}

String _buildMetadataLine(NotificationMetadata? meta) {
  if (meta == null) return '';
  final parts = <String>[];
  if (meta.deliveryPartner?.trim().isNotEmpty == true) {
    parts.add(meta.deliveryPartner!.trim());
  }
  if (meta.trackingNumber?.trim().isNotEmpty == true) {
    parts.add('Tracking ${meta.trackingNumber!.trim()}');
  }
  if (meta.shippedWeightKg != null) {
    parts.add('${meta.shippedWeightKg} kg');
  }
  return parts.join(' · ');
}

(String, String) _typeBadge(String? rawType) {
  final t = (rawType ?? '').trim().toUpperCase();
  return switch (t) {
    'ORDER_DELIVERED' => ('Delivered', 'good'),
    'ORDER_DISPATCHED' => ('Dispatched', 'good'),
    'ORDER_CONFIRMED' || 'ORDER_PLACED' => ('Order', 'good'),
    'ORDER_CANCELLED' => ('Cancelled', 'bad'),
    'INVOICE_GENERATED' => ('Invoice', 'n'),
    'PAYMENT_RECEIVED' || 'PAYMENT_CREDITED' => ('Payment', 'good'),
    _ when t.startsWith('ORDER_') => (titlecase(t.substring(6).replaceAll('_', ' ')), 'n'),
    _ when t.startsWith('INVOICE_') => ('Invoice', 'n'),
    _ when t.startsWith('PAYMENT_') => ('Payment', 'good'),
    _ when t.contains('STOCK') || t.contains('PREORDER') => ('Stock', 'warn'),
    _ when t.isNotEmpty => (titlecase(t.replaceAll('_', ' ')), 'n'),
    _ => ('Update', 'n'),
  };
}

(IconDef, Color, Color) _typeVisual(AppColors c, String? rawType) {
  final t = (rawType ?? '').trim().toUpperCase();
  if (t == 'ORDER_CANCELLED') return (Ic.x, c.bad, c.badSoft);
  if (t.startsWith('ORDER_')) return (Ic.truck, c.good, c.goodSoft);
  if (t.startsWith('INVOICE_')) return (Ic.mi['file']!, c.navy, c.sunk);
  if (t.startsWith('PAYMENT_')) return (Ic.mi['swap']!, c.good, c.goodSoft);
  if (t.contains('STOCK') || t.contains('PREORDER')) return (Ic.mi['clock']!, c.warn, c.warnSoft);
  return (Ic.bell, c.ink2, c.sunk);
}
