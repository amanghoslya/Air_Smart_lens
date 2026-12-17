// Body of POST /customer/sub-customers: a new staff login.
//
//     {"name": "Amit Kumar", "phone": "9811223344",
//      "allow_order": true, "allow_cart": true, "show_quantity": true, "hide_price": false}
//
// No password is sent: staff sign in with their mobile number and a one-time code.

import 'dart:convert';

import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';

String subCustomerCreateBodyModelToJson(SubCustomerCreateBodyModel data) => json.encode(data.toJson());

class SubCustomerCreateBodyModel {
  String name;

  /// 10 digits, without +91.
  String phone;
  SubCustomerPermissions permissions;

  SubCustomerCreateBodyModel({required this.name, required this.phone, required this.permissions});

  Map<String, dynamic> toJson() => {
        "name": name,
        "phone": phone,
        ...permissions.toJson(),
      };
}
