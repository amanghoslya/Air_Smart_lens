// Body of POST /customer/order/checkout: places what add-to-cart put in the server's cart.
//
//     {
//       "orderType": "parcel",
//       "paymentMode": "Credit",
//       "isUrgentDelivery": false,
//       "deliveryPartner": "Blue Dart"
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
  String? deliveryPartner;

  CheckoutBodyModel({
    this.orderType,
    this.paymentMode,
    this.isUrgentDelivery,
    this.deliveryPartner,
  });

  factory CheckoutBodyModel.fromJson(Map<String, dynamic> json) => CheckoutBodyModel(
        orderType: json["orderType"],
        paymentMode: json["paymentMode"],
        isUrgentDelivery: json["isUrgentDelivery"],
        deliveryPartner: json["deliveryPartner"],
      );

  Map<String, dynamic> toJson() => {
        "orderType": orderType,
        "paymentMode": paymentMode,
        "isUrgentDelivery": isUrgentDelivery,
        "deliveryPartner": deliveryPartner,
      };
}
