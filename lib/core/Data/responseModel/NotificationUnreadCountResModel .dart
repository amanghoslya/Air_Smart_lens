// To parse this JSON data, do
//
//     final notificationUnreadCountResModel = notificationUnreadCountResModelFromJson(jsonString);

import 'dart:convert';

NotificationUnreadCountResModel notificationUnreadCountResModelFromJson(String str) => NotificationUnreadCountResModel.fromJson(json.decode(str));

String notificationUnreadCountResModelToJson(NotificationUnreadCountResModel data) => json.encode(data.toJson());

class NotificationUnreadCountResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    NotificationUnreadCountResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory NotificationUnreadCountResModel.fromJson(Map<String, dynamic> json) => NotificationUnreadCountResModel(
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
    int? unreadCount;

    Data({
        this.unreadCount,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        unreadCount: json["unread_count"],
    );

    Map<String, dynamic> toJson() => {
        "unread_count": unreadCount,
    };
}
