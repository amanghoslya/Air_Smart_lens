// Response of POST /customer/order/checkout.
//
//     {"message": "...", "code": 0, "error": false, "data": {...}}
//
// [data] is kept as it came; [orderNumber] looks for the new order's number in it.

import 'dart:convert';

CheckoutResModel checkoutResModelFromJson(String str) => CheckoutResModel.fromJson(json.decode(str));

String checkoutResModelToJson(CheckoutResModel data) => json.encode(data.toJson());

class CheckoutResModel {
  String? message;
  int? code;
  bool? error;
  dynamic data;

  CheckoutResModel({this.message, this.code, this.error, this.data});

  factory CheckoutResModel.fromJson(Map<String, dynamic> json) => CheckoutResModel(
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

  /// The placed order's number (e.g. "SO-1051"), from `data`, `data.order` or the first of a list.
  /// Null when the server sent none.
  String? get orderNumber {
    String? pick(dynamic m) {
      if (m is! Map) return null;
      for (final k in const ['order_number', 'orderNumber', 'order_no', 'orderNo', 'number']) {
        final v = m[k]?.toString().trim() ?? '';
        if (v.isNotEmpty) return v;
      }
      return null;
    }

    final d = data;
    if (d is List) return d.isEmpty ? null : pick(d.first) ?? (d.first is Map ? pick((d.first as Map)['order']) : null);
    return pick(d) ?? (d is Map ? pick(d['order']) : null);
  }
}
