// Response of POST /customer/order/add-to-cart.
//
//     {"message": "product_id is required", "code": 1, "error": true, "data": null}
//
// Only message / code / error are read; [data] is kept as it came, since the app's own cart
// draws the line after a successful call.

import 'dart:convert';

AddToCartResModel addToCartResModelFromJson(String str) => AddToCartResModel.fromJson(json.decode(str));

String addToCartResModelToJson(AddToCartResModel data) => json.encode(data.toJson());

class AddToCartResModel {
  String? message;
  int? code;
  bool? error;
  dynamic data;

  AddToCartResModel({this.message, this.code, this.error, this.data});

  factory AddToCartResModel.fromJson(Map<String, dynamic> json) => AddToCartResModel(
        message: json["message"]?.toString(),
        code: json["code"] is num ? (json["code"] as num).toInt() : int.tryParse('${json["code"]}'),
        error: json["error"] is bool ? json["error"] as bool : null,
        data: json["data"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data,
      };
}
