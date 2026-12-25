// To parse this JSON data, do
//
//     final getSaveLetterResModel = getSaveLetterResModelFromJson(jsonString);

import 'dart:convert';

GetSaveLetterResModel getSaveLetterResModelFromJson(String str) => GetSaveLetterResModel.fromJson(json.decode(str));

String getSaveLetterResModelToJson(GetSaveLetterResModel data) => json.encode(data.toJson());

class GetSaveLetterResModel {
  String? message;
  int? code;
  bool? error;
  Data? data;

  GetSaveLetterResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory GetSaveLetterResModel.fromJson(Map<String, dynamic> json) => GetSaveLetterResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class Data {
  List<ListElement>? list;
  int? availableNow;

  Data({
    this.list,
    this.availableNow,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        list: json["list"] == null ? null : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
        availableNow: json["available_now"],
      );

  Map<String, dynamic> toJson() => {
        "list": list == null ? null : List<dynamic>.from(list!.map((x) => x.toJson())),
        "available_now": availableNow,
      };
}

class ListElement {
  String? id;
  String? productId;
  String? name;
  String? productCode;
  String? rangeLabel;
  String? lensType;
  String? brandImage;
  double? sph;
  double? cyl;
  dynamic axis;
  dynamic add;
  String? power;
  dynamic eye;
  String? unit;
  String? orderType;
  double? qty;
  String? qtyUnit;
  double? available;
  String? status;
  String? statusLabel;
  String? from;
  String? fromLabel;
  DateTime? savedAt;
  String? savedBy;
  bool? savedByStaff;

  ListElement({
    this.id,
    this.productId,
    this.name,
    this.productCode,
    this.rangeLabel,
    this.lensType,
    this.brandImage,
    this.sph,
    this.cyl,
    this.axis,
    this.add,
    this.power,
    this.eye,
    this.unit,
    this.orderType,
    this.qty,
    this.qtyUnit,
    this.available,
    this.status,
    this.statusLabel,
    this.from,
    this.fromLabel,
    this.savedAt,
    this.savedBy,
    this.savedByStaff,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
        id: json["_id"],
        productId: json["product_id"],
        name: json["name"],
        productCode: json["product_code"],
        rangeLabel: json["range_label"],
        lensType: json["lens_type"],
        brandImage: json["brand_image"],
        sph: json["sph"]?.toDouble(),
        cyl: json["cyl"]?.toDouble(),
        axis: json["axis"],
        add: json["add"],
        power: json["power"],
        eye: json["eye"],
        unit: json["unit"],
        orderType: json["order_type"],
        qty: json["qty"]?.toDouble(),
        qtyUnit: json["qty_unit"],
        available: json["available"]?.toDouble(),
        status: json["status"],
        statusLabel: json["status_label"],
        from: json["from"],
        fromLabel: json["from_label"],
        savedAt: json["saved_at"] == null ? null : DateTime.parse(json["saved_at"]),
        savedBy: json["saved_by"],
        savedByStaff: json["saved_by_staff"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "product_id": productId,
        "name": name,
        "product_code": productCode,
        "range_label": rangeLabel,
        "lens_type": lensType,
        "brand_image": brandImage,
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "power": power,
        "eye": eye,
        "unit": unit,
        "order_type": orderType,
        "qty": qty,
        "qty_unit": qtyUnit,
        "available": available,
        "status": status,
        "status_label": statusLabel,
        "from": from,
        "from_label": fromLabel,
        "saved_at": savedAt?.toIso8601String(),
        "saved_by": savedBy,
        "saved_by_staff": savedByStaff,
      };
}
