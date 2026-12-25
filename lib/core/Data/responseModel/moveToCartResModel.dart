import 'dart:convert';

MoveToCartResModel MoveToCartResModelFromJson(String str) =>
    MoveToCartResModel.fromJson(json.decode(str));

String MoveToCartResModelToJson(MoveToCartResModel data) =>
    json.encode(data.toJson());

class MoveToCartResModel {
  String? message;
  int? code;
  bool? error;
  dynamic data;

  MoveToCartResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory MoveToCartResModel.fromJson(Map<String, dynamic> json) =>
      MoveToCartResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
        data: json["data"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data,
      };
}
