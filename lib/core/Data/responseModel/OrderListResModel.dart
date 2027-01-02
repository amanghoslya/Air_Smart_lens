// To parse this JSON data, do
//
//     final orderListResModel = orderListResModelFromJson(jsonString);

import 'dart:convert';

OrderListResModel orderListResModelFromJson(String str) => OrderListResModel.fromJson(json.decode(str));

String orderListResModelToJson(OrderListResModel data) => json.encode(data.toJson());

class OrderListResModel {
  String? message;
  int? code;
  bool? error;
  Data? data;

  OrderListResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory OrderListResModel.fromJson(Map<String, dynamic> json) => OrderListResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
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
  int? total;
  int? page;
  int? limit;
  List<ListElement>? list;

  Data({
    this.total,
    this.page,
    this.limit,
    this.list,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        list: json["list"] == null ? [] : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
      };
}

class ListElement {
  String? id;
  String? orderNumber;
  String? customerId;
  PlacedBy? placedBy;
  String? salespersonId;
  String? orderType;
  bool? isUrgent;
  int? urgentSurcharge;
  int? cartageCharge;
  int? cartonsCount;
  bool? isCartageFree;
  int? cartageRatePerCarton;
  String? shippingChargeMode;
  int? customerRatePerKg;
  String? status;
  String? deliveryPartner;
  String? trackingNumber;
  String? receiptImageUrl;
  int? shippedWeightKg;
  bool? courierReconciled;
  dynamic courierReconciliationId;
  List<Item>? items;
  int? subtotal;
  int? gstRate;
  double? gstAmount;
  double? totalAmount;
  String? paymentMode;
  bool? isStockWait;
  bool? isDisable;
  bool? isDeleted;
  int? date;
  int? month;
  int? year;
  int? createdAt;
  int? updatedAt;
  int? v;

  /// The server's word on Change / Cancel order; null when it sent none.
  bool? canChange;

  /// Where the order is now, in the server's words ("Accepted"); null when it sent none.
  String? stepLabel;
  String? cancelLabel;

  ListElement({
    this.stepLabel,
    this.cancelLabel,
    this.canChange,
    this.id,
    this.orderNumber,
    this.customerId,
    this.placedBy,
    this.salespersonId,
    this.orderType,
    this.isUrgent,
    this.urgentSurcharge,
    this.cartageCharge,
    this.cartonsCount,
    this.isCartageFree,
    this.cartageRatePerCarton,
    this.shippingChargeMode,
    this.customerRatePerKg,
    this.status,
    this.deliveryPartner,
    this.trackingNumber,
    this.receiptImageUrl,
    this.shippedWeightKg,
    this.courierReconciled,
    this.courierReconciliationId,
    this.items,
    this.subtotal,
    this.gstRate,
    this.gstAmount,
    this.totalAmount,
    this.paymentMode,
    this.isStockWait,
    this.isDisable,
    this.isDeleted,
    this.date,
    this.month,
    this.year,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
        stepLabel: json["step_label"]?.toString(),
        cancelLabel: json["cancel_label"]?.toString(),
        canChange: json["can_change"] is bool ? json["can_change"] : null,
        id: json["_id"]?.toString(),
        orderNumber: json["order_number"]?.toString(),
        customerId: json["customer_id"]?.toString(),
        placedBy: json["placed_by"] == null ? null : PlacedBy.fromJson(json["placed_by"]),
        salespersonId: json["salesperson_id"]?.toString(),
        orderType: json["order_type"]?.toString(),
        isUrgent: json["is_urgent"],
        urgentSurcharge: json["urgent_surcharge"] != null ? (json["urgent_surcharge"] as num).toInt() : null,
        cartageCharge: json["cartage_charge"] != null ? (json["cartage_charge"] as num).toInt() : null,
        cartonsCount: json["cartons_count"] != null ? (json["cartons_count"] as num).toInt() : null,
        isCartageFree: json["is_cartage_free"],
        cartageRatePerCarton: json["cartage_rate_per_carton"] != null ? (json["cartage_rate_per_carton"] as num).toInt() : null,
        shippingChargeMode: json["shipping_charge_mode"]?.toString(),
        customerRatePerKg: json["customer_rate_per_kg"] != null ? (json["customer_rate_per_kg"] as num).toInt() : null,
        status: json["status"]?.toString(),
        deliveryPartner: json["delivery_partner"]?.toString(),
        trackingNumber: json["tracking_number"]?.toString(),
        receiptImageUrl: json["receipt_image_url"]?.toString(),
        shippedWeightKg: json["shipped_weight_kg"] != null ? (json["shipped_weight_kg"] as num).toInt() : null,
        courierReconciled: json["courier_reconciled"],
        courierReconciliationId: json["courier_reconciliation_id"],
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        subtotal: json["subtotal"] != null ? (json["subtotal"] as num).toInt() : null,
        gstRate: json["gst_rate"] != null ? (json["gst_rate"] as num).toInt() : null,
        gstAmount: json["gst_amount"] != null ? (json["gst_amount"] as num).toDouble() : null,
        totalAmount: json["total_amount"] != null ? (json["total_amount"] as num).toDouble() : null,
        paymentMode: json["payment_mode"]?.toString(),
        isStockWait: json["is_stock_wait"],
        isDisable: json["isDisable"],
        isDeleted: json["isDeleted"],
        date: json["date"] != null ? (json["date"] as num).toInt() : null,
        month: json["month"] != null ? (json["month"] as num).toInt() : null,
        year: json["year"] != null ? (json["year"] as num).toInt() : null,
        createdAt: json["createdAt"] != null ? (json["createdAt"] as num).toInt() : null,
        updatedAt: json["updatedAt"] != null ? (json["updatedAt"] as num).toInt() : null,
        v: json["__v"] != null ? (json["__v"] as num).toInt() : null,
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "order_number": orderNumber,
        "customer_id": customerId,
        "placed_by": placedBy?.toJson(),
        "salesperson_id": salespersonId,
        "order_type": orderType,
        "is_urgent": isUrgent,
        "urgent_surcharge": urgentSurcharge,
        "cartage_charge": cartageCharge,
        "cartons_count": cartonsCount,
        "is_cartage_free": isCartageFree,
        "cartage_rate_per_carton": cartageRatePerCarton,
        "shipping_charge_mode": shippingChargeMode,
        "customer_rate_per_kg": customerRatePerKg,
        "status": status,
        "delivery_partner": deliveryPartner,
        "tracking_number": trackingNumber,
        "receipt_image_url": receiptImageUrl,
        "shipped_weight_kg": shippedWeightKg,
        "courier_reconciled": courierReconciled,
        "courier_reconciliation_id": courierReconciliationId,
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
        "subtotal": subtotal,
        "gst_rate": gstRate,
        "gst_amount": gstAmount,
        "total_amount": totalAmount,
        "payment_mode": paymentMode,
        "is_stock_wait": isStockWait,
        "isDisable": isDisable,
        "isDeleted": isDeleted,
        "date": date,
        "month": month,
        "year": year,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
      };
}

class Item {
  ProductId? productId;
  double? sph;
  double? cyl;
  int? axis;
  dynamic add;
  int? requestedQuantity;
  int? allocatedQuantity;
  int? unitPrice;
  String? unit;
  int? unitQuantity;
  int? unitRate;
  bool? isBackorder;
  List<dynamic>? boxLocations;
  String? id;
  String? brandImage;

  /// The quantities as the server sent them: 1.5 pairs stay 1.5 (the whole numbers above cut them).
  num? exactRequestedQuantity;
  num? exactUnitQuantity;

  Item({
    this.exactRequestedQuantity,
    this.exactUnitQuantity,
    this.productId,
    this.sph,
    this.cyl,
    this.axis,
    this.add,
    this.requestedQuantity,
    this.allocatedQuantity,
    this.unitPrice,
    this.unit,
    this.unitQuantity,
    this.unitRate,
    this.isBackorder,
    this.boxLocations,
    this.id,
    this.brandImage,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        exactRequestedQuantity: json["requested_quantity"] as num?,
        exactUnitQuantity: json["unit_quantity"] as num?,
        productId: json["product_id"] == null ? null : ProductId.fromJson(json["product_id"]),
        sph: json["sph"] != null ? (json["sph"] as num).toDouble() : null,
        cyl: json["cyl"] != null ? (json["cyl"] as num).toDouble() : null,
        axis: json["axis"] != null ? (json["axis"] as num).toInt() : null,
        add: json["add"],
        requestedQuantity: json["requested_quantity"] != null ? (json["requested_quantity"] as num).toInt() : null,
        allocatedQuantity: json["allocated_quantity"] != null ? (json["allocated_quantity"] as num).toInt() : null,
        unitPrice: json["unit_price"] != null ? (json["unit_price"] as num).toInt() : null,
        unit: json["unit"]?.toString(),
        unitQuantity: json["unit_quantity"] != null ? (json["unit_quantity"] as num).toInt() : null,
        unitRate: json["unit_rate"] != null ? (json["unit_rate"] as num).toInt() : null,
        isBackorder: json["is_backorder"],
        boxLocations: json["box_locations"] == null ? [] : List<dynamic>.from(json["box_locations"]!.map((x) => x)),
        id: json["_id"]?.toString(),
        brandImage: json["brand_image"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "product_id": productId?.toJson(),
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "requested_quantity": requestedQuantity,
        "allocated_quantity": allocatedQuantity,
        "unit_price": unitPrice,
        "unit": unit,
        "unit_quantity": unitQuantity,
        "unit_rate": unitRate,
        "is_backorder": isBackorder,
        "box_locations": boxLocations == null ? [] : List<dynamic>.from(boxLocations!.map((x) => x)),
        "_id": id,
        "brand_image": brandImage,
      };
}

class ProductId {
  String? id;
  String? brand;
  String? brandImage;
  double? index;
  String? base;
  String? coating;
  String? lensType;
  int? diameter;
  String? productCode;

  ProductId({
    this.id,
    this.brand,
    this.brandImage,
    this.index,
    this.base,
    this.coating,
    this.lensType,
    this.diameter,
    this.productCode,
  });

  factory ProductId.fromJson(Map<String, dynamic> json) => ProductId(
        id: json["_id"],
        brand: json["brand"],
        brandImage: json["brand_image"],
        index: json["index"]?.toDouble(),
        base: json["base"],
        coating: json["coating"],
        lensType: json["lens_type"],
        diameter: json["diameter"],
        productCode: json["product_code"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "brand": brand,
        "brand_image": brandImage,
        "index": index,
        "base": base,
        "coating": coating,
        "lens_type": lensType,
        "diameter": diameter,
        "product_code": productCode,
      };
}

class PlacedBy {
  String? id;
  String? name;
  dynamic phone;

  PlacedBy({
    this.id,
    this.name,
    this.phone,
  });

  factory PlacedBy.fromJson(Map<String, dynamic> json) => PlacedBy(
        id: json["_id"]?.toString(),
        name: json["name"]?.toString(),
        phone: json["phone"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "phone": phone,
      };
}
