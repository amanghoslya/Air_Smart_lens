// To parse this JSON data, do
//
//     final uploadImageResModel = uploadImageResModelFromJson(jsonString);

import 'dart:convert';

UploadImageResModel uploadImageResModelFromJson(String str) =>
    UploadImageResModel.fromJson(json.decode(str));

String uploadImageResModelToJson(UploadImageResModel data) =>
    json.encode(data.toJson());

class UploadImageResModel {
  String? message;
  int? code;
  bool? error;
  UploadImageData? data;

  UploadImageResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory UploadImageResModel.fromJson(Map<String, dynamic> json) =>
      UploadImageResModel(
        message: json["message"]?.toString(),
        code: json["code"] is int
            ? json["code"]
            : int.tryParse(json["code"]?.toString() ?? ''),
        error: json["error"] is bool
            ? json["error"]
            : (json["error"]?.toString().toLowerCase() == 'true'),
        data: json["data"] == null
            ? null
            : UploadImageData.fromJson(json["data"] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class UploadImageData {
  String? imageName;
  String? imageUrl;

  UploadImageData({
    this.imageName,
    this.imageUrl,
  });

  factory UploadImageData.fromJson(Map<String, dynamic> json) =>
      UploadImageData(
        imageName: json["imageName"]?.toString(),
        imageUrl: json["imageUrl"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "imageName": imageName,
        "imageUrl": imageUrl,
      };
}
