// To parse this JSON data, do
//
//     final notificationMarkReadResModel = notificationMarkReadResModelFromJson(jsonString);

import 'dart:convert';

NotificationMarkReadResModel notificationMarkReadResModelFromJson(String str) => NotificationMarkReadResModel.fromJson(json.decode(str));

String notificationMarkReadResModelToJson(NotificationMarkReadResModel data) => json.encode(data.toJson());

class NotificationMarkReadResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    NotificationMarkReadResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory NotificationMarkReadResModel.fromJson(Map<String, dynamic> json) => NotificationMarkReadResModel(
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
    String? id;
    bool? isRead;

    Data({
        this.id,
        this.isRead,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["_id"],
        isRead: json["is_read"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "is_read": isRead,
    };
}
