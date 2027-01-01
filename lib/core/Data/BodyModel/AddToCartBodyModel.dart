// // Body of POST /customer/order/add-to-cart: used when a lens is chosen (the server needs product_id).
// //
// //     {
// //       "order_type": "parcel",
// //       "unit": "pair",
// //       "items": [
// //         {"product_id": "6ae9...", "sph": -2.0, "cyl": -0.5, "axis": null, "add": null, "quantity": 1},
// //         {"product_id": "6ae9...", "sph": -2.25, "cyl": -0.5, "axis": null, "add": null, "quantity": 1.5, "unit": "pair"}
// //       ]
// //     }
// //
// // The customer comes from the login token, so there is no customer id in the body.
// //
// //     final addToCartBodyModel = addToCartBodyModelFromJson(jsonString);

// import 'dart:convert';

// AddToCartBodyModel addToCartBodyModelFromJson(String str) => AddToCartBodyModel.fromJson(json.decode(str));

// String addToCartBodyModelToJson(AddToCartBodyModel data) => json.encode(data.toJson());

// class AddToCartBodyModel {
//     /// 'parcel'.
//     String? orderType;
//     /// 'pair' or 'piece': how every item's quantity is counted, unless the item sets its own.
//     String? unit;
//     List<AddToCartBodyItem>? items;

//     AddToCartBodyModel({
//         this.orderType,
//         this.unit,
//         this.items,
//     });

//     factory AddToCartBodyModel.fromJson(Map<String, dynamic> json) => AddToCartBodyModel(
//         orderType: json["order_type"],
//         unit: json["unit"],
//         items: json["items"] is List
//             ? [for (final x in json["items"]) if (x is Map<String, dynamic>) AddToCartBodyItem.fromJson(x)]
//             : null,
//     );

//     Map<String, dynamic> toJson() => {
//         "order_type": orderType,
//         "unit": unit,
//         "items": [for (final x in items ?? const <AddToCartBodyItem>[]) x.toJson()],
//     };
// }

// /// One power in the chosen lens. [productId] is required by the server. [axis] and [add] are
// /// null when the lens has none (single vision, or no cylinder).
// class AddToCartBodyItem {
//     String? productId;
//     double? sph;
//     double? cyl;
//     int? axis;
//     double? add;
//     /// How many, in [unit] (or the body's unit when [unit] is null): what the customer typed.
//     num? quantity;
//     /// 'pair' or 'piece'; left out when null, so the body's unit applies.
//     String? unit;

//     AddToCartBodyItem({
//         this.productId,
//         this.sph,
//         this.cyl,
//         this.axis,
//         this.add,
//         this.quantity,
//         this.unit,
//     });

//     factory AddToCartBodyItem.fromJson(Map<String, dynamic> json) => AddToCartBodyItem(
//         productId: json["product_id"]?.toString(),
//         sph: (json["sph"] as num?)?.toDouble(),
//         cyl: (json["cyl"] as num?)?.toDouble(),
//         axis: (json["axis"] as num?)?.toInt(),
//         add: (json["add"] as num?)?.toDouble(),
//         quantity: json["quantity"] as num?,
//         unit: json["unit"],
//     );

//     Map<String, dynamic> toJson() => {
//         if (productId != null && productId!.isNotEmpty) "product_id": productId,
//         "sph": sph,
//         "cyl": cyl,
//         "axis": axis,
//         "add": add,
//         "quantity": quantity,
//         if (unit != null) "unit": unit,
//     };
// }

// Body of POST /customer/order/add-to-cart: used when a lens is chosen (the server needs product_id).
//
//     {
//       "order_type": "parcel",
//       "unit": "pair",
//       "items": [
//         {"product_id": "6ae9...", "sph": -2.0, "cyl": -0.5, "axis": null, "add": null, "quantity": 1},
//         {"product_id": "6ae9...", "sph": -2.25, "cyl": -0.5, "axis": null, "add": null, "quantity": 1.5, "unit": "pair"}
//       ]
//     }
//
// The customer comes from the login token, so there is no customer id in the body.
//
//     final addToCartBodyModel = addToCartBodyModelFromJson(jsonString);

import 'dart:convert';

AddToCartBodyModel addToCartBodyModelFromJson(String str) => AddToCartBodyModel.fromJson(json.decode(str));

String addToCartBodyModelToJson(AddToCartBodyModel data) => json.encode(data.toJson());

class AddToCartBodyModel {
  /// 'parcel'.
  String? orderType;

  /// 'pair' or 'piece': how every item's quantity is counted, unless the item sets its own.
  String? unit;
  List<AddToCartBodyItem>? items;

  AddToCartBodyModel({
    this.orderType,
    this.unit,
    this.items,
  });

  factory AddToCartBodyModel.fromJson(Map<String, dynamic> json) => AddToCartBodyModel(
        orderType: json["order_type"],
        unit: json["unit"],
        items: json["items"] is List
            ? [
                for (final x in json["items"])
                  if (x is Map<String, dynamic>) AddToCartBodyItem.fromJson(x)
              ]
            : null,
      );

  Map<String, dynamic> toJson() => {
        "order_type": orderType,
        "unit": unit,
        "items": [for (final x in items ?? const <AddToCartBodyItem>[]) x.toJson()],
      };
}

/// One power in the chosen lens. [productId] is required by the server. [axis] and [add] are
/// null when the lens has none (single vision, or no cylinder).
class AddToCartBodyItem {
  String? productId;
  double? sph;
  double? cyl;
  int? axis;
  double? add;

  /// How many, in [unit] (or the body's unit when [unit] is null): what the customer typed.
  num? quantity;

  /// 'pair' or 'piece'; left out when null, so the body's unit applies.
  String? unit;

  /// 'R' or 'L' for a lens of one eye; left out for a pair.
  String? eye;

  /// The patient reference and the note for the lab of an RX lens; left out when empty.
  String? reference;
  String? note;

  AddToCartBodyItem({
    this.productId,
    this.sph,
    this.cyl,
    this.axis,
    this.add,
    this.quantity,
    this.unit,
    this.eye,
    this.reference,
    this.note,
  });

  factory AddToCartBodyItem.fromJson(Map<String, dynamic> json) => AddToCartBodyItem(
        productId: json["product_id"]?.toString(),
        sph: (json["sph"] as num?)?.toDouble(),
        cyl: (json["cyl"] as num?)?.toDouble(),
        axis: (json["axis"] as num?)?.toInt(),
        add: (json["add"] as num?)?.toDouble(),
        quantity: json["quantity"] as num?,
        unit: json["unit"],
        eye: json["eye"]?.toString(),
        reference: json["reference"]?.toString(),
        note: json["note"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        if (productId != null && productId!.isNotEmpty) "product_id": productId,
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "quantity": quantity,
        if (unit != null) "unit": unit,
        if (eye == 'R' || eye == 'L') "eye": eye,
        if (reference?.isNotEmpty == true) "reference": reference,
        if (note?.isNotEmpty == true) "note": note,
      };
}
