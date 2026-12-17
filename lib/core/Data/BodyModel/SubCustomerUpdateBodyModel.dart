// Body of PUT /customer/sub-customers/{id}: a staff login's name, phone, active flag and switches.
//
//     {"name": "Amit Kumar", "phone": "9811223344", "is_active": true,
//      "permissions": {"allow_order": true, "allow_cart": true, "show_quantity": true, "hide_price": false}}

import 'dart:convert';

import 'package:air_smart_lens/core/Data/responseModel/SubCustomersResModel.dart';

String subCustomerUpdateBodyModelToJson(SubCustomerUpdateBodyModel data) => json.encode(data.toJson());

class SubCustomerUpdateBodyModel {
  String? name;
  String? phone;
  bool isActive;
  SubCustomerPermissions permissions;

  SubCustomerUpdateBodyModel({this.name, this.phone, this.isActive = true, required this.permissions});

  Map<String, dynamic> toJson() => {
        "name": name,
        "phone": phone,
        "is_active": isActive,
        "permissions": permissions.toJson(),
      };
}
