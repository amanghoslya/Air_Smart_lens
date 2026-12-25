// To parse this JSON data, do
//
//     final saveForLaterResModel = saveForLaterResModelFromJson(jsonString);

import 'dart:convert';

SaveForLaterResModel saveForLaterResModelFromJson(String str) => SaveForLaterResModel.fromJson(json.decode(str));

String saveForLaterResModelToJson(SaveForLaterResModel data) => json.encode(data.toJson());

class SaveForLaterResModel {
  final String? message;
  final int? code;
  final bool? error;
  final Data? data;

  SaveForLaterResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory SaveForLaterResModel.fromJson(Map<String, dynamic> json) => SaveForLaterResModel(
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
  final String? choice;
  final String? unit;
  final int? inCart;
  final int? savedForLater;

  Data({
    this.choice,
    this.unit,
    this.inCart,
    this.savedForLater,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        choice: json["choice"],
        unit: json["unit"],
        inCart: json["in_cart"],
        savedForLater: json["saved_for_later"],
      );

  Map<String, dynamic> toJson() => {
        "choice": choice,
        "unit": unit,
        "in_cart": inCart,
        "saved_for_later": savedForLater,
      };
}
