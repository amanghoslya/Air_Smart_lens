// To read and write JSON:
//
//   final rxOrderResModel = rxOrderResModelFromJson(json);
//   final json = rxOrderResModelToJson(rxOrderResModel);

import 'dart:convert';

RxOrderResModel rxOrderResModelFromJson(String str) => RxOrderResModel.fromJson(json.decode(str));

String rxOrderResModelToJson(RxOrderResModel data) => json.encode(data.toJson());

class RxOrderResModel {
    String? message;
    int? code;
    bool? error; 
    Data? data;

    RxOrderResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory RxOrderResModel.fromJson(Map<String, dynamic> json) => RxOrderResModel(
        message: json["message"]?.toString(),
        code: _toInt(json["code"]),
        error: json["error"] is bool ? json["error"] : null,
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
    List<dynamic>? labOrders;
    List<Request>? requests;

    Data({
        this.labOrders,
        this.requests,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        labOrders: json["lab_orders"] == null ? null : List<dynamic>.from(json["lab_orders"]!.map((x) => x)),
        requests: json["requests"] == null ? null : List<Request>.from(json["requests"]!.map((x) => Request.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "lab_orders": labOrders == null ? null : List<dynamic>.from(labOrders!.map((x) => x)),
        "requests": requests == null ? null : List<dynamic>.from(requests!.map((x) => x.toJson())),
    };
}

class Request {
    String? id;
    String? requestNumber;
    DateTime? createdAt;
    List<Line>? lines;
    String? reference;
    String? note;
    String? statusKey;
    String? status;
    dynamic quote;
    dynamic orderId;

    Request({
        this.id,
        this.requestNumber,
        this.createdAt,
        this.lines,
        this.reference,
        this.note,
        this.statusKey,
        this.status,
        this.quote,
        this.orderId,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        id: json["_id"],
        requestNumber: json["request_number"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        lines: json["lines"] == null ? null : List<Line>.from(json["lines"]!.map((x) => Line.fromJson(x))),
        reference: json["reference"],
        note: json["note"],
        statusKey: json["status_key"],
        status: json["status"],
        quote: json["quote"],
        orderId: json["order_id"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "request_number": requestNumber,
        "created_at": createdAt?.toIso8601String(),
        "lines": lines == null ? null : List<dynamic>.from(lines!.map((x) => x.toJson())),
        "reference": reference,
        "note": note,
        "status_key": statusKey,
        "status": status,
        "quote": quote,
        "order_id": orderId,
    };
}

class Line {
    String? eye;
    double? sph;
    double? cyl;
    int? axis;
    int? add;
    int? pairs;
    String? id;

    Line({
        this.eye,
        this.sph,
        this.cyl,
        this.axis,
        this.add,
        this.pairs,
        this.id,
    });

    factory Line.fromJson(Map<String, dynamic> json) => Line(
        eye: json["eye"]?.toString(),
        sph: _toDouble(json["sph"]),
        cyl: _toDouble(json["cyl"]),
        axis: _toInt(json["axis"]),
        add: _toInt(json["add"]),
        pairs: _toInt(json["pairs"]),
        id: json["_id"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "eye": eye,
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "pairs": pairs,
        "_id": id,
    };
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  final parsed = double.tryParse(value.toString());
  return parsed?.toInt();
}
