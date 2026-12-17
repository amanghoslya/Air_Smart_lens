// Response of POST /customer/sub-customers and PUT /customer/sub-customers/{id}.
//
//     {"message": "...", "code": 0, "error": false, "data": {sub-customer}}
//
// The app fetches GET /customer/sub-customers again after a create, so `data` is optional.

import 'dart:convert';

import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';
import 'package:air_smart_lens/core/Utils/json_parse.dart';

SubCustomerSaveResModel subCustomerSaveResModelFromJson(String str) => SubCustomerSaveResModel.fromJson(json.decode(str));

String subCustomerSaveResModelToJson(SubCustomerSaveResModel data) => json.encode(data.toJson());

class SubCustomerSaveResModel {
  String? message;
  int? code;
  bool? error;
  SubCustomer? data;

  SubCustomerSaveResModel({this.message, this.code, this.error, this.data});

  factory SubCustomerSaveResModel.fromJson(Map<String, dynamic> json) {
    final d = jsonMap(json["data"]);
    return SubCustomerSaveResModel(
      message: jsonString(json["message"]),
      code: jsonInt(json["code"]),
      error: jsonBool(json["error"]),
      data: d == null ? null : SubCustomer.fromJson(d),
    );
  }

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}
