// To parse this JSON data, do
//
//     final stockDecisionBodyModel = stockDecisionBodyModelFromJson(jsonString);

import 'dart:convert';

StockDecisionBodyModel stockDecisionBodyModelFromJson(String str) =>
    StockDecisionBodyModel.fromJson(json.decode(str));

String stockDecisionBodyModelToJson(StockDecisionBodyModel data) =>
    json.encode(data.toJson());

class StockDecisionBodyModel {
  String action;

  StockDecisionBodyModel({required this.action});

  factory StockDecisionBodyModel.fromJson(Map<String, dynamic> json) =>
      StockDecisionBodyModel(
        action: json["action"] ?? "continue_available",
      );

  Map<String, dynamic> toJson() => {
        "action": action,
      };
}
