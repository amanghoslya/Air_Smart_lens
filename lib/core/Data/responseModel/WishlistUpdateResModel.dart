// Response of POST /customer/wishlist/add and POST /customer/wishlist/remove.
//
//     {"message": "...", "code": 0, "error": false, "data": ...}
//
// Only message / code / error are read; the app fetches GET /customer/wishlist again afterwards.

import 'dart:convert';

WishlistUpdateResModel wishlistUpdateResModelFromJson(String str) => WishlistUpdateResModel.fromJson(json.decode(str));

String wishlistUpdateResModelToJson(WishlistUpdateResModel data) => json.encode(data.toJson());

class WishlistUpdateResModel {
  String? message;
  int? code;
  bool? error;
  dynamic data;

  WishlistUpdateResModel({this.message, this.code, this.error, this.data});

  factory WishlistUpdateResModel.fromJson(Map<String, dynamic> json) => WishlistUpdateResModel(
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
