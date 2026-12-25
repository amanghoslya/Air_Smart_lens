// To parse this JSON data, do
//
//     final saveForLaterBodyModel = saveForLaterBodyModelFromJson(jsonString);

import 'dart:convert';

SaveForLaterBodyModel saveForLaterBodyModelFromJson(String str) => SaveForLaterBodyModel.fromJson(json.decode(str));

String saveForLaterBodyModelToJson(SaveForLaterBodyModel data) => json.encode(data.toJson());

class SaveForLaterBodyModel {
  final String? choice;

  SaveForLaterBodyModel({
    this.choice,
  });

  factory SaveForLaterBodyModel.fromJson(Map<String, dynamic> json) => SaveForLaterBodyModel(
        choice: json["choice"],
      );

  Map<String, dynamic> toJson() => {
        "choice": choice,
      };
}
