import 'package:air_smart_lens/Screens/Home_Screen/Provider/checkoutProvider.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/CheckoutResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;
import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart' as details_res;
import 'package:air_smart_lens/core/Data/responseModel/rangeProductsResModel.dart' as range_res;
import 'package:air_smart_lens/core/Network/apistate.dart';
import 'package:air_smart_lens/core/models.dart';
import 'package:air_smart_lens/data/mock_ordering_api.dart';
import 'package:air_smart_lens/services/device_store.dart';
import 'package:air_smart_lens/services/sound_service.dart';
import 'package:air_smart_lens/state/app_scope.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'package:air_smart_lens/ui/screens/order_screens.dart';
import 'package:air_smart_lens/ui/screens/parcel_screens.dart';
import 'package:air_smart_lens/ui/screens/range_screens.dart';
import 'package:air_smart_lens/ui/screens/stock_screens.dart';
import 'package:air_smart_lens/ui/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService() : super(ApiState(Dio()));

  final List<({String orderType, String unit, List<AddToCartBodyItem> items})> addCalls = [];
  bool failAddToCart = false;
  String addErrorMessage = 'Cart failed';
  bool savedForLaterCheckout = false;
  String? checkedOutOrderType;

  @override
  Future<AddToCartResModel> addToCart({
    required List<AddToCartBodyItem> items,
    String unit = 'pair',
    String orderType = 'parcel',
  }) async {
    addCalls.add((orderType: orderType, unit: unit, items: items));
    if (failAddToCart) {
      return AddToCartResModel(error: true, code: 1, message: addErrorMessage);
    }
    return AddToCartResModel(error: false, code: 0, message: 'Added');
  }

  @override
  Future<CheckoutResModel> checkoutOrder({
    required String orderType,
    String paymentMode = 'Credit',
    bool isUrgentDelivery = false,
    String deliveryPartner = 'Blue Dart',
  }) async {
    checkedOutOrderType = orderType;
    if (savedForLaterCheckout) {
      return CheckoutResModel(
        error: false,
        code: 1200,
        message: 'Nothing is in stock now, so no order was placed. Your lines are in Saved for later.',
        data: {
          '_id': null,
          'order_number': null,
          'saved_for_later': {
            'lines': 1,
            'items': [
              {'name': 'VISHAL PG HC 1.56', 'qty': 2}
            ],
          },
        },
      );
    }
    return CheckoutResModel(
      error: false,
      code: 0,
      message: 'Placed',
      data: {'order_number': 'SO-9001'},
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> makeState() async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await s.init();
    return s;
  }

  test('ProductDetailsResModel parses decimal range & price values', () {
    final res = details_res.ProductDetailsResModel.fromJson({
      'error': false,
      'code': 0,
      'data': {
        '_id': '67a1234567890abcdef12345',
        'brand': 'ZEISS',
        'product_name': 'Zeiss ClearView 1.60',
        'lens_type': 'Single Vision',
        'index': 1.6,
        'diameter': 70.0,
        'min_sph': -6.25,
        'max_sph': 4.5,
        'min_cyl': -2.0,
        'max_cyl': -0.25,
        'step_sph': 0.25,
        'step_cyl': 0.25,
        'min_add': 1.0,
        'max_add': 3.0,
        'axis': 180.0,
        'customer_price': 450.5,
        'available': true,
      },
    });
    expect(res.data?.minSph, -6.25);
    expect(res.data?.maxCyl, -0.25);
    expect(res.data?.customerPrice, 450.5);
  });

  test('API brand product Order by power matches power in fxMatch', () async {
    final s = await makeState();
    final p = s.registerApiProduct(
      catalog_res.ListElement(
        id: '67a1234567890abcdef12345',
        brand: 'KOPPERX',
        productName: 'KopperX Pro 1.60',
        lensType: 'Single Vision',
        index: 1.6,
        minSph: -8,
        maxSph: 6,
        minCyl: -2,
        maxCyl: 0,
        customerPrice: 320,
        available: true,
      ),
      fallbackLensType: 'SV',
    );

    s.openProduct(p.id);
    s.productParcel(p.id);

    final fxm = s.fxMatch(s.rxModeInfo(s.lens).m);
    expect(fxm, isNotNull);
    expect(fxm!.p.id, p.id);
    expect(fxm.mto, isFalse);

    s.dispose();
  });

  testWidgets('Order by power wheels & chart call add-to-cart API before local cart update and checkout', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeAuthService();

    final p = s.registerApiProduct(
      catalog_res.ListElement(
        id: '67a1234567890abcdef99999',
        brand: 'ESSILOR',
        productName: 'Essilor Crizal 1.56',
        lensType: 'Single Vision',
        index: 1.56,
        minSph: -6,
        maxSph: 4,
        minCyl: -2,
        maxCyl: 0,
        customerPrice: 500,
        available: true,
      ),
      fallbackLensType: 'SV',
    );

    s.openProduct(p.id);
    s.productParcel(p.id);
    s.setField('sph', -2.0);
    s.setField('cyl', -0.5);
    s.aqStep(1); // 1.5 pairs

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: AnimatedBuilder(
                animation: s,
                builder: (ctx, _) => Row(children: [rxScreen(ctx, s).foot ?? const SizedBox.shrink()]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Tapping Add in Wheels mode calls POST /customer/order/add-to-cart first
    await tester.tap(find.textContaining('Add'));
    await tester.pump();
    await tester.pump();

    expect(fakeAuth.addCalls.length, 1);
    expect(fakeAuth.addCalls.first.orderType, 'parcel');
    expect(fakeAuth.addCalls.first.unit, 'pair');
    expect(fakeAuth.addCalls.first.items.single.productId, '67a1234567890abcdef99999');
    expect(fakeAuth.addCalls.first.items.single.sph, -2.0);
    expect(fakeAuth.addCalls.first.items.single.cyl, -0.5);
    expect(fakeAuth.addCalls.first.items.single.quantity, 1.5);
    expect(s.cart.length, 1);
    expect(s.checkoutGroup, 'parcel');

    // If API fails, local cart is NOT modified and error toast is shown
    fakeAuth.failAddToCart = true;
    fakeAuth.addErrorMessage = 'Out of stock on server';
    await tester.tap(find.textContaining('Add'));
    await tester.pump();
    await tester.pump();
    expect(s.cart.length, 1);
    expect(s.toastMsg, 'Out of stock on server');

    // Switch to Power chart mode, enter a cell quantity, and tap Add
    fakeAuth.failAddToCart = false;
    s.setPview('chart');
    final cellKey = s.logic.lineGrid(p, s.pcLi!).cells.first;
    s.chartType(cellKey, 2);
    await tester.pump();

    await tester.tap(find.textContaining('Add 1'));
    await tester.pump();
    await tester.pump();

    expect(fakeAuth.addCalls.length, 3);
    expect(fakeAuth.addCalls.last.items.single.productId, '67a1234567890abcdef99999');
    expect(fakeAuth.addCalls.last.items.single.quantity, 2);
    expect(s.cart.length, 2);

    // Checkout sends orderType 'parcel'
    final orderNo = await postCheckout(fakeAuth, orderType: s.checkoutGroup);
    expect(orderNo, 'SO-9001');
    expect(fakeAuth.checkedOutOrderType, 'parcel');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });

  test('apiMatchFor filters out lenses outside power, axis, or ADD range', () async {
    final s = await makeState();
    s.chooseLens('KT');
    s.setField('sph', -2.0);
    s.setField('cyl', -0.5);
    s.setField('axis', 90);
    s.setField('add', 2.0);

    // Plus-only KT lens should NOT match -2.00
    final plusOnly = s.apiMatchFor(
      catalog_res.ListElement(
        id: 'kt-plus-only',
        brand: 'VISHAL',
        productName: 'KT Plus',
        lensType: 'KT',
        minSph: 0.25,
        maxSph: 3.0,
        minCyl: -2.0,
        maxCyl: 0.0,
        minAdd: 1.0,
        maxAdd: 3.0,
        available: true,
      ),
    );
    expect(plusOnly, isNull);

    // KT lens fixed at axis 180 should NOT match axis 90
    final axis180Only = s.apiMatchFor(
      catalog_res.ListElement(
        id: 'kt-axis-180',
        brand: 'VISHAL',
        productName: 'KT 180',
        lensType: 'KT',
        minSph: -4.0,
        maxSph: 4.0,
        minCyl: -2.0,
        maxCyl: 0.0,
        axis: 180,
        minAdd: 1.0,
        maxAdd: 3.0,
        available: true,
      ),
    );
    expect(axis180Only, isNull);

    // KT lens with ADD 1.0..1.75 should NOT match ADD 2.0
    final lowAddOnly = s.apiMatchFor(
      catalog_res.ListElement(
        id: 'kt-low-add',
        brand: 'VISHAL',
        productName: 'KT Low Add',
        lensType: 'KT',
        minSph: -4.0,
        maxSph: 4.0,
        minCyl: -2.0,
        maxCyl: 0.0,
        axis: 90,
        minAdd: 1.0,
        maxAdd: 1.75,
        available: true,
      ),
    );
    expect(lowAddOnly, isNull);

    // Matching KT lens succeeds
    final validKt = s.apiMatchFor(
      catalog_res.ListElement(
        id: 'kt-valid',
        brand: 'VISHAL',
        productName: 'KT Valid',
        lensType: 'KT',
        minSph: -4.0,
        maxSph: 4.0,
        minCyl: -2.0,
        maxCyl: 0.0,
        axis: 90,
        minAdd: 1.0,
        maxAdd: 3.0,
        available: true,
      ),
    );
    expect(validKt, isNotNull);
    expect(validKt!.p.apiId, 'kt-valid');

    s.dispose();
  });

  testWidgets('Product page blocks Add to cart and offers Order by power if detail narrows range', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    s.chooseLens('SV');
    s.setField('sph', -2.0);
    s.setField('cyl', -0.5);

    final m = s.apiMatchFor(
      catalog_res.ListElement(
        id: 'sv-123',
        brand: 'ZEISS',
        productName: 'Zeiss SV',
        lensType: 'Single Vision',
        minSph: -6.0,
        maxSph: 4.0,
        minCyl: -2.0,
        maxCyl: 0.0,
        available: true,
      ),
    )!;
    s.openApiMatch(m, n: 1);

    // Server detail says this product is actually plus-only (+0.25 to +4.00)
    final updated = s.updateProductFromDetails(
      details_res.Data(
        id: 'sv-123',
        brand: 'ZEISS',
        productName: 'Zeiss SV',
        lensType: 'Single Vision',
        minSph: 0,
        maxSph: 4,
        minCyl: -2.0,
        maxCyl: 0,
        available: true,
      ),
      existing: m.p,
    );
    final updatedMatch = s.matches[s.prod!.mi!];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: Builder(
                builder: (ctx) => Row(
                  children: [
                    buildProductFootWidget(ctx, s, updated, updatedMatch, s.prod!) ?? const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Add to cart'), findsNothing);
    expect(find.text('Order by power'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });

  testWidgets('Bulk grid Add to cart sends order_type bulk and completes checkout', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeAuthService();

    final p = s.registerApiProduct(
      catalog_res.ListElement(
        id: 'bulk-prod-001',
        brand: 'ESSILOR',
        productName: 'Essilor Bulk 1.56',
        lensType: 'Single Vision',
        index: 1.56,
        minSph: -4,
        maxSph: 2,
        minCyl: -2,
        maxCyl: 0,
        customerPrice: 500,
        available: true,
      ),
      fallbackLensType: 'SV',
    );

    s.toStock();
    s.pickStockType('SV');
    s.pickProduct(p.id);
    s.pickRange(0);

    final cellKey = s.logic.lineGrid(p, 0).cells.first;
    final expectedRx = s.logic.cellPower(p, cellKey);
    s.gridType(cellKey, 5);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: AnimatedBuilder(
                animation: s,
                builder: (ctx, _) => Row(children: [gridScreen(ctx, s).foot ?? const SizedBox.shrink()]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Error case: server rejects add-to-cart, cart stays empty
    fakeAuth.failAddToCart = true;
    fakeAuth.addErrorMessage = 'Bulk quantity below minimum';
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    await tester.pump();
    expect(s.cart, isEmpty);
    expect(s.toastMsg, 'Bulk quantity below minimum');

    // Success case: sends order_type 'bulk', adds to local bulk cart, navigates to cart
    fakeAuth.failAddToCart = false;
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    await tester.pump();

    expect(fakeAuth.addCalls.length, 2);
    expect(fakeAuth.addCalls.last.orderType, 'bulk');
    expect(fakeAuth.addCalls.last.unit, 'pair');
    expect(fakeAuth.addCalls.last.items.single.productId, 'bulk-prod-001');
    expect(fakeAuth.addCalls.last.items.single.sph, expectedRx.sph);
    expect(fakeAuth.addCalls.last.items.single.cyl, expectedRx.cyl);
    expect(fakeAuth.addCalls.last.items.single.quantity, 5);

    expect(s.screen, 'cart');
    expect(s.cart.length, 1);
    expect(s.cart.single.group, 'bulk');
    expect(s.cart.single.price, 500.0);
    expect(s.checkoutGroup, 'bulk');

    final orderNo = await postCheckout(fakeAuth, orderType: s.checkoutGroup);
    expect(orderNo, 'SO-9001');
    expect(fakeAuth.checkedOutOrderType, 'bulk');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });

  testWidgets('Checkout code 1200 saved_for_later moves lines to Saved for later instead of Order placed', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeAuthService()..savedForLaterCheckout = true;

    final p = s.registerApiProduct(
      catalog_res.ListElement(
        id: 'bulk-oos-001',
        brand: 'VISHAL',
        productName: 'VISHAL PG HC 1.56',
        lensType: 'Single Vision',
        index: 1.56,
        minSph: -4,
        maxSph: 2,
        minCyl: -5,
        maxCyl: 0,
        customerPrice: 400,
        available: true,
      ),
      fallbackLensType: 'SV',
    );

    s.toStock();
    s.pickStockType('SV');
    s.pickProduct(p.id);
    s.pickRange(0);
    final cellKey = s.logic.lineGrid(p, 0).cells.first;
    s.gridType(cellKey, 2);
    s.addGrid();
    s.toCheckout('bulk');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: Row(children: [PlaceOrderBtn(s: s)]),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Place order'));
    await tester.pump();
    await tester.pump();

    expect(s.screen, 'cart');
    expect(s.cart, isEmpty);
    expect(s.saved.length, 1);
    expect(s.lastOrder, isNull);
    expect(s.toastMsg, 'Nothing is in stock now, so no order was placed. Your lines are in Saved for later.');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });

  testWidgets('Shop by range resolves API product with apiId and calls add-to-cart before checkout', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeAuthService();

    // Even if productName/productCode matches a local catalog product, apiId & ptype must be preserved.
    final localFirst = s.catalog.first;
    final item = range_res.RangeProductItem.fromJson({
      'product_id': 'range-api-999',
      'product_name': localFirst.name,
      'product_code': localFirst.name,
      'brand': localFirst.brand,
      'lens_type': 'Single Vision',
      'index': 1.56,
      'min_sph': -6.0,
      'max_sph': 0.0,
      'min_cyl': -2.0,
      'max_cyl': 0.0,
      'price': 350,
      'available': true,
    });

    final p = resolveProductFromRangeItem(s, item, LensType.sv);
    expect(p.apiId, 'range-api-999');
    expect(p.ptype, LensType.sv);

    s.parcelInRange(p.id, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: AnimatedBuilder(
                animation: s,
                builder: (ctx, _) => Row(children: [rxScreen(ctx, s).foot ?? const SizedBox.shrink()]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.textContaining('Add'));
    await tester.pump();
    await tester.pump();

    expect(fakeAuth.addCalls.length, 1);
    expect(fakeAuth.addCalls.first.items.single.productId, 'range-api-999');
    expect(s.cart.length, 1);

    final orderNo = await postCheckout(fakeAuth, orderType: s.checkoutGroup);
    expect(orderNo, 'SO-9001');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });
}
