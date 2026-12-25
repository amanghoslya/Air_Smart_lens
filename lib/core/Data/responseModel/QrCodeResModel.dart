import 'dart:convert';

import 'package:air_smart_lens/core/Data/BodyModel/GenrateLensQrCodeBodyModel.dart' as qr_body;

String? _str(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

num? _num(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);

String? _extractId(dynamic v) {
  if (v is Map) return _str(v['_id'] ?? v['id']);
  return _str(v);
}

qr_body.Rx? _parseRx(dynamic v) {
  if (v is! Map) return null;
  return qr_body.Rx(
    sph: _num(v['sph']) ?? 0,
    cyl: _num(v['cyl']) ?? 0,
    axis: (_num(v['axis']) ?? 0).toInt(),
    add: _num(v['add']) ?? 0,
  );
}

/// One saved lens QR record returned by `POST /customer/qr`, `GET /customer/qr`, or
/// `GET /customer/qr/resolve/{qrId}`.
class QrCodeRecord {
  final String? id;
  final String? productId;
  final String? productLId;
  final String eye;
  final qr_body.Rx? rx;
  final qr_body.Rx? rxL;
  final String? label;
  final String? code;
  final String? productName;
  final String? brand;
  final String? coating;
  final String? lensType;
  final String? imageUrl;
  final num? index;
  final num? price;
  final num? diameter;

  const QrCodeRecord({
    this.id,
    this.productId,
    this.productLId,
    this.eye = 'P',
    this.rx,
    this.rxL,
    this.label,
    this.code,
    this.productName,
    this.brand,
    this.coating,
    this.lensType,
    this.imageUrl,
    this.index,
    this.price,
    this.diameter,
  });

  factory QrCodeRecord.fromJson(Map<String, dynamic> json) {
    final prodMap = json['product'] is Map
        ? json['product'] as Map
        : (json['productId'] is Map
            ? json['productId'] as Map
            : (json['product_id'] is Map ? json['product_id'] as Map : null));
    final rawEye = (_str(json['eye']) ?? 'P').toUpperCase();
    final eye = (rawEye == 'R' || rawEye == 'L') ? rawEye : 'P';
    return QrCodeRecord(
      id: _str(json['qr_id']) ?? _str(json['qrId']) ?? _str(json['_id']) ?? _str(json['id']),
      productId: _extractId(json['productId'] ?? json['product_id'] ?? prodMap),
      productLId: _extractId(json['productLId'] ?? json['product_l_id'] ?? json['product_L'] ?? json['productL']),
      eye: eye,
      rx: _parseRx(json['rx']),
      rxL: _parseRx(json['rxL'] ?? json['rx_l']),
      label: _str(json['label']),
      code: _str(json['qrCode']) ?? _str(json['qr_code']) ?? _str(json['code']),
      productName: _str(json['productName']) ?? _str(json['product_name']) ?? _str(prodMap?['product_name']) ?? _str(prodMap?['productName']) ?? _str(prodMap?['name']),
      brand: _str(json['brand']) ?? _str(prodMap?['brand_name']) ?? _str(prodMap?['brand']),
      coating: _str(json['coating']) ?? _str(prodMap?['coating']),
      lensType: _str(json['lensType']) ?? _str(json['lens_type']) ?? _str(prodMap?['lens_type']) ?? _str(prodMap?['lensType']),
      imageUrl: _str(json['productImage']) ?? _str(json['product_image']) ?? _str(prodMap?['product_image']) ?? _str(prodMap?['brand_image']),
      index: _num(json['index'] ?? prodMap?['index']),
      price: _num(json['customerPrice'] ?? json['customer_price'] ?? json['price'] ?? prodMap?['customer_price'] ?? prodMap?['price']),
      diameter: _num(json['diameter'] ?? prodMap?['diameter']),
    );
  }

  /// Generates the Flutter-side QR payload containing the power, productId, and optional qrId.
  String toQrPayload() {
    final map = <String, dynamic>{
      if (id != null && id!.isNotEmpty) 'qrId': id,
      if (productId != null && productId!.isNotEmpty) 'productId': productId,
      'eye': eye,
      if (rx != null)
        'rx': {
          'sph': rx!.sph ?? 0,
          'cyl': rx!.cyl ?? 0,
          'axis': rx!.axis ?? 0,
          'add': rx!.add ?? 0,
        },
      if (productLId != null && productLId!.isNotEmpty) 'productLId': productLId,
      if (rxL != null)
        'rxL': {
          'sph': rxL!.sph ?? 0,
          'cyl': rxL!.cyl ?? 0,
          'axis': rxL!.axis ?? 0,
          'add': rxL!.add ?? 0,
        },
      if (label != null && label!.trim().isNotEmpty) 'label': label!.trim(),
    };
    return jsonEncode(map);
  }
}

/// Extracts a [QrCodeRecord] from `POST /customer/qr` or `GET /customer/qr/resolve/{qrId}` data.
QrCodeRecord? parseQrRecordFromData(dynamic data) {
  if (data is! Map) return null;
  final qrObj = data['qr'] is Map ? data['qr'] as Map : data;
  final merged = <String, dynamic>{
    for (final e in data.entries) '${e.key}': e.value,
    for (final e in qrObj.entries) '${e.key}': e.value,
  };
  return QrCodeRecord.fromJson(merged);
}

class QrListResModel {
  final String? message;
  final int? code;
  final bool? error;
  final List<QrCodeRecord> items;
  final int? total;

  const QrListResModel({this.message, this.code, this.error, this.items = const [], this.total});

  factory QrListResModel.fromJson(Map<String, dynamic> json) {
    final d = json['data'];
    dynamic rawList;
    int? total;
    if (d is List) {
      rawList = d;
    } else if (d is Map) {
      rawList = d['list'] ?? d['items'] ?? d['qrs'] ?? d['records'];
      total = _num(d['total'])?.toInt();
    }
    final list = <QrCodeRecord>[
      if (rawList is List)
        for (final x in rawList)
          if (x is Map) QrCodeRecord.fromJson({for (final e in x.entries) '${e.key}': e.value}),
    ];
    return QrListResModel(
      message: _str(json['message']),
      code: _num(json['code'])?.toInt(),
      error: json['error'] is bool ? json['error'] as bool : null,
      items: list,
      total: total,
    );
  }
}

class QrResolveResModel {
  final String? message;
  final int? code;
  final bool? error;
  final QrCodeRecord? record;

  const QrResolveResModel({this.message, this.code, this.error, this.record});

  factory QrResolveResModel.fromJson(Map<String, dynamic> json) => QrResolveResModel(
        message: _str(json['message']),
        code: _num(json['code'])?.toInt(),
        error: json['error'] is bool ? json['error'] as bool : null,
        record: parseQrRecordFromData(json['data']),
      );
}

class QrDeleteResModel {
  final String? message;
  final int? code;
  final bool? error;

  const QrDeleteResModel({this.message, this.code, this.error});

  factory QrDeleteResModel.fromJson(Map<String, dynamic> json) => QrDeleteResModel(
        message: _str(json['message']),
        code: _num(json['code'])?.toInt(),
        error: json['error'] is bool ? json['error'] as bool : null,
      );
}
