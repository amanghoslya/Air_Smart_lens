// Response of GET /customer/sub-customers: the owner's staff logins.
//
//     {"message": "...", "code": 0, "error": false, "data": [ {sub-customer}, ... ]}
//
// The list is read from `data` itself or from the first list inside it
// (`data.subCustomers`, `data.list`, `data.docs`, ...), so a paged answer works too.
//
// A sub-customer:
//
//     {"_id": "...", "name": "Amit Kumar", "phone": "9811223344", "is_active": true,
//      "permissions": {"allow_order": true, "allow_cart": true, "show_quantity": true, "hide_price": false}}
//
// The permissions may also come as `subcustomer_permissions` (as in GET /customer/profile)
// or as top-level fields.

import 'dart:convert';

import 'package:air_smart_lens/core/Utils/json_parse.dart';

SubCustomersResModel subCustomersResModelFromJson(String str) => SubCustomersResModel.fromJson(json.decode(str));

String subCustomersResModelToJson(SubCustomersResModel data) => json.encode(data.toJson());

class SubCustomersResModel {
  String? message;
  int? code;
  bool? error;
  List<SubCustomer> data;

  SubCustomersResModel({this.message, this.code, this.error, this.data = const []});

  factory SubCustomersResModel.fromJson(Map<String, dynamic> json) => SubCustomersResModel(
        message: jsonString(json["message"]),
        code: jsonInt(json["code"]),
        error: jsonBool(json["error"]),
        data: jsonList(_findList(json["data"]), SubCustomer.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": [for (final d in data) d.toJson()],
      };

  static const _listKeys = ['subCustomers', 'sub_customers', 'subcustomers', 'list', 'items', 'docs', 'rows', 'results', 'customers', 'data'];

  static List<dynamic>? _findList(dynamic d) {
    if (d is List) return d;
    if (d is! Map) return null;
    for (final k in _listKeys) {
      final v = d[k];
      if (v is List) return v;
      if (v is Map) {
        final inner = _findList(v);
        if (inner != null) return inner;
      }
    }
    for (final v in d.values) {
      if (v is List) return v;
    }
    return null;
  }
}

class SubCustomer {
  String? id;
  String? name;
  String? phone;
  bool isActive;
  SubCustomerPermissions permissions;

  SubCustomer({this.id, this.name, this.phone, this.isActive = true, SubCustomerPermissions? permissions})
      : permissions = permissions ?? SubCustomerPermissions();

  factory SubCustomer.fromJson(Map<String, dynamic> json) {
    final p = jsonMap(json["permissions"]) ?? jsonMap(json["subcustomer_permissions"]) ?? json;
    return SubCustomer(
      id: jsonId(json["_id"] ?? json["id"]),
      name: jsonString(json["name"]),
      phone: jsonString(json["phone"] ?? json["mobile"] ?? json["phone_number"]),
      isActive: jsonBool(json["is_active"] ?? json["isActive"]) ?? true,
      permissions: SubCustomerPermissions.fromJson(p),
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "phone": phone,
        "is_active": isActive,
        "permissions": permissions.toJson(),
      };
}

class SubCustomerPermissions {
  bool allowOrder;
  bool allowCart;
  bool showQuantity;
  bool hidePrice;

  SubCustomerPermissions({this.allowOrder = false, this.allowCart = false, this.showQuantity = false, this.hidePrice = false});

  factory SubCustomerPermissions.fromJson(Map<String, dynamic> json) => SubCustomerPermissions(
        allowOrder: jsonBool(json["allow_order"]) ?? false,
        allowCart: jsonBool(json["allow_cart"]) ?? false,
        showQuantity: jsonBool(json["show_quantity"]) ?? false,
        hidePrice: jsonBool(json["hide_price"]) ?? false,
      );

  Map<String, dynamic> toJson() => {
        "allow_order": allowOrder,
        "allow_cart": allowCart,
        "show_quantity": showQuantity,
        "hide_price": hidePrice,
      };
}
