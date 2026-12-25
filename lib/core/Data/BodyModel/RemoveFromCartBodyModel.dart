// To parse this JSON data, do
//
//     final removeFromCartBodyModel = removeFromCartBodyModelFromJson(jsonString);

import 'dart:convert';

RemoveFromCartBodyModel removeFromCartBodyModelFromJson(String str) => RemoveFromCartBodyModel.fromJson(json.decode(str));

String removeFromCartBodyModelToJson(RemoveFromCartBodyModel data) => json.encode(data.toJson());

class RemoveFromCartBodyModel {
  final List<String>? itemIds;

  RemoveFromCartBodyModel({
    this.itemIds,
  });

  factory RemoveFromCartBodyModel.fromJson(Map<String, dynamic> json) => RemoveFromCartBodyModel(
        itemIds: json["item_ids"] == null ? null : List<String>.from(json["item_ids"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "item_ids": itemIds == null ? null : List<dynamic>.from(itemIds!.map((x) => x)),
      };
}
