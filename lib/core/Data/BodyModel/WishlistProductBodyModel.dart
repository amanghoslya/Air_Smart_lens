// Body of POST /customer/wishlist/add and POST /customer/wishlist/remove.
//
//     {"productId": "6ae9d3f9ead1de11e722e0fd"}

import 'dart:convert';

WishlistProductBodyModel wishlistProductBodyModelFromJson(String str) => WishlistProductBodyModel.fromJson(json.decode(str));

String wishlistProductBodyModelToJson(WishlistProductBodyModel data) => json.encode(data.toJson());

class WishlistProductBodyModel {
  /// The lens's API `_id`.
  String? productId;

  WishlistProductBodyModel({this.productId});

  factory WishlistProductBodyModel.fromJson(Map<String, dynamic> json) => WishlistProductBodyModel(
        productId: json["productId"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "productId": productId,
      };
}
