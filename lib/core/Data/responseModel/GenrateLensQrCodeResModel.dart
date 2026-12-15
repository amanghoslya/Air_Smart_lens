// To parse this JSON data, do
//
//     final genrateLensQrCodeResModel = genrateLensQrCodeResModelFromJson(jsonString);

import 'dart:convert';

GenrateLensQrCodeResModel genrateLensQrCodeResModelFromJson(String str) => GenrateLensQrCodeResModel.fromJson(json.decode(str));

String genrateLensQrCodeResModelToJson(GenrateLensQrCodeResModel data) => json.encode(data.toJson());

class GenrateLensQrCodeResModel {
    String? message;
    int? code;
    bool? error;
    dynamic data;

    GenrateLensQrCodeResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory GenrateLensQrCodeResModel.fromJson(Map<String, dynamic> json) => GenrateLensQrCodeResModel(
        message: json["message"]?.toString(),
        code: (json["code"] as num?)?.toInt(),
        error: json["error"] as bool?,
        data: json["data"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data,
    };
}
