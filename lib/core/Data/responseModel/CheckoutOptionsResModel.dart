import 'dart:convert';

CheckoutOptionsResModel checkoutOptionsResModelFromJson(String str) =>
    CheckoutOptionsResModel.fromJson(json.decode(str));

String checkoutOptionsResModelToJson(CheckoutOptionsResModel data) =>
    json.encode(data.toJson());

class CheckoutOptionsResModel {
  String? message;
  int? code;
  bool? error;
  Data? data;

  CheckoutOptionsResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory CheckoutOptionsResModel.fromJson(Map<String, dynamic> json) =>
      CheckoutOptionsResModel(
        message: json['message']?.toString(),
        code: json['code'] is num ? (json['code'] as num).toInt() : int.tryParse('${json['code']}'),
        error: json['error'] is bool ? json['error'] : null,
        data: json['data'] == null ? null : Data.fromJson(json['data']),
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class Data {
  RegisteredAddress? registeredAddress;
  CourierOptions? courier;
  List<String>? courierModes;

  Data({
    this.registeredAddress,
    this.courier,
    this.courierModes,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        registeredAddress: json['registered_address'] == null
            ? null
            : RegisteredAddress.fromJson(json['registered_address']),
        courier: json['courier'] == null ? null : CourierOptions.fromJson(json['courier']),
        courierModes: json['courier_modes'] == null
            ? null
            : List<String>.from(json['courier_modes'].map((x) => x.toString())),
      );

  Map<String, dynamic> toJson() => {
        'registered_address': registeredAddress?.toJson(),
        'courier': courier?.toJson(),
        'courier_modes': courierModes == null ? null : List<dynamic>.from(courierModes!),
      };
}

class RegisteredAddress {
  String? name;
  String? phone;
  String? address;
  String? city;
  String? state;
  String? pincode;
  String? text;

  RegisteredAddress({
    this.name,
    this.phone,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.text,
  });

  factory RegisteredAddress.fromJson(Map<String, dynamic> json) => RegisteredAddress(
        name: json['name']?.toString(),
        phone: json['phone']?.toString(),
        address: json['address']?.toString(),
        city: json['city']?.toString(),
        state: json['state']?.toString(),
        pincode: json['pincode']?.toString(),
        text: json['text']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'address': address,
        'city': city,
        'state': state,
        'pincode': pincode,
        'text': text,
      };
}

class CourierOptions {
  String? defaultCourier;
  String? mode;
  bool? canChoose;
  List<String>? list;

  CourierOptions({
    this.defaultCourier,
    this.mode,
    this.canChoose,
    this.list,
  });

  factory CourierOptions.fromJson(Map<String, dynamic> json) => CourierOptions(
        defaultCourier: json['default']?.toString(),
        mode: json['mode']?.toString(),
        canChoose: json['can_choose'] is bool ? json['can_choose'] : null,
        list: json['list'] == null ? null : List<String>.from(json['list'].map((x) => x.toString())),
      );

  Map<String, dynamic> toJson() => {
        'default': defaultCourier,
        'mode': mode,
        'can_choose': canChoose,
        'list': list == null ? null : List<dynamic>.from(list!),
      };
}
