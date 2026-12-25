// To parse this JSON data, do
//
//     final removeFromCartResModel = removeFromCartResModelFromJson(jsonString);

import 'dart:convert';

RemoveFromCartResModel removeFromCartResModelFromJson(String str) => RemoveFromCartResModel.fromJson(json.decode(str));

String removeFromCartResModelToJson(RemoveFromCartResModel data) => json.encode(data.toJson());

class RemoveFromCartResModel {
  final String? message;
  final int? code;
  final bool? error;
  final Data? data;

  RemoveFromCartResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory RemoveFromCartResModel.fromJson(Map<String, dynamic> json) => RemoveFromCartResModel(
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
  final String? id;
  final String? customerId;
  final dynamic salespersonId;
  final String? orderType;
  final List<dynamic>? items;
  final bool? isDisable;
  final bool? isDeleted;
  final int? date;
  final int? month;
  final int? year;
  final int? createdAt;
  final int? updatedAt;

  Data({
    this.id,
    this.customerId,
    this.salespersonId,
    this.orderType,
    this.items,
    this.isDisable,
    this.isDeleted,
    this.date,
    this.month,
    this.year,
    this.createdAt,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["_id"],
        customerId: json["customer_id"],
        salespersonId: json["salesperson_id"],
        orderType: json["order_type"],
        items: json["items"] == null ? null : List<dynamic>.from(json["items"]!.map((x) => x)),
        isDisable: json["isDisable"],
        isDeleted: json["isDeleted"],
        date: json["date"],
        month: json["month"],
        year: json["year"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "customer_id": customerId,
        "salesperson_id": salespersonId,
        "order_type": orderType,
        "items": items == null ? null : List<dynamic>.from(items!.map((x) => x)),
        "isDisable": isDisable,
        "isDeleted": isDeleted,
        "date": date,
        "month": month,
        "year": year,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
      };
}
