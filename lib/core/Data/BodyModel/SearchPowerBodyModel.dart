// // Body of POST /customer/search/power.
// //
// //     {
// //       "items": [
// //         {"product_id": "6ae9...", "sph": -2, "cyl": -0.5, "quantity": 1.5, "unit": "pair"}
// //       ],
// //       "order_type": "parcel",
// //       "customerId": "6ad3..."
// //     }
// //
// //     final searchPowerBodyModel = searchPowerBodyModelFromJson(jsonString);

// import 'dart:convert';

// SearchPowerBodyModel searchPowerBodyModelFromJson(String str) => SearchPowerBodyModel.fromJson(json.decode(str));

// String searchPowerBodyModelToJson(SearchPowerBodyModel data) => json.encode(data.toJson());

// class SearchPowerBodyModel {
//     List<SearchPowerBodyItem>? items;
//     /// 'parcel'.
//     String? orderType;
//     /// The logged-in customer's `_id`.
//     String? customerId;

//     SearchPowerBodyModel({
//         this.items,
//         this.orderType,
//         this.customerId,
//     });

//     factory SearchPowerBodyModel.fromJson(Map<String, dynamic> json) => SearchPowerBodyModel(
//         items: json["items"] is List
//             ? [for (final x in json["items"]) if (x is Map<String, dynamic>) SearchPowerBodyItem.fromJson(x)]
//             : null,
//         orderType: json["order_type"],
//         customerId: json["customerId"],
//     );

//     Map<String, dynamic> toJson() => {
//         "items": [for (final x in items ?? const <SearchPowerBodyItem>[]) x.toJson()],
//         "order_type": orderType,
//         "customerId": customerId,
//     };
// }

// /// One power to search. [productId] is sent only when a lens has been chosen;
// /// with no lens the key is left out and every lens is searched.
// class SearchPowerBodyItem {
//     String? productId;
//     double? sph;
//     double? cyl;
//     /// How many, in [unit]: what the customer typed in the quantity box.
//     num? quantity;
//     /// 'pair' or 'piece'.
//     String? unit;

//     SearchPowerBodyItem({
//         this.productId,
//         this.sph,
//         this.cyl,
//         this.quantity,
//         this.unit,
//     });

//     factory SearchPowerBodyItem.fromJson(Map<String, dynamic> json) => SearchPowerBodyItem(
//         productId: json["product_id"]?.toString(),
//         sph: (json["sph"] as num?)?.toDouble(),
//         cyl: (json["cyl"] as num?)?.toDouble(),
//         quantity: json["quantity"] as num?,
//         unit: json["unit"],
//     );

//     Map<String, dynamic> toJson() => {
//         if (productId != null && productId!.isNotEmpty) "product_id": productId,
//         "sph": sph,
//         "cyl": cyl,
//         "quantity": quantity,
//         "unit": unit,
//     };
// }

// Body of POST /customer/search/power.
//
//     {
//       "items": [
//         {"product_id": "6ae9...", "sph": -2, "cyl": -0.5, "quantity": 1.5, "unit": "pair"}
//       ],
//       "order_type": "parcel",
//       "customerId": "6ad3..."
//     }
//
//     final searchPowerBodyModel = searchPowerBodyModelFromJson(jsonString);

import 'dart:convert';

String searchPowerBodyModelToJson(SearchPowerBodyModel data) => json.encode(data.toJson());

/// POST /customer/search/power: every lens of [lensType] that has the power [rx].
class SearchPowerBodyModel {
  /// 'SV', 'KT' or 'PROG'.
  final String lensType;
  final SearchPowerBodyRx rx;

  /// The left eye; null when both eyes have one power.
  final SearchPowerBodyRx? rxL;
  final bool availableOnly;

  const SearchPowerBodyModel({
    required this.lensType,
    required this.rx,
    this.rxL,
    this.availableOnly = false,
  });

  Map<String, dynamic> toJson() => {
        "lensType": lensType,
        "rx": rx.toJson(),
        "rxL": rxL?.toJson(),
        "available_only": availableOnly,
      };
}

/// One eye's power. [add] is null for single vision.
class SearchPowerBodyRx {
  final double sph;
  final double cyl;
  final int axis;
  final double? add;

  const SearchPowerBodyRx({
    required this.sph,
    required this.cyl,
    this.axis = 180,
    this.add,
  });

  Map<String, dynamic> toJson() => {
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
      };
}
