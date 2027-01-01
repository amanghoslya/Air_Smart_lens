// import 'dart:convert';

// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import 'package:air_smart_lens/Screens/Home_Screen/Provider/addToCartProvider.dart';
// import 'package:air_smart_lens/core/AuthService/AuthService.dart';
// import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
// import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart' as qr_body;
// import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
// import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;
// import 'package:air_smart_lens/core/models.dart' as models;
// import 'package:air_smart_lens/state/app_state.dart';
// import 'cartListProvider.dart';

// class QrException implements Exception {
//   final String message;
//   const QrException(this.message);
//   @override
//   String toString() => message;
// }

// String qrErrorText(Object e) {
//   if (e is QrException) return e.message;
//   if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
//   return 'Could not process QR code. Try again.';
// }

// /// Fetches the customer's saved QR codes (`GET /customer/qr?pageNo=1&limit=20`).
// final qrListProvider = FutureProvider.autoDispose<List<QrCodeRecord>>((ref) async {
//   final res = await ref.read(authServiceProvider).getQrCodesData(pageNo: 1, limit: 20);
//   if (res.error == true) {
//     final m = res.message?.trim() ?? '';
//     throw QrException(m.isNotEmpty ? m : 'Could not load QR codes.');
//   }
//   return res.items;
// });

// typedef ParsedQrScan = ({
//   String kind, // 'voc1' | 'payload' | 'qrId' | 'invalid'
//   String? voc1Code,
//   String? qrId,
//   QrCodeRecord? record,
// });

// /// Parses any scanned or typed QR value: legacy `VOC1|...`, Flutter JSON payload,
// /// `/customer/qr/resolve/<qrId>` URL, or raw `<qrId>`.
// ParsedQrScan parseScannedQr(String raw) {
//   final trimmed = raw.trim();
//   if (trimmed.isEmpty) return (kind: 'invalid', voc1Code: null, qrId: null, record: null);
//   if (trimmed.startsWith('VOC1|')) {
//     return (kind: 'voc1', voc1Code: trimmed, qrId: null, record: null);
//   }
//   if (trimmed.startsWith('{')) {
//     try {
//       final decoded = jsonDecode(trimmed);
//       if (decoded is Map) {
//         final rec = QrCodeRecord.fromJson({for (final e in decoded.entries) '${e.key}': e.value});
//         if ((rec.productId != null && rec.rx != null) || rec.id != null) {
//           return (kind: 'payload', voc1Code: null, qrId: rec.id, record: rec);
//         }
//       }
//     } catch (_) {}
//   }
//   final urlMatch = RegExp(r'/qr/(?:resolve/)?([A-Za-z0-9_-]+)$').firstMatch(trimmed);
//   if (urlMatch != null) {
//     return (kind: 'qrId', voc1Code: null, qrId: urlMatch.group(1), record: null);
//   }
//   if (RegExp(r'^[A-Za-z0-9_-]{6,}$').hasMatch(trimmed)) {
//     return (kind: 'qrId', voc1Code: null, qrId: trimmed, record: null);
//   }
//   return (kind: 'invalid', voc1Code: null, qrId: null, record: null);
// }

// qr_body.Rx _toBodyRx(models.Rx r, String ptype) => qr_body.Rx(
//       sph: r.sph,
//       cyl: r.cyl,
//       axis: ptype == models.LensType.sv || r.cyl == 0 ? 0 : r.axis,
//       add: ptype == models.LensType.sv ? 0 : r.add,
//     );

// models.Rx _toModelRx(qr_body.Rx r, String ptype) => models.Rx(
//       sph: (r.sph ?? 0).toDouble(),
//       cyl: (r.cyl ?? 0).toDouble(),
//       axis: (r.axis == null || r.axis == 0) ? 180 : r.axis!,
//       add: ptype == models.LensType.sv ? 2.0 : ((r.add == null || r.add == 0) ? 1.0 : r.add!.toDouble()),
//     );

// /// Generates a QR payload on the Flutter side and saves it to `POST /customer/qr` when the
// /// product has a live API ID. Returns the [QrCodeRecord] and the Flutter-generated QR payload string.
// Future<({QrCodeRecord record, String payload})> createAndSaveProductQr(
//   WidgetRef ref, {
//   required models.Product product,
//   required String eye,
//   required models.Rx rx,
//   models.Rx? rxL,
//   String? label,
// }) async {
//   final cleanEye = product.ptype == models.LensType.prog && (eye == 'R' || eye == 'L') ? eye : 'P';
//   final bodyRx = _toBodyRx(rx, product.ptype);
//   final bodyRxL = rxL != null ? _toBodyRx(rxL, product.ptype) : null;
//   final cleanLabel = label?.trim().isNotEmpty == true ? label!.trim() : null;
//   final apiId = product.apiId?.trim();

//   if (apiId == null || apiId.isEmpty || apiId.contains('|')) {
//     final rec = QrCodeRecord(
//       productId: apiId,
//       eye: cleanEye,
//       rx: bodyRx,
//       rxL: bodyRxL,
//       label: cleanLabel,
//       productName: product.name,
//       brand: product.brand,
//       coating: product.coating,
//       lensType: product.ptype,
//     );
//     return (record: rec, payload: rec.toQrPayload());
//   }

//   final res = await ref.read(authServiceProvider).generateLensQrCodeData(
//         productId: apiId,
//         eye: cleanEye,
//         rx: bodyRx,
//         productLId: bodyRxL != null ? apiId : null,
//         rxL: bodyRxL,
//         label: cleanLabel,
//       );
//   if (res.error == true) {
//     final m = res.message?.trim() ?? '';
//     throw QrException(m.isNotEmpty ? m : 'Could not generate QR code.');
//   }

//   final parsed = parseQrRecordFromData(res.data);
//   final rec = QrCodeRecord(
//     id: parsed?.id,
//     productId: parsed?.productId ?? apiId,
//     productLId: parsed?.productLId ?? (bodyRxL != null ? apiId : null),
//     eye: parsed?.eye ?? cleanEye,
//     rx: parsed?.rx ?? bodyRx,
//     rxL: parsed?.rxL ?? bodyRxL,
//     label: parsed?.label ?? cleanLabel,
//     code: parsed?.code,
//     productName: parsed?.productName ?? product.name,
//     brand: parsed?.brand ?? product.brand,
//     coating: parsed?.coating ?? product.coating,
//     lensType: parsed?.lensType ?? product.ptype,
//     imageUrl: parsed?.imageUrl ?? product.imageUrl,
//   );
//   ref.invalidate(qrListProvider);
//   return (record: rec, payload: rec.toQrPayload());
// }

// /// Deletes a saved QR code (`DELETE /customer/qr/{qrId}`) and refreshes `qrListProvider`.
// Future<void> deleteSavedQr(WidgetRef ref, AppState s, String qrId) async {
//   try {
//     final res = await ref.read(authServiceProvider).deleteQrCodeData(qrId: qrId);
//     if (res.error == true) {
//       final m = res.message?.trim() ?? '';
//       s.toast(m.isNotEmpty ? m : 'Could not delete QR code.');
//       return;
//     }
//     ref.invalidate(qrListProvider);
//     s.toast('QR code deleted');
//   } catch (e) {
//     s.toast(qrErrorText(e));
//   }
// }

// /// Resolves a scanned/tapped QR (`qrId` via `GET /customer/qr/resolve/{qrId}` or embedded JSON
// /// payload with power), adds it to the server cart (`POST /customer/order/add-to-cart`), and
// /// takes the user straight to the Cart screen so they can place the order.
// Future<bool> resolveAndAddScannedQr(WidgetRef ref, AppState s, String rawCode) async {
//   if (s.loader != null) return false;
//   final parsed = parseScannedQr(rawCode);
//   if (parsed.kind == 'invalid') {
//     s.sound.warn();
//     s.toast('This QR code is not a valid lens code.');
//     return false;
//   }
//   if (parsed.kind == 'voc1') {
//     return s.openScan(parsed.voc1Code!);
//   }

//   final container = ProviderScope.containerOf(ref.context, listen: false);
//   final ok = await _resolveRecordAndAddToCart(
//     container.read(authServiceProvider),
//     s,
//     qrId: parsed.qrId,
//     embedded: parsed.record,
//   );
//   container.invalidate(cartListProvider);
//   return ok;
// }

// /// Direct add-to-cart from a [QrCodeRecord] already in the saved QR list (`GET /customer/qr`).
// Future<bool> openAndAddSavedQrRecord(WidgetRef ref, AppState s, QrCodeRecord rec) async {
//   if (s.loader != null) return false;
//   final container = ProviderScope.containerOf(ref.context, listen: false);
//   final ok = await _resolveRecordAndAddToCart(
//     container.read(authServiceProvider),
//     s,
//     qrId: rec.id,
//     embedded: rec,
//   );
//   container.invalidate(cartListProvider);
//   return ok;
// }

// Future<bool> _resolveRecordAndAddToCart(
//   AuthService service,
//   AppState s, {
//   String? qrId,
//   QrCodeRecord? embedded,
// }) async {
//   s.showLoader('Reading QR code', null);
//   QrCodeRecord? resolved;
//   try {
//     if (qrId != null && qrId.isNotEmpty) {
//       try {
//         final res = await service.resolveQrCodeData(qrId: qrId);
//         if (res.error == true) {
//           final m = res.message?.trim() ?? '';
//           throw QrException(m.isNotEmpty ? m : 'Could not resolve QR code.');
//         }
//         resolved = res.record;
//       } catch (e) {
//         if (embedded == null || embedded.productId == null || embedded.rx == null) {
//           rethrow;
//         }
//       }
//     }

//     final rec = QrCodeRecord(
//       id: resolved?.id ?? embedded?.id ?? qrId,
//       productId: resolved?.productId ?? embedded?.productId,
//       productLId: resolved?.productLId ?? embedded?.productLId,
//       eye: resolved?.eye ?? embedded?.eye ?? 'P',
//       rx: resolved?.rx ?? embedded?.rx,
//       rxL: resolved?.rxL ?? embedded?.rxL,
//       label: resolved?.label ?? embedded?.label,
//       code: resolved?.code ?? embedded?.code,
//       productName: resolved?.productName ?? embedded?.productName,
//       brand: resolved?.brand ?? embedded?.brand,
//       coating: resolved?.coating ?? embedded?.coating,
//       lensType: resolved?.lensType ?? embedded?.lensType,
//       imageUrl: resolved?.imageUrl ?? embedded?.imageUrl,
//       index: resolved?.index ?? embedded?.index,
//       price: resolved?.price ?? embedded?.price,
//       diameter: resolved?.diameter ?? embedded?.diameter,
//     );

//     final productId = rec.productId?.trim();
//     final rxRaw = rec.rx;
//     if (productId == null || productId.isEmpty || rxRaw == null) {
//       throw const QrException('QR code is missing lens or power details.');
//     }

//     // Fetch live product details so Cart and Checkout show exact product name, price & range.
//     models.Product? product;
//     try {
//       final details = await service.productDetailsData(id: productId);
//       if (details.data != null) {
//         product = s.updateProductFromDetails(details.data!);
//       }
//     } catch (_) {}

//     product ??= s.registerApiProduct(
//       catalog_res.ListElement(
//         id: productId,
//         brand: rec.brand,
//         productName: rec.productName,
//         coating: rec.coating,
//         lensType: rec.lensType,
//         index: rec.index,
//         diameter: rec.diameter,
//         customerPrice: rec.price,
//         brandImage: rec.imageUrl,
//         available: true,
//       ),
//       fallbackLensType: models.LensType.sv,
//     );

//     final rightRx = _toModelRx(rxRaw, product.ptype);
//     final leftRx = rec.rxL != null ? _toModelRx(rec.rxL!, product.ptype) : null;
//     final hasAxisAdd = product.ptype != models.LensType.sv;
//     final eye = product.ptype == models.LensType.prog ? rec.eye : 'P';
//     final bodyUnit = (eye == 'R' || eye == 'L' || leftRx != null) ? 'piece' : 'pair';

//     AddToCartBodyItem makeItem(String pid, models.Rx r, {String? unit}) => AddToCartBodyItem(
//           productId: pid,
//           sph: r.sph,
//           cyl: r.cyl,
//           axis: hasAxisAdd && r.cyl != 0 ? r.axis : null,
//           add: hasAxisAdd ? r.add : null,
//           quantity: 1,
//           unit: unit,
//         );

//     final items = leftRx == null
//         ? [makeItem(productId, rightRx)]
//         : [
//             makeItem(productId, rightRx, unit: 'piece'),
//             makeItem(rec.productLId?.trim().isNotEmpty == true ? rec.productLId!.trim() : productId, leftRx, unit: 'piece'),
//           ];

//     final match = models.Match(p: product, li: 0, liL: 0, uR: rightRx, uL: leftRx, mto: product.rx);
//     try {
//       await postCartItems(service, items: items, unit: bodyUnit, orderType: 'parcel');
//       s.hideLoader();
//       s.addScannedMatchToCart(match, eye: eye, qty: 1, label: rec.label);
//       return true;
//     } catch (e) {
//       s.hideLoader();
//       s.toast(addToCartErrorText(e));
//       // Fallback: open product page pre-filled with the scanned power so user can inspect/adjust.
//       s.resetOrder();
//       s.lens = product.ptype;
//       s.peye = eye;
//       s.rx = rightRx;
//       s.rxL = leftRx;
//       s.matches = [match.withIndex(0)];
//       s.prod = ProdView(mi: 0, n: 1, scan: true);
//       s.go('product');
//       return true;
//     }
//   } catch (e) {
//     s.hideLoader();
//     s.sound.warn();
//     s.toast(qrErrorText(e));
//     return false;
//   }
// }

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:air_smart_lens/Screens/Home_Screen/Provider/addToCartProvider.dart';
import 'package:air_smart_lens/core/AuthService/AuthService.dart';
import 'package:air_smart_lens/core/AuthService/AuthServiceProvider.dart';
import 'package:air_smart_lens/core/Data/BodyModel/AddToCartBodyModel.dart';
import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart' as qr_body;
import 'package:air_smart_lens/core/Data/responseModel/QrCodeResModel.dart';
import 'package:air_smart_lens/core/Data/responseModel/catalogResModel.dart' as catalog_res;
import 'package:air_smart_lens/core/models.dart' as models;
import 'package:air_smart_lens/state/app_state.dart';
import 'cartListProvider.dart';

class QrException implements Exception {
  final String message;
  const QrException(this.message);
  @override
  String toString() => message;
}

String qrErrorText(Object e) {
  if (e is QrException) return e.message;
  if (e is DioException && e.message?.trim().isNotEmpty == true) return e.message!;
  return 'Could not process QR code. Try again.';
}

/// Fetches the customer's saved QR codes (`GET /customer/qr?pageNo=1&limit=20`).
final qrListProvider = FutureProvider.autoDispose<List<QrCodeRecord>>((ref) async {
  final res = await ref.read(authServiceProvider).getQrCodesData(pageNo: 1, limit: 20);
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw QrException(m.isNotEmpty ? m : 'Could not load QR codes.');
  }
  return res.items;
});

typedef ParsedQrScan = ({
  String kind, // 'voc1' | 'payload' | 'qrId' | 'invalid'
  String? voc1Code,
  String? qrId,
  QrCodeRecord? record,
});

/// Parses any scanned or typed QR value: legacy `VOC1|...`, Flutter JSON payload,
/// `/customer/qr/resolve/<qrId>` URL, or raw `<qrId>`.
ParsedQrScan parseScannedQr(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return (kind: 'invalid', voc1Code: null, qrId: null, record: null);
  if (trimmed.startsWith('VOC1|')) {
    return (kind: 'voc1', voc1Code: trimmed, qrId: null, record: null);
  }
  if (trimmed.startsWith('{')) {
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        final rec = QrCodeRecord.fromJson({for (final e in decoded.entries) '${e.key}': e.value});
        if ((rec.productId != null && rec.rx != null) || rec.id != null) {
          return (kind: 'payload', voc1Code: null, qrId: rec.id, record: rec);
        }
      }
    } catch (_) {}
  }
  final urlMatch = RegExp(r'/qr/(?:resolve/)?([A-Za-z0-9_-]+)$').firstMatch(trimmed);
  if (urlMatch != null) {
    return (kind: 'qrId', voc1Code: null, qrId: urlMatch.group(1), record: null);
  }
  if (RegExp(r'^[A-Za-z0-9_-]{6,}$').hasMatch(trimmed)) {
    return (kind: 'qrId', voc1Code: null, qrId: trimmed, record: null);
  }
  return (kind: 'invalid', voc1Code: null, qrId: null, record: null);
}

qr_body.Rx _toBodyRx(models.Rx r, String ptype) => qr_body.Rx(
      sph: r.sph,
      cyl: r.cyl,
      axis: ptype == models.LensType.sv || r.cyl == 0 ? 0 : r.axis,
      add: ptype == models.LensType.sv ? 0 : r.add,
    );

models.Rx _toModelRx(qr_body.Rx r, String ptype) => models.Rx(
      sph: (r.sph ?? 0).toDouble(),
      cyl: (r.cyl ?? 0).toDouble(),
      axis: (r.axis == null || r.axis == 0) ? 180 : r.axis!,
      add: ptype == models.LensType.sv ? 2.0 : ((r.add == null || r.add == 0) ? 1.0 : r.add!.toDouble()),
    );

/// Generates a QR payload on the Flutter side and saves it to `POST /customer/qr` when the
/// product has a live API ID. Returns the [QrCodeRecord] and the Flutter-generated QR payload string.
Future<({QrCodeRecord record, String payload})> createAndSaveProductQr(
  WidgetRef ref, {
  required models.Product product,
  required String eye,
  required models.Rx rx,
  models.Rx? rxL,
  String? label,
}) async {
  final cleanEye = product.ptype == models.LensType.prog && (eye == 'R' || eye == 'L') ? eye : 'P';
  final bodyRx = _toBodyRx(rx, product.ptype);
  final bodyRxL = rxL != null ? _toBodyRx(rxL, product.ptype) : null;
  final cleanLabel = label?.trim().isNotEmpty == true ? label!.trim() : null;
  final apiId = product.apiId?.trim();

  if (apiId == null || apiId.isEmpty || apiId.contains('|')) {
    final rec = QrCodeRecord(
      productId: apiId,
      eye: cleanEye,
      rx: bodyRx,
      rxL: bodyRxL,
      label: cleanLabel,
      productName: product.name,
      brand: product.brand,
      coating: product.coating,
      lensType: product.ptype,
    );
    return (record: rec, payload: rec.toQrPayload());
  }

  final res = await ref.read(authServiceProvider).generateLensQrCodeData(
        productId: apiId,
        eye: cleanEye,
        rx: bodyRx,
        productLId: bodyRxL != null ? apiId : null,
        rxL: bodyRxL,
        label: cleanLabel,
      );
  if (res.error == true) {
    final m = res.message?.trim() ?? '';
    throw QrException(m.isNotEmpty ? m : 'Could not generate QR code.');
  }

  final parsed = parseQrRecordFromData(res.data);
  final rec = QrCodeRecord(
    id: parsed?.id,
    productId: parsed?.productId ?? apiId,
    productLId: parsed?.productLId ?? (bodyRxL != null ? apiId : null),
    eye: parsed?.eye ?? cleanEye,
    rx: parsed?.rx ?? bodyRx,
    rxL: parsed?.rxL ?? bodyRxL,
    label: parsed?.label ?? cleanLabel,
    code: parsed?.code,
    productName: parsed?.productName ?? product.name,
    brand: parsed?.brand ?? product.brand,
    coating: parsed?.coating ?? product.coating,
    lensType: parsed?.lensType ?? product.ptype,
    imageUrl: parsed?.imageUrl ?? product.imageUrl,
  );
  ref.invalidate(qrListProvider);
  return (record: rec, payload: rec.toQrPayload());
}

/// Deletes a saved QR code (`DELETE /customer/qr/{qrId}`) and refreshes `qrListProvider`.
Future<void> deleteSavedQr(WidgetRef ref, AppState s, String qrId) async {
  try {
    final res = await ref.read(authServiceProvider).deleteQrCodeData(qrId: qrId);
    if (res.error == true) {
      final m = res.message?.trim() ?? '';
      s.toast(m.isNotEmpty ? m : 'Could not delete QR code.');
      return;
    }
    ref.invalidate(qrListProvider);
    s.toast('QR code deleted');
  } catch (e) {
    s.toast(qrErrorText(e));
  }
}

/// Resolves a scanned/tapped QR (`qrId` via `GET /customer/qr/resolve/{qrId}` or embedded JSON
/// payload with power), adds it to the server cart (`POST /customer/order/add-to-cart`), and
/// takes the user straight to the Cart screen so they can place the order.
Future<bool> resolveAndAddScannedQr(WidgetRef ref, AppState s, String rawCode) async {
  if (s.loader != null) return false;
  final parsed = parseScannedQr(rawCode);
  if (parsed.kind == 'invalid') {
    s.sound.warn();
    s.toast('This QR code is not a valid lens code.');
    return false;
  }
  if (parsed.kind == 'voc1') {
    return s.openScan(parsed.voc1Code!);
  }

  final container = ProviderScope.containerOf(ref.context, listen: false);
  final ok = await _resolveRecordAndAddToCart(
    container.read(authServiceProvider),
    s,
    qrId: parsed.qrId,
    embedded: parsed.record,
  );
  container.invalidate(cartListProvider);
  return ok;
}

/// Direct add-to-cart from a [QrCodeRecord] already in the saved QR list (`GET /customer/qr`).
Future<bool> openAndAddSavedQrRecord(WidgetRef ref, AppState s, QrCodeRecord rec) async {
  if (s.loader != null) return false;
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final ok = await _resolveRecordAndAddToCart(
    container.read(authServiceProvider),
    s,
    qrId: rec.id,
    embedded: rec,
  );
  container.invalidate(cartListProvider);
  return ok;
}

Future<bool> _resolveRecordAndAddToCart(
  AuthService service,
  AppState s, {
  String? qrId,
  QrCodeRecord? embedded,
}) async {
  if (!s.allowCart) {
    s.toast('Add to cart is off for your login. Ask the shop owner to turn it on.');
    return false;
  }
  s.showLoader('Reading QR code', null);
  QrCodeRecord? resolved;
  try {
    if (qrId != null && qrId.isNotEmpty) {
      try {
        final res = await service.resolveQrCodeData(qrId: qrId);
        if (res.error == true) {
          final m = res.message?.trim() ?? '';
          throw QrException(m.isNotEmpty ? m : 'Could not resolve QR code.');
        }
        resolved = res.record;
      } catch (e) {
        if (embedded == null || embedded.productId == null || embedded.rx == null) {
          rethrow;
        }
      }
    }

    final rec = QrCodeRecord(
      id: resolved?.id ?? embedded?.id ?? qrId,
      productId: resolved?.productId ?? embedded?.productId,
      productLId: resolved?.productLId ?? embedded?.productLId,
      eye: resolved?.eye ?? embedded?.eye ?? 'P',
      rx: resolved?.rx ?? embedded?.rx,
      rxL: resolved?.rxL ?? embedded?.rxL,
      label: resolved?.label ?? embedded?.label,
      code: resolved?.code ?? embedded?.code,
      productName: resolved?.productName ?? embedded?.productName,
      brand: resolved?.brand ?? embedded?.brand,
      coating: resolved?.coating ?? embedded?.coating,
      lensType: resolved?.lensType ?? embedded?.lensType,
      imageUrl: resolved?.imageUrl ?? embedded?.imageUrl,
      index: resolved?.index ?? embedded?.index,
      price: resolved?.price ?? embedded?.price,
      diameter: resolved?.diameter ?? embedded?.diameter,
    );

    final productId = rec.productId?.trim();
    final rxRaw = rec.rx;
    if (productId == null || productId.isEmpty || rxRaw == null) {
      throw const QrException('QR code is missing lens or power details.');
    }

    // Fetch live product details so Cart and Checkout show exact product name, price & range.
    models.Product? product;
    try {
      final details = await service.productDetailsData(id: productId);
      if (details.data != null) {
        product = s.updateProductFromDetails(details.data!);
      }
    } catch (_) {}

    product ??= s.registerApiProduct(
      catalog_res.ListElement(
        id: productId,
        brand: rec.brand,
        productName: rec.productName,
        coating: rec.coating,
        lensType: rec.lensType,
        index: rec.index,
        diameter: rec.diameter,
        customerPrice: rec.price,
        brandImage: rec.imageUrl,
        available: true,
      ),
      fallbackLensType: models.LensType.sv,
    );

    final rightRx = _toModelRx(rxRaw, product.ptype);
    final leftRx = rec.rxL != null ? _toModelRx(rec.rxL!, product.ptype) : null;
    final hasAxisAdd = product.ptype != models.LensType.sv;
    final eye = product.ptype == models.LensType.prog ? rec.eye : 'P';
    final bodyUnit = (eye == 'R' || eye == 'L' || leftRx != null) ? 'piece' : 'pair';

    AddToCartBodyItem makeItem(String pid, models.Rx r, {String? unit, String? eye}) => AddToCartBodyItem(
          productId: pid,
          sph: r.sph,
          cyl: r.cyl,
          axis: hasAxisAdd && r.cyl != 0 ? r.axis : null,
          add: hasAxisAdd ? r.add : null,
          quantity: 1,
          unit: unit,
          eye: eye,
        );

    final items = leftRx == null
        ? [makeItem(productId, rightRx, eye: eye == 'R' || eye == 'L' ? eye : null)]
        : [
            makeItem(productId, rightRx, unit: 'piece', eye: 'R'),
            makeItem(rec.productLId?.trim().isNotEmpty == true ? rec.productLId!.trim() : productId, leftRx, unit: 'piece', eye: 'L'),
          ];

    final match = models.Match(p: product, li: 0, liL: 0, uR: rightRx, uL: leftRx, mto: product.rx);
    try {
      await postCartItems(service, items: items, unit: bodyUnit, orderType: 'parcel');
      s.hideLoader();
      s.addScannedMatchToCart(match, eye: eye, qty: 1, label: rec.label);
      return true;
    } catch (e) {
      s.hideLoader();
      s.toast(addToCartErrorText(e));
      // Fallback: open product page pre-filled with the scanned power so user can inspect/adjust.
      s.resetOrder();
      s.lens = product.ptype;
      s.peye = eye;
      s.rx = rightRx;
      s.rxL = leftRx;
      s.matches = [match.withIndex(0)];
      s.prod = ProdView(mi: 0, n: 1, scan: true);
      s.go('product');
      return true;
    }
  } catch (e) {
    s.hideLoader();
    s.sound.warn();
    s.toast(qrErrorText(e));
    return false;
  }
}
