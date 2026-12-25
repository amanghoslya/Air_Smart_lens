import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:air_smart_lens/Screens/Home_Screen/Provider/NotificationAllMarkReadProvider.dart';
import 'package:air_smart_lens/Screens/Home_Screen/Provider/NotificationMarkReadProvider.dart';
import 'package:air_smart_lens/Screens/Home_Screen/Provider/NotificationUnreadCountProvider.dart';
import 'package:air_smart_lens/Screens/Home_Screen/Provider/NotificationsProvider.dart';
import 'package:air_smart_lens/Screens/Home_Screen/Provider/brandsProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationAllMarkReadResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationMarkReadResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationUnreadCountResModel .dart';
import 'package:air_smart_lens/core/Data/responseModel/NotificationsResModel.dart';
import 'package:air_smart_lens/data/mock_ordering_api.dart';
import 'package:air_smart_lens/services/sound_service.dart';
import 'package:air_smart_lens/state/app_scope.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'package:air_smart_lens/ui/shell.dart';
import 'package:air_smart_lens/ui/theme.dart';
import 'package:air_smart_lens/ui/widgets.dart';

void main() {
  test('parses notifications API response JSON cleanly', () {
    final res = NotificationsResModel.fromJson({
      'message': 'Notifications fetched successfully',
      'code': 0,
      'error': false,
      'data': {
        'total': 2,
        'unread_count': 1,
        'page': 1,
        'limit': 20,
        'totalPages': 1,
        'list': [
          {
            '_id': '6b07d89d955d60180b61e2c8',
            'type': 'ORDER_DELIVERED',
            'title': 'Order Delivered (SO-21002)',
            'message': 'Your order SO-21002 has been delivered successfully.',
            'entity_type': 'Order',
            'entity_id': '6b06c9f3ecd7ac5dd8b06e57',
            'metadata': {
              'order_id': '6b06c9f3ecd7ac5dd8b06e57',
              'order_number': 'SO-21002',
              'tracking_number': '123456',
              'delivery_partner': 'Blue Dart',
              'shipped_weight_kg': 6,
            },
            'is_read': false,
            'created_at': '2026-11-26T06:58:37.900Z',
          },
          {
            '_id': '6b07d899955d60180b61e2b4',
            'type': 'ORDER_DISPATCHED',
            'title': 'Order Dispatched (SO-21002)',
            'message': 'Your order SO-21002 has been dispatched via Blue Dart. Tracking: 123456.',
            'entity_type': 'Order',
            'entity_id': '6b06c9f3ecd7ac5dd8b06e57',
            'metadata': {
              'order_id': '6b06c9f3ecd7ac5dd8b06e57',
              'order_number': 'SO-21002',
              'tracking_number': '123456',
              'delivery_partner': 'Blue Dart',
              'shipped_weight_kg': 6,
            },
            'is_read': true,
            'created_at': '2026-11-26T06:58:33.599Z',
          },
        ],
      },
    });

    expect(res.data?.total, 2);
    expect(res.data?.list.length, 2);
    expect(res.data?.list.first.id, '6b07d89d955d60180b61e2c8');
    expect(res.data?.list.first.metadata?.orderNumber, 'SO-21002');
    expect(res.data?.list.first.metadata?.deliveryPartner, 'Blue Dart');
    expect(res.data?.list.first.isRead, isFalse);
  });

  testWidgets('home notification icon opens API-backed notifications screen without popup on tap', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final mockRes = NotificationsResModel.fromJson({
      'message': 'Notifications fetched successfully',
      'code': 0,
      'error': false,
      'data': {
        'total': 2,
        'unread_count': 1,
        'page': 1,
        'limit': 20,
        'totalPages': 1,
        'list': [
          {
            '_id': 'n1',
            'type': 'ORDER_DELIVERED',
            'title': 'Order Delivered (SO-21002)',
            'message': 'Your order SO-21002 has been delivered successfully.',
            'metadata': {
              'order_number': 'SO-21002',
              'tracking_number': '123456',
              'delivery_partner': 'Blue Dart',
              'shipped_weight_kg': 6,
            },
            'is_read': false,
            'created_at': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
          },
          {
            '_id': 'n2',
            'type': 'ORDER_DISPATCHED',
            'title': 'Order Dispatched (SO-21001)',
            'message': 'Your order SO-21001 has been dispatched via Blue Dart.',
            'metadata': {  
              'order_number': 'SO-21001',
              'delivery_partner': 'Blue Dart',
            },
            'is_read': true,
            'created_at': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          },
        ],
      },
    });

    final state = AppState(api: MockOrderingApi(), sound: SoundService());
    await tester.runAsync(state.init);
    state.jump('home');

    final mockUnreadRes = NotificationUnreadCountResModel.fromJson({
      'message': 'Unread notifications count fetched successfully',
      'code': 0,
      'error': false,
      'data': {'unread_count': 1},
    });

    final markedIds = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          brandsProvider.overrideWith((ref) async => const []),
          notificationUnreadCountProvider.overrideWith((ref) async => mockUnreadRes),
          notificationsProvider.overrideWith(() => _FakeNotifications(() async => mockRes)),
          notificationMarkReadProvider.overrideWith((ref, id) async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            markedIds.add(id);
            return NotificationMarkReadResModel.fromJson({
              'message': 'Notification marked as read',
              'code': 0,
              'error': false,
              'data': {'_id': id, 'is_read': true},
            });
          }),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            theme: buildTheme(AppColors.light),
            home: const AppShell(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(state.screen, 'home');
    expect(tester.takeException(), isNull);

    final bellFinder = find.byWidgetPredicate((w) => w is IconBtn && w.label == 'Notifications');
    expect(bellFinder, findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(bellFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(state.screen, 'notifications');
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('1 unread update'), findsOneWidget);
    expect(find.text('Order Delivered (SO-21002)'), findsOneWidget);
    expect(find.text('Billing'), findsNothing);
    expect(find.text('Stock'), findsNothing);

    // Filter to Unread hides read items.
    await tester.tap(find.text('Unread (1)'));
    await tester.pump();
    expect(find.text('Order Delivered (SO-21002)'), findsOneWidget);
    expect(find.text('Order Dispatched (SO-21001)'), findsNothing);

    // Tap unread item marks it read immediately with no popup and calls mark-read API.
    await tester.tap(find.text('Order Delivered (SO-21002)'));
    await tester.pumpAndSettle();
    expect(markedIds, ['n1']);
    expect(find.text('Close'), findsNothing);
    expect(find.text('All caught up'), findsNWidgets(2)); // header summary + empty Unread state

    // Back to All shows both items.
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.text('Order Dispatched (SO-21001)'), findsOneWidget);

    await tester.tap(find.byWidgetPredicate((w) => w is IconBtn && w.label == 'Back'));
    await tester.pump();
    expect(state.screen, 'home');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    state.dispose();
  });

  testWidgets('tapping Mark all read calls mark-all-read API and marks all notifications read', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    var markAllCalled = 0;
    var allReadOnServer = false;

    final state = AppState(api: MockOrderingApi(), sound: SoundService());
    await tester.runAsync(state.init);
    state.jump('notifications');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationUnreadCountProvider.overrideWith((ref) async {
            return NotificationUnreadCountResModel.fromJson({
              'message': 'OK',
              'code': 0,
              'error': false,
              'data': {'unread_count': allReadOnServer ? 0 : 2},
            });
          }),
          notificationsProvider.overrideWith(() => _FakeNotifications(() async {
            return NotificationsResModel.fromJson({
              'message': 'Notifications fetched successfully',
              'code': 0,
              'error': false,
              'data': {
                'total': 2,
                'unread_count': allReadOnServer ? 0 : 2,
                'page': 1,
                'limit': 20,
                'totalPages': 1,
                'list': [
                  {
                    '_id': 'n1',
                    'type': 'ORDER_DELIVERED',
                    'title': 'Order Delivered (SO-21002)',
                    'message': 'Delivered.',
                    'is_read': allReadOnServer,
                    'created_at': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
                  },
                  {
                    '_id': 'n2',
                    'type': 'ORDER_DISPATCHED',
                    'title': 'Order Dispatched (SO-21003)',
                    'message': 'Dispatched.',
                    'is_read': allReadOnServer,
                    'created_at': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
                  },
                ],
              },
            });
          })),
          notificationAllMarkReadProvider.overrideWith((ref) async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            markAllCalled++;
            allReadOnServer = true;
            return NotificationAllMarkReadResModel.fromJson({
              'message': 'All notifications marked as read',
              'code': 0,
              'error': false,
              'data': {'modified_count': 2},
            });
          }),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            theme: buildTheme(AppColors.light),
            home: const AppShell(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('2 unread updates'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(markAllCalled, 1);
    expect(find.text('All caught up'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    state.dispose();
  });

  testWidgets('tapping unread notification reverts read state if mark-read API returns error', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState(api: MockOrderingApi(), sound: SoundService());
    await tester.runAsync(state.init);
    state.jump('notifications');

    final mockRes = NotificationsResModel.fromJson({
      'message': 'Notifications fetched successfully',
      'code': 0,
      'error': false,
      'data': {
        'total': 1,
        'unread_count': 1,
        'page': 1,
        'limit': 20,
        'totalPages': 1,
        'list': [
          {
            '_id': '6b1136dcc680ea53acfc7f85',
            'type': 'RX_REQUEST_QUOTED',
            'title': 'RX request quoted',
            'message': 'RXR-2026-0001 quoted.',
            'is_read': false,
            'created_at': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
          },
        ],
      },
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationsProvider.overrideWith(() => _FakeNotifications(() async => mockRes)),
          notificationMarkReadProvider.overrideWith((ref, id) async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            return NotificationMarkReadResModel.fromJson({
              'message': 'Unable to mark as read',
              'code': 1,
              'error': true,
              'data': null,
            });
          }),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            theme: buildTheme(AppColors.light),
            home: const AppShell(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('1 unread update'), findsOneWidget);

    await tester.tap(find.text('RX request quoted'));
    await tester.pumpAndSettle();

    expect(find.text('1 unread update'), findsOneWidget);
    expect(find.text('Unable to mark as read'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    state.dispose();
  });
}

/// Serves one answer as the only page, in place of GET /customer/notifications/list.
class _FakeNotifications extends NotificationsNotifier {
  final Future<NotificationsResModel> Function() _load;
  _FakeNotifications(this._load);

  @override
  Future<NotificationsResModel> fetchPage(int page, int limit) => _load();
}
