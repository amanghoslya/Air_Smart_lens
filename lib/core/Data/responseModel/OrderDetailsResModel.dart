// To parse this JSON data, do
//
//     final orderDetailsResModel = orderDetailsResModelFromJson(jsonString);

import 'dart:convert';

OrderDetailsResModel orderDetailsResModelFromJson(String str) => OrderDetailsResModel.fromJson(json.decode(str));

String orderDetailsResModelToJson(OrderDetailsResModel data) => json.encode(data.toJson());

class OrderDetailsResModel {
  String? message;
  int? code;
  bool? error;
  Data? data;

  OrderDetailsResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory OrderDetailsResModel.fromJson(Map<String, dynamic> json) => OrderDetailsResModel(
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
  String? id;
  String? orderNumber;
  CustomerId? customerId;
  String? placedBy;
  String? salespersonId;
  String? orderType;
  bool? isUrgent;
  num? urgentSurcharge;
  num? cartageCharge;
  int? cartonsCount;
  bool? isCartageFree;
  num? cartageRatePerCarton;
  String? shippingChargeMode;
  num? customerRatePerKg;
  String? status;
  String? deliveryPartner;
  String? trackingNumber;
  String? receiptImageUrl;
  num? shippedWeightKg;
  bool? courierReconciled;
  dynamic courierReconciliationId;
  List<Item>? items;
  num? subtotal;
  num? gstRate;
  num? gstAmount;
  num? totalAmount;
  String? paymentMode;
  dynamic dispatchedAt;
  bool? isStockWait;
  String? stockDecision;
  bool? isDisable;
  bool? isDeleted;
  int? date;
  int? month;
  int? year;
  int? createdAt;
  int? updatedAt;
  int? v;
  StockSummary? stockSummary;
  InvoiceSummary? invoiceSummary;

  /// Where the order is now, in the server's words: the status pill and the Order status steps.
  String? stepLabel;
  String? cancelLabel;
  List<OrderStep> steps;

  Data({
    this.stepLabel,
    this.cancelLabel,
    this.steps = const [],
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
    this.dispatchedAt,
    this.isStockWait,
    this.stockDecision,
    this.isDisable,
    this.isDeleted,
    this.date,
    this.month,
    this.year,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.stockSummary,
    this.invoiceSummary,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        stepLabel: json["step_label"]?.toString(),
        cancelLabel: json["cancel_label"]?.toString(),
        steps: OrderStep.listOf(json["steps"]),
        id: json["_id"],
        orderNumber: json["order_number"],
        customerId: json["customer_id"] == null ? null : CustomerId.fromJson(json["customer_id"]),
        placedBy: _id(json["placed_by"]),
        salespersonId: _id(json["salesperson_id"]),
        orderType: json["order_type"],
        isUrgent: json["is_urgent"],
        urgentSurcharge: json["urgent_surcharge"],
        cartageCharge: json["cartage_charge"],
        cartonsCount: json["cartons_count"],
        isCartageFree: json["is_cartage_free"],
        cartageRatePerCarton: json["cartage_rate_per_carton"],
        shippingChargeMode: json["shipping_charge_mode"],
        customerRatePerKg: json["customer_rate_per_kg"],
        status: json["status"],
        deliveryPartner: json["delivery_partner"],
        trackingNumber: json["tracking_number"],
        receiptImageUrl: json["receipt_image_url"],
        shippedWeightKg: json["shipped_weight_kg"],
        courierReconciled: json["courier_reconciled"],
        courierReconciliationId: json["courier_reconciliation_id"],
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        subtotal: json["subtotal"],
        gstRate: json["gst_rate"],
        gstAmount: json["gst_amount"],
        totalAmount: json["total_amount"],
        paymentMode: json["payment_mode"],
        dispatchedAt: json["dispatched_at"],
        isStockWait: json["is_stock_wait"],
        stockDecision: json["stock_decision"],
        isDisable: json["isDisable"],
        isDeleted: json["isDeleted"],
        date: json["date"],
        month: json["month"],
        year: json["year"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        stockSummary: json["stock_summary"] == null ? null : StockSummary.fromJson(json["stock_summary"]),
        invoiceSummary: json["invoice_summary"] == null ? null : InvoiceSummary.fromJson(json["invoice_summary"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "order_number": orderNumber,
        "customer_id": customerId?.toJson(),
        "placed_by": placedBy,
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
        "dispatched_at": dispatchedAt,
        "is_stock_wait": isStockWait,
        "stock_decision": stockDecision,
        "isDisable": isDisable,
        "isDeleted": isDeleted,
        "date": date,
        "month": month,
        "year": year,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "stock_summary": stockSummary?.toJson(),
        "invoice_summary": invoiceSummary?.toJson(),
      };
}

/// An id, also when the server sends the whole person in its place.
String? _id(dynamic v) => v is Map ? v['_id']?.toString() : v?.toString();

/// One step of Order status: {"n": 2, "key": "confirmed", "label": "Accepted", "sub": "Stock reserved", "done": true,
/// "current": true}.
class OrderStep {
  final int n;
  final String label;
  final String sub;
  final bool done;
  final bool current;

  const OrderStep({required this.n, required this.label, this.sub = '', this.done = false, this.current = false});

  static List<OrderStep> listOf(dynamic json) {
    final out = <OrderStep>[];
    for (final x in json is List ? json : const []) {
      if (x is! Map) continue;
      final label = '${x['label'] ?? x['key'] ?? ''}'.trim();
      if (label.isEmpty) continue;
      out.add(OrderStep(
        n: x['n'] is num ? (x['n'] as num).toInt() : out.length + 1,
        label: label,
        sub: '${x['sub'] ?? ''}'.trim(),
        done: x['done'] == true,
        current: x['current'] == true,
      ));
    }
    return out;
  }
}

class CustomerId {
  String? id;
  String? name;
  String? phone;
  String? email;
  String? state;
  String? city;
  String? address;
  String? pincode;

  CustomerId({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.state,
    this.city,
    this.address,
    this.pincode,
  });

  factory CustomerId.fromJson(Map<String, dynamic> json) => CustomerId(
        id: json["_id"],
        name: json["name"],
        phone: json["phone"],
        email: json["email"],
        state: json["state"],
        city: json["city"],
        address: json["address"],
        pincode: json["pincode"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "phone": phone,
        "email": email,
        "state": state,
        "city": city,
        "address": address,
        "pincode": pincode,
      };
}

class InvoiceSummary {
  num? subtotal;
  num? gstRate;
  num? gstAmount;
  num? urgentSurcharge;
  bool? isUrgent;
  int? cartonsCount;
  num? cartageCharge;
  bool? isCartageFree;
  num? totalAmount;

  InvoiceSummary({
    this.subtotal,
    this.gstRate,
    this.gstAmount,
    this.urgentSurcharge,
    this.isUrgent,
    this.cartonsCount,
    this.cartageCharge,
    this.isCartageFree,
    this.totalAmount,
  });

  factory InvoiceSummary.fromJson(Map<String, dynamic> json) => InvoiceSummary(
        subtotal: json["subtotal"],
        gstRate: json["gst_rate"],
        gstAmount: json["gst_amount"],
        urgentSurcharge: json["urgent_surcharge"],
        isUrgent: json["is_urgent"],
        cartonsCount: json["cartons_count"],
        cartageCharge: json["cartage_charge"],
        isCartageFree: json["is_cartage_free"],
        totalAmount: json["total_amount"],
      );

  Map<String, dynamic> toJson() => {
        "subtotal": subtotal,
        "gst_rate": gstRate,
        "gst_amount": gstAmount,
        "urgent_surcharge": urgentSurcharge,
        "is_urgent": isUrgent,
        "cartons_count": cartonsCount,
        "cartage_charge": cartageCharge,
        "is_cartage_free": isCartageFree,
        "total_amount": totalAmount,
      };
}

class Item {
  ProductId? productId;
  num? sph;
  double? cyl;
  int? axis;
  dynamic add;
  int? requestedQuantity;
  int? allocatedQuantity;
  num? unitPrice;
  String? unit;
  num? unitQuantity;
  num? unitRate;
  int? availableQuantity;
  int? shortQuantity;
  bool? isBackorder;
  List<dynamic>? boxLocations;
  String? id;
  String? brandImage;

  Item({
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
    this.availableQuantity,
    this.shortQuantity,
    this.isBackorder,
    this.boxLocations,
    this.id,
    this.brandImage,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        productId: json["product_id"] == null ? null : ProductId.fromJson(json["product_id"]),
        sph: json["sph"],
        cyl: json["cyl"]?.toDouble(),
        axis: json["axis"],
        add: json["add"],
        requestedQuantity: json["requested_quantity"],
        allocatedQuantity: json["allocated_quantity"],
        unitPrice: json["unit_price"],
        unit: json["unit"],
        unitQuantity: json["unit_quantity"],
        unitRate: json["unit_rate"],
        availableQuantity: json["available_quantity"],
        shortQuantity: json["short_quantity"],
        isBackorder: json["is_backorder"],
        boxLocations: json["box_locations"] == null ? [] : List<dynamic>.from(json["box_locations"]!.map((x) => x)),
        id: json["_id"],
        brandImage: json["brand_image"],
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
        "available_quantity": availableQuantity,
        "short_quantity": shortQuantity,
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

class StockSummary {
  bool? hasShortage;
  bool? needsDecision;
  String? stockDecision;
  bool? canContinueAvailable;
  int? totalRequestedPieces;
  int? totalAvailablePieces;
  int? totalShortPieces;
  List<ShortItem>? shortItems;
  String? message;

  StockSummary({
    this.hasShortage,
    this.needsDecision,
    this.stockDecision,
    this.canContinueAvailable,
    this.totalRequestedPieces,
    this.totalAvailablePieces,
    this.totalShortPieces,
    this.shortItems,
    this.message,
  });

  factory StockSummary.fromJson(Map<String, dynamic> json) => StockSummary(
        hasShortage: json["has_shortage"],
        needsDecision: json["needs_decision"],
        stockDecision: json["stock_decision"],
        canContinueAvailable: json["can_continue_available"],
        totalRequestedPieces: json["total_requested_pieces"],
        totalAvailablePieces: json["total_available_pieces"],
        totalShortPieces: json["total_short_pieces"],
        shortItems: json["short_items"] == null ? [] : List<ShortItem>.from(json["short_items"]!.map((x) => ShortItem.fromJson(x))),
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "has_shortage": hasShortage,
        "needs_decision": needsDecision,
        "stock_decision": stockDecision,
        "can_continue_available": canContinueAvailable,
        "total_requested_pieces": totalRequestedPieces,
        "total_available_pieces": totalAvailablePieces,
        "total_short_pieces": totalShortPieces,
        "short_items": shortItems == null ? [] : List<dynamic>.from(shortItems!.map((x) => x.toJson())),
        "message": message,
      };
}

class ShortItem {
  String? itemId;
  String? productId;
  String? productCode;
  String? brand;
  num? sph;
  double? cyl;
  int? axis;
  dynamic add;
  String? unit;
  int? requestedPieces;
  int? availablePieces;
  int? shortPieces;
  num? requestedUnitQuantity;
  num? availableUnitQuantity;
  num? shortUnitQuantity;
  String? message;

  ShortItem({
    this.itemId,
    this.productId,
    this.productCode,
    this.brand,
    this.sph,
    this.cyl,
    this.axis,
    this.add,
    this.unit,
    this.requestedPieces,
    this.availablePieces,
    this.shortPieces,
    this.requestedUnitQuantity,
    this.availableUnitQuantity,
    this.shortUnitQuantity,
    this.message,
  });

  factory ShortItem.fromJson(Map<String, dynamic> json) => ShortItem(
        itemId: json["item_id"],
        productId: json["product_id"],
        productCode: json["product_code"],
        brand: json["brand"],
        sph: json["sph"],
        cyl: json["cyl"]?.toDouble(),
        axis: json["axis"],
        add: json["add"],
        unit: json["unit"],
        requestedPieces: json["requested_pieces"],
        availablePieces: json["available_pieces"],
        shortPieces: json["short_pieces"],
        requestedUnitQuantity: json["requested_unit_quantity"],
        availableUnitQuantity: json["available_unit_quantity"],
        shortUnitQuantity: json["short_unit_quantity"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "item_id": itemId,
        "product_id": productId,
        "product_code": productCode,
        "brand": brand,
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "unit": unit,
        "requested_pieces": requestedPieces,
        "available_pieces": availablePieces,
        "short_pieces": shortPieces,
        "requested_unit_quantity": requestedUnitQuantity,
        "available_unit_quantity": availableUnitQuantity,
        "short_unit_quantity": shortUnitQuantity,
        "message": message,
      };
}
