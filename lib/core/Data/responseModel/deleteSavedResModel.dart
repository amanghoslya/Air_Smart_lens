import 'dart:convert';

DeleteSavedResModel deleteSavedResModelFromJson(String str) =>
    DeleteSavedResModel.fromJson(json.decode(str));

String deleteSavedResModelToJson(DeleteSavedResModel data) =>
    json.encode(data.toJson());

class DeleteSavedResModel {
  String? message;
  int? code;
  bool? error;
  dynamic data;

  DeleteSavedResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory DeleteSavedResModel.fromJson(Map<String, dynamic> json) =>
      DeleteSavedResModel(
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
