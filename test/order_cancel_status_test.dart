import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/responseModel/OrderListResModel.dart';
import 'package:air_smart_lens/core/Network/apistate.dart';
import 'package:air_smart_lens/data/mock_ordering_api.dart';
import 'package:air_smart_lens/services/device_store.dart';
import 'package:air_smart_lens/services/sound_service.dart';
import 'package:air_smart_lens/state/app_scope.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'package:air_smart_lens/ui/screens/order_screens.dart';
import 'package:air_smart_lens/ui/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeOrderAuthService extends AuthService {
  final List<ListElement> orders;
  _FakeOrderAuthService(this.orders) : super(ApiState(Dio()));

  @override
  Future<OrderListResModel> orderListData({int? page, int? limit}) async {
    return OrderListResModel(
      error: false,
      code: 0,
      data: Data(
        total: orders.length,
        page: page ?? 1,
        limit: limit ?? 20,
        list: orders,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('canCancelOrderStatus allows only up to PICKING and blocks PACKING onwards', () {
    const allowed = [
      'PLACED',
      'RECEIVED',
      'AWAITING_STOCK',
      'AVAILABILITY_CHECKED',
      'CONFIRMED',
      'PICKING',
    ];
    const blocked = [
      'PACKING',
      'DISPATCHED',
      'DELIVERED',
      'CANCELLED',
    ];

    for (final s in allowed) {
      expect(canCancelOrderStatus(s), isTrue, reason: '$s should be cancellable');
      expect(canCancelOrderStatus(s.toLowerCase()), isTrue, reason: '$s lowercase should be cancellable');
      expect(canCancelOrderStatus(s, isDeleted: true), isFalse, reason: 'deleted $s must not be cancellable');
    }

    for (final s in blocked) {
      expect(canCancelOrderStatus(s), isFalse, reason: '$s must not be cancellable');
    }

    expect(canCancelOrderStatus(null), isFalse);
    expect(canCancelOrderStatus(''), isFalse);
  });

  testWidgets('OrdersScreenWidget shows Cancel order only up to PICKING and hides it from PACKING onwards', (tester) async {
    final s = AppState(
      api: MockOrderingApi(),
      sound: SoundService(),
      store: MemoryStore(),
    );
    await tester.runAsync(s.init);

    final fakeAuth = _FakeOrderAuthService([
      ListElement(id: 'o1', orderNumber: 'ORD-PICKING', status: 'PICKING', totalAmount: 500, cartonsCount: 1),
      ListElement(id: 'o2', orderNumber: 'ORD-PACKING', status: 'PACKING', totalAmount: 500, cartonsCount: 1),
      ListElement(id: 'o3', orderNumber: 'ORD-DISPATCHED', status: 'DISPATCHED', totalAmount: 500, cartonsCount: 1),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: SingleChildScrollView(
                child: OrdersScreenWidget(s: s),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#ORD-PICKING'), findsOneWidget);
    expect(find.text('#ORD-PACKING'), findsOneWidget);
    expect(find.text('#ORD-DISPATCHED'), findsOneWidget);
    expect(find.text('Cancel order'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });
}
