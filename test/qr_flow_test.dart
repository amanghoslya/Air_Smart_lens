import 'dart:convert';

import 'package:air_smart_lens/Screens/Home_Screen/Provider/qrProvider.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/AddToCartResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/GenrateLensQrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;
import 'package:air_smart_lens/core/Data/responseModel/productDetailsResModel.dart' as details_res;
import 'package:air_smart_lens/core/Network/apistate.dart';
import 'package:air_smart_lens/data/mock_ordering_api.dart';
import 'package:air_smart_lens/services/device_store.dart';
import 'package:air_smart_lens/services/sound_service.dart';
import 'package:air_smart_lens/state/app_scope.dart';
import 'package:air_smart_lens/state/app_state.dart';
import 'package:air_smart_lens/ui/qr_sheet.dart';
import 'package:air_smart_lens/ui/screens/scan_screen.dart';
import 'package:air_smart_lens/ui/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeQrAuthService extends AuthService {
  _FakeQrAuthService() : super(ApiState(Dio()));

  GenrateLensQrCodeBodyModel? lastGenerateBody;
  final List<String> resolvedIds = [];
  final List<String> deletedIds = [];
  final List<List<AddToCartBodyItem>> addToCartItems = [];

  List<QrCodeRecord> savedQrs = [
    QrCodeRecord(
      id: 'qr-saved-101',
      productId: 'prod-qr-1',
      eye: 'P',
      rx: Rx(sph: -2, cyl: -0.5, axis: 180, add: 0),
      label: 'Mr Sharma',
      productName: 'Zeiss ClearView 1.60',
      brand: 'ZEISS',
      lensType: 'Single Vision',
    ),
  ];

  @override
  Future<GenrateLensQrCodeResModel> generateLensQrCodeData({
    GenrateLensQrCodeBodyModel? body,
    String? productId,
    String? eye,
    Rx? rx,
    String? productLId,
    Rx? rxL,
    num? sph,
    num? cyl,
    int? axis,
    num? add,
    String? label,
  }) async {
    final req = body ??
        GenrateLensQrCodeBodyModel(
          productId: productId,
          eye: eye,
          rx: rx,
          productLId: productLId,
          rxL: rxL,
          label: label,
        );
    lastGenerateBody = req;
    return GenrateLensQrCodeResModel(
      error: false,
      code: 0,
      message: 'QR generated',
      data: {
        '_id': 'qr-created-777',
        'productId': req.productId,
        'eye': req.eye,
        'rx': req.rx?.toJson(),
        'productLId': req.productLId,
        'rxL': req.rxL?.toJson(),
        'label': req.label,
      },
    );
  }

  @override
  Future<QrListResModel> getQrCodesData({int pageNo = 1, int limit = 20}) async {
    return QrListResModel(error: false, code: 0, items: List.of(savedQrs));
  }

  @override
  Future<QrResolveResModel> resolveQrCodeData({required String qrId}) async {
    resolvedIds.add(qrId);
    return QrResolveResModel(
      error: false,
      code: 0,
      record: savedQrs.firstWhere(
        (e) => e.id == qrId,
        orElse: () => QrCodeRecord(
          id: qrId,
          productId: 'prod-qr-1',
          eye: 'P',
          rx: Rx(sph: -2, cyl: -0.5, axis: 180, add: 0),
          label: 'Mr Sharma',
        ),
      ),
    );
  }

  @override
  Future<QrDeleteResModel> deleteQrCodeData({required String qrId}) async {
    deletedIds.add(qrId);
    savedQrs.removeWhere((e) => e.id == qrId);
    return const QrDeleteResModel(error: false, code: 0, message: 'Deleted');
  }

  @override
  Future<details_res.ProductDetailsResModel> productDetailsData({required String id}) async {
    return details_res.ProductDetailsResModel(
      error: false,
      code: 0,
      data: details_res.Data(
        id: id,
        brand: 'ZEISS',
        productName: 'Zeiss ClearView 1.60',
        lensType: 'Single Vision',
        index: 1.6,
        minSph: -8,
        maxSph: 6,
        minCyl: -2,
        maxCyl: 0,
        customerPrice: 450,
        available: true,
      ),
    );
  }

  @override
  Future<AddToCartResModel> addToCart({
    required List<AddToCartBodyItem> items,
    String unit = 'pair',
    String orderType = 'parcel',
  }) async {
    addToCartItems.add(items);
    return AddToCartResModel(error: false, code: 0, message: 'Added');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('GenrateLensQrCodeBodyModel & QrCodeRecord serialize expected API schema and QR payload', () {
    final body = GenrateLensQrCodeBodyModel(
      productId: '6ae9d415ead1de11e722e5ce',
      eye: 'P',
      rx: Rx(sph: -2, cyl: -0.5, axis: 180, add: 0),
      productLId: null,
      rxL: null,
      label: 'Mr Sharma',
    );
    final jsonMap = body.toJson();
    expect(jsonMap['productId'], '6ae9d415ead1de11e722e5ce');
    expect(jsonMap['eye'], 'P');
    expect(jsonMap['rx'], {'sph': -2, 'cyl': -0.5, 'axis': 180, 'add': 0});
    expect(jsonMap.containsKey('productLId'), isTrue);
    expect(jsonMap['productLId'], isNull);
    expect(jsonMap.containsKey('rxL'), isTrue);
    expect(jsonMap['rxL'], isNull);
    expect(jsonMap['label'], 'Mr Sharma');

    final rec = QrCodeRecord.fromJson({
      '_id': '6b0d484c7f684ef53ceb8095',
      'qr_id': 'QR-S2E8-WU2S',
      'product': {
        '_id': 'prod-1',
        'product_name': 'Opal 1.56',
        'brand': 'KOPPERX',
        'product_image': '',
        'brand_image': 'https://example.com/brand.jpg',
      },
      'eye': 'P',
      'rx': {'sph': -2, 'cyl': -0.5, 'axis': 180, 'add': 0},
      'product_L': null,
      'label': 'Mr Sharma',
    });
    expect(rec.id, 'QR-S2E8-WU2S');
    expect(rec.imageUrl, 'https://example.com/brand.jpg');
    final payload = jsonDecode(rec.toQrPayload()) as Map<String, dynamic>;
    expect(payload['qrId'], 'QR-S2E8-WU2S');
    expect(payload['productId'], 'prod-1');
    expect(payload['rx']['sph'], -2);
    expect(payload['rx']['cyl'], -0.5);
  });

  test('parseScannedQr handles Flutter JSON payload, raw qrId, URL, and VOC1', () {
    final jsonScan = parseScannedQr('{"qrId":"qr123","productId":"p1","eye":"P","rx":{"sph":-2,"cyl":-0.5,"axis":180,"add":0}}');
    expect(jsonScan.kind, 'payload');
    expect(jsonScan.qrId, 'qr123');
    expect(jsonScan.record?.productId, 'p1');

    final idScan = parseScannedQr('67a1234567890abcdef12345');
    expect(idScan.kind, 'qrId');
    expect(idScan.qrId, '67a1234567890abcdef12345');

    final urlScan = parseScannedQr('https://opticale-backend.onrender.com/api/v1/customer/qr/resolve/67a1234567890abcdef12345');
    expect(urlScan.kind, 'qrId');
    expect(urlScan.qrId, '67a1234567890abcdef12345');

    final vocScan = parseScannedQr('VOC1|1|P|0|-2.50|-0.75|180|0.00');
    expect(vocScan.kind, 'voc1');
  });

  testWidgets('Product QR sheet generates Flutter QR with power and posts to /customer/qr', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeQrAuthService();

    final p = s.registerApiProduct(
      catalog_res.ListElement(
        id: 'prod-qr-1',
        brand: 'ZEISS',
        productName: 'Zeiss ClearView 1.60',
        lensType: 'Single Vision',
        index: 1.6,
        minSph: -8,
        maxSph: 6,
        minCyl: -2,
        maxCyl: 0,
        customerPrice: 450,
        available: true,
      ),
      fallbackLensType: 'SV',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: MaterialApp(
          theme: buildTheme(AppColors.light),
          home: AppScope(
            state: s,
            child: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: ElevatedButton(
                    onPressed: () => showProductQrSheet(ctx, p),
                    child: const Text('Open QR'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open QR'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Mr Sharma');
    await tester.tap(find.text('Generate QR'));
    await tester.pumpAndSettle();

    expect(fakeAuth.lastGenerateBody?.productId, 'prod-qr-1');
    expect(fakeAuth.lastGenerateBody?.eye, 'P');
    expect(fakeAuth.lastGenerateBody?.label, 'Mr Sharma');
    expect(fakeAuth.lastGenerateBody?.productLId, isNull);
    expect(fakeAuth.lastGenerateBody?.rxL, isNull);
    expect(find.text('QR code ready'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });

  testWidgets('Scan QR resolves saved QR, adds to cart via API, navigates to cart, and deletes QR', (tester) async {
    final s = AppState(api: MockOrderingApi(), sound: SoundService(), store: MemoryStore());
    await tester.runAsync(s.init);
    final fakeAuth = _FakeQrAuthService();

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
                builder: (ctx, _) {
                  final view = scanScreen(ctx, s);
                  return ListView(children: view.blocks);
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Mr Sharma'), 200);
    expect(find.text('SAVED QR CODES · TAP TO ADD TO CART'), findsOneWidget);
    expect(find.text('SAMPLE CODES · TAP TO OPEN'), findsNothing);
    expect(find.text('Mr Sharma'), findsOneWidget);

    // Tap the saved QR card -> resolves via /customer/qr/resolve/{qrId}, calls add-to-cart, opens cart
    await tester.tap(find.text('Mr Sharma'));
    await tester.pump();
    await tester.pump();

    expect(fakeAuth.resolvedIds, ['qr-saved-101']);
    expect(fakeAuth.addToCartItems.length, 1);
    expect(fakeAuth.addToCartItems.first.single.productId, 'prod-qr-1');
    expect(fakeAuth.addToCartItems.first.single.sph, -2.0);
    expect(fakeAuth.addToCartItems.first.single.cyl, -0.5);
    expect(s.cart.length, 1);
    expect(s.cart.single.ref, 'Mr Sharma');
    expect(s.screen, 'cart');

    // Test deleting a saved QR via Yes/No confirmation dialog -> DELETE /customer/qr/{qrId}
    final deleteFinder = find.bySemanticsLabel('Delete QR code');
    await tester.ensureVisible(deleteFinder);
    await tester.tap(deleteFinder);
    await tester.pumpAndSettle();

    expect(find.text('Delete QR code?'), findsOneWidget);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(fakeAuth.deletedIds, isEmpty);

    await tester.tap(deleteFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(fakeAuth.deletedIds, ['qr-saved-101']);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    s.dispose();
  });
}
