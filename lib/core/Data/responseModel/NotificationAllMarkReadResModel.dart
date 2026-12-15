// To parse this JSON data, do
//
//     final notificationAllMarkReadResModel = notificationAllMarkReadResModelFromJson(jsonString);

import 'dart:convert';

NotificationAllMarkReadResModel notificationAllMarkReadResModelFromJson(String str) => NotificationAllMarkReadResModel.fromJson(json.decode(str));

String notificationAllMarkReadResModelToJson(NotificationAllMarkReadResModel data) => json.encode(data.toJson());

class NotificationAllMarkReadResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    NotificationAllMarkReadResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory NotificationAllMarkReadResModel.fromJson(Map<String, dynamic> json) => NotificationAllMarkReadResModel(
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
    int? modifiedCount;

    Data({
        this.modifiedCount,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        modifiedCount: json["modified_count"],
    );

    Map<String, dynamic> toJson() => {
        "modified_count": modifiedCount,
    };
}
