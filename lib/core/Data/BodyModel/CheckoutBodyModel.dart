// // Body of POST /customer/order/checkout: places what add-to-cart put in the server's cart.
// //
// //     {
// //       "orderType": "parcel",
// //       "paymentMode": "Credit",
// //       "is_urgent": false,
// //       "deliveryPartner": "",
// //       "courierMode": "Surface",
// //       "address": "new",
// //       "ship": {
// //         "name": "Ravi Opticals",
// //         "phone": "9829011111",
// //         "address": "22 MI Road",
// //         "city": "Ajmer",
// //         "state": "Rajasthan",
// //         "pincode": "305001"
// //       },
// //       "customerRef": "Mr Verma, job 214",
// //       "note": ""
// //     }

// import 'dart:convert';

// CheckoutBodyModel checkoutBodyModelFromJson(String str) => CheckoutBodyModel.fromJson(json.decode(str));

// String checkoutBodyModelToJson(CheckoutBodyModel data) => json.encode(data.toJson());

// class CheckoutBodyModel {
//   /// 'parcel' or 'bulk'.
//   String? orderType;

//   /// 'Credit'.
//   String? paymentMode;
//   bool? isUrgentDelivery;
//   bool? isUrgent;
//   String? deliveryPartner;

//   /// 'Surface' or 'Air'.
//   String? courierMode;

//   /// 'new' when dispatching to a new address for this order.
//   String? address;
//   CheckoutShipAddress? ship;
//   String? customerRef;
//   String? note;

//   CheckoutBodyModel({
//     this.orderType,
//     this.paymentMode,
//     this.isUrgentDelivery,
//     this.isUrgent,
//     this.deliveryPartner,
//     this.courierMode,
//     this.address,
//     this.ship,
//     this.customerRef,
//     this.note,
//   });

//   factory CheckoutBodyModel.fromJson(Map<String, dynamic> json) => CheckoutBodyModel(
//         orderType: json['orderType']?.toString(),
//         paymentMode: json['paymentMode']?.toString(),
//         isUrgentDelivery: json['isUrgentDelivery'] is bool ? json['isUrgentDelivery'] : null,
//         isUrgent: json['is_urgent'] is bool ? json['is_urgent'] : null,
//         deliveryPartner: json['deliveryPartner']?.toString(),
//         courierMode: json['courierMode']?.toString(),
//         address: json['address']?.toString(),
//         ship: json['ship'] == null ? null : CheckoutShipAddress.fromJson(json['ship']),
//         customerRef: json['customerRef']?.toString(),
//         note: json['note']?.toString(),
//       );

//   Map<String, dynamic> toJson() => {
//         'orderType': orderType,
//         'paymentMode': paymentMode,
//         'is_urgent': isUrgent ?? isUrgentDelivery ?? false,
//         'deliveryPartner': deliveryPartner ?? '',
//         if (courierMode != null) 'courierMode': courierMode,
//         if (address != null) 'address': address,
//         if (ship != null) 'ship': ship!.toJson(),
//         if (customerRef != null) 'customerRef': customerRef,
//         'note': note ?? '',
//       };
// }

// class CheckoutShipAddress {
//   String? name;
//   String? phone;
//   String? address;
//   String? city;
//   String? state;
//   String? pincode;

//   CheckoutShipAddress({
//     this.name,
//     this.phone,
//     this.address,
//     this.city,
//     this.state,
//     this.pincode,
//   });

//   factory CheckoutShipAddress.fromJson(Map<String, dynamic> json) => CheckoutShipAddress(
//         name: json['name']?.toString(),
//         phone: json['phone']?.toString(),
//         address: json['address']?.toString(),
//         city: json['city']?.toString(),
//         state: json['state']?.toString(),
//         pincode: json['pincode']?.toString(),
//       );

//   Map<String, dynamic> toJson() => {
//         'name': name ?? '',
//         'phone': phone ?? '',
//         'address': address ?? '',
//         'city': city ?? '',
//         'state': state ?? '',
//         'pincode': pincode ?? '',
//       };
// }

// Body of POST /customer/order/checkout: places what add-to-cart put in the server's cart.
//
//     {
//       "orderType": "parcel",
//       "paymentMode": "Credit",
//       "is_urgent": false,
//       "deliveryPartner": "",
//       "courierMode": "Surface",
//       "address": "new",
//       "ship": {
//         "name": "Ravi Opticals",
//         "phone": "9829011111",
//         "address": "22 MI Road",
//         "city": "Ajmer",
//         "state": "Rajasthan",
//         "pincode": "305001"
//       },
//       "customerRef": "Mr Verma, job 214",
//       "note": ""
//     }

import 'dart:convert';

CheckoutBodyModel checkoutBodyModelFromJson(String str) => CheckoutBodyModel.fromJson(json.decode(str));

String checkoutBodyModelToJson(CheckoutBodyModel data) => json.encode(data.toJson());

class CheckoutBodyModel {
  /// 'parcel' or 'bulk'.
  String? orderType;

  /// 'Credit'.
  String? paymentMode;
  bool? isUrgentDelivery;
  bool? isUrgent;
  String? deliveryPartner;

  /// 'Surface' or 'Air'.
  String? courierMode;

  /// 'new' when dispatching to a new address for this order.
  String? address;
  CheckoutShipAddress? ship;
  String? customerRef;
  String? note;

  /// The login sends its cart as a request (see `AppState.sendsRequest`): only the note goes with it.
  bool isRequest;

  CheckoutBodyModel({
    this.isRequest = false,
    this.orderType,
    this.paymentMode,
    this.isUrgentDelivery,
    this.isUrgent,
    this.deliveryPartner,
    this.courierMode,
    this.address,
    this.ship,
    this.customerRef,
    this.note,
  });

  factory CheckoutBodyModel.fromJson(Map<String, dynamic> json) => CheckoutBodyModel(
        orderType: json['orderType']?.toString(),
        paymentMode: json['paymentMode']?.toString(),
        isUrgentDelivery: json['isUrgentDelivery'] is bool ? json['isUrgentDelivery'] : null,
        isUrgent: json['is_urgent'] is bool ? json['is_urgent'] : null,
        deliveryPartner: json['deliveryPartner']?.toString(),
        courierMode: json['courierMode']?.toString(),
        address: json['address']?.toString(),
        ship: json['ship'] == null ? null : CheckoutShipAddress.fromJson(json['ship']),
        customerRef: json['customerRef']?.toString(),
        note: json['note']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'orderType': orderType,
        'paymentMode': paymentMode,
        'is_urgent': isUrgent ?? isUrgentDelivery ?? false,
        if (isRequest) ...{
          if (note?.trim().isNotEmpty == true) 'note': note!.trim().length > 500 ? note!.trim().substring(0, 500) : note!.trim(),
        } else ...{
          'deliveryPartner': deliveryPartner ?? '',
          if (courierMode != null) 'courierMode': courierMode,
          if (address != null) 'address': address,
          if (ship != null) 'ship': ship!.toJson(),
          if (customerRef != null) 'customerRef': customerRef,
          'note': note ?? '',
        },
      };
}

class CheckoutShipAddress {
  String? name;
  String? phone;
  String? address;
  String? city;
  String? state;
  String? pincode;

  CheckoutShipAddress({
    this.name,
    this.phone,
    this.address,
    this.city,
    this.state,
    this.pincode,
  });

  factory CheckoutShipAddress.fromJson(Map<String, dynamic> json) => CheckoutShipAddress(
        name: json['name']?.toString(),
        phone: json['phone']?.toString(),
        address: json['address']?.toString(),
        city: json['city']?.toString(),
        state: json['state']?.toString(),
        pincode: json['pincode']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'name': name ?? '',
        'phone': phone ?? '',
        'address': address ?? '',
        'city': city ?? '',
        'state': state ?? '',
        'pincode': pincode ?? '',
      };
}
