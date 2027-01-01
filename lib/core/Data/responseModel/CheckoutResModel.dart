// // Response of POST /customer/order/checkout.
// //
// //     {"message": "...", "code": 0, "error": false, "data": {...}}
// //
// // [data] is kept as it came; [orderNumber] looks for the new order's number in it.

// import 'dart:convert';

// CheckoutResModel checkoutResModelFromJson(String str) => CheckoutResModel.fromJson(json.decode(str));

// String checkoutResModelToJson(CheckoutResModel data) => json.encode(data.toJson());

// class CheckoutResModel {
//   String? message;
//   int? code;
//   bool? error;
//   dynamic data;

//   CheckoutResModel({this.message, this.code, this.error, this.data});

//   factory CheckoutResModel.fromJson(Map<String, dynamic> json) => CheckoutResModel(
//         message: json["message"]?.toString(),
//         code: json["code"] is num ? (json["code"] as num).toInt() : int.tryParse('${json["code"]}'),
//         error: json["error"] is bool ? json["error"] as bool : null,
//         data: json["data"],
//       );

//   Map<String, dynamic> toJson() => {
//         "message": message,
//         "code": code,
//         "error": error,
//         "data": data,
//       };

//   /// The placed order's number (e.g. "SO-1051"), from `data`, `data.order` or the first of a list.
//   /// Null when the server sent none.
//   String? get orderNumber {
//     String? pick(dynamic m) {
//       if (m is! Map) return null;
//       for (final k in const ['order_number', 'orderNumber', 'order_no', 'orderNo', 'number']) {
//         final v = m[k]?.toString().trim() ?? '';
//         if (v.isNotEmpty) return v;
//       }
//       return null;
//     }

//     final d = data;
//     if (d is List) return d.isEmpty ? null : pick(d.first) ?? (d.first is Map ? pick((d.first as Map)['order']) : null);
//     return pick(d) ?? (d is Map ? pick(d['order']) : null);
//   }

//   /// The placed order's `_id`, or null when no order was created.
//   String? get orderId {
//     String? pickId(dynamic m) {
//       if (m is! Map) return null;
//       for (final k in const ['_id', 'id', 'order_id', 'orderId']) {
//         final v = m[k]?.toString().trim() ?? '';
//         if (v.isNotEmpty) return v;
//       }
//       return null;
//     }

//     final d = data;
//     if (d is List) return d.isEmpty ? null : pickId(d.first) ?? (d.first is Map ? pickId((d.first as Map)['order']) : null);
//     return pickId(d) ?? (d is Map ? pickId(d['order']) : null);
//   }

//   /// True when the server moved the lines to `saved_for_later` instead of placing an order.
//   bool get hasSavedForLater {
//     final d = data;
//     if (d is! Map) return false;
//     final sfl = d['saved_for_later'];
//     if (sfl is! Map) return false;
//     final lines = sfl['lines'];
//     final items = sfl['items'];
//     return (lines is num && lines > 0) || (items is List && items.isNotEmpty);
//   }

//   /// True when the server returned without creating an order (e.g. code 1200 / nothing in stock).
//   bool get noOrderPlaced => orderNumber == null && orderId == null && (code == 1200 || hasSavedForLater);
// }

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

  /// The placed order's `_id`, or null when no order was created.
  String? get orderId {
    String? pickId(dynamic m) {
      if (m is! Map) return null;
      for (final k in const ['_id', 'id', 'order_id', 'orderId']) {
        final v = m[k]?.toString().trim() ?? '';
        if (v.isNotEmpty) return v;
      }
      return null;
    }

    final d = data;
    if (d is List) return d.isEmpty ? null : pickId(d.first) ?? (d.first is Map ? pickId((d.first as Map)['order']) : null);
    return pickId(d) ?? (d is Map ? pickId(d['order']) : null);
  }

  /// True when the server moved the lines to `saved_for_later` instead of placing an order.
  bool get hasSavedForLater {
    final d = data;
    if (d is! Map) return false;
    final sfl = d['saved_for_later'];
    if (sfl is! Map) return false;
    final lines = sfl['lines'];
    final items = sfl['items'];
    return (lines is num && lines > 0) || (items is List && items.isNotEmpty);
  }

  /// The cart went to Vishal or the distributor as a request: there is no order (and no number) yet.
  bool get sentAsRequest => data is Map && data['sent_as_request'] == true;

  /// The order's amount with GST and charges; null when the server sent none.
  num? get totalAmount {
    final d = data is Map ? data as Map : const {};
    final sum = d['invoice_summary'];
    for (final v in [if (sum is Map) sum['total_amount'], d['total_amount']]) {
      final n = v is num ? v : num.tryParse('${v ?? ''}');
      if (n != null && n > 0) return n;
    }
    return null;
  }

  /// True when the server returned without creating an order (e.g. code 1200 / nothing in stock).
  bool get noOrderPlaced => !sentAsRequest && orderNumber == null && orderId == null && (code == 1200 || hasSavedForLater);
}
