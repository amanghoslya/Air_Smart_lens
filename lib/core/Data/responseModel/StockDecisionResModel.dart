// To parse this JSON data, do
//
//     final stockDecisionResModel = stockDecisionResModelFromJson(jsonString);

import 'dart:convert';

StockDecisionResModel stockDecisionResModelFromJson(String str) =>
    StockDecisionResModel.fromJson(json.decode(str));

String stockDecisionResModelToJson(StockDecisionResModel data) =>
    json.encode(data.toJson());

class StockDecisionResModel {
  String? message;
  int? code;
  bool? error;
  StockDecisionData? data;

  StockDecisionResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory StockDecisionResModel.fromJson(Map<String, dynamic> json) =>
      StockDecisionResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
        data: json["data"] == null
            ? null
            : StockDecisionData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class StockDecisionData {
  String? id;
  String? orderNumber;
  String? customerId;
  dynamic placedBy;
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
  List<StockDecisionItem>? items;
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
  dynamic date;
  dynamic month;
  dynamic year;
  dynamic createdAt;
  dynamic updatedAt;
  int? v;
  StockSummary? stockSummary;
  InvoiceSummary? invoiceSummary;

  StockDecisionData({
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

  factory StockDecisionData.fromJson(Map<String, dynamic> json) =>
      StockDecisionData(
        id: json["_id"],
        orderNumber: json["order_number"],
        customerId: json["customer_id"],
        placedBy: json["placed_by"],
        salespersonId: json["salesperson_id"],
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
        items: json["items"] == null
            ? []
            : List<StockDecisionItem>.from(
                json["items"]!.map((x) => StockDecisionItem.fromJson(x))),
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
        stockSummary: json["stock_summary"] == null
            ? null
            : StockSummary.fromJson(json["stock_summary"]),
        invoiceSummary: json["invoice_summary"] == null
            ? null
            : InvoiceSummary.fromJson(json["invoice_summary"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "order_number": orderNumber,
        "customer_id": customerId,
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
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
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

class StockDecisionItem {
  dynamic productId;
  dynamic sph;
  dynamic cyl;
  dynamic axis;
  dynamic add;
  num? requestedQuantity;
  num? allocatedQuantity;
  num? unitPrice;
  String? unit;
  num? unitQuantity;
  num? unitRate;
  num? availableQuantity;
  num? shortQuantity;
  bool? isBackorder;
  String? etaDate;
  String? stockNote;
  List<dynamic>? boxLocations;
  String? id;

  StockDecisionItem({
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
    this.etaDate,
    this.stockNote,
    this.boxLocations,
    this.id,
  });

  factory StockDecisionItem.fromJson(Map<String, dynamic> json) =>
      StockDecisionItem(
        productId: json["product_id"],
        sph: json["sph"],
        cyl: json["cyl"],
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
        etaDate: json["eta_date"],
        stockNote: json["stock_note"],
        boxLocations: json["box_locations"] == null
            ? []
            : List<dynamic>.from(json["box_locations"]!.map((x) => x)),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "product_id": productId,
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
        "eta_date": etaDate,
        "stock_note": stockNote,
        "box_locations": boxLocations == null
            ? []
            : List<dynamic>.from(boxLocations!.map((x) => x)),
        "_id": id,
      };
}

class StockSummary {
  bool? hasShortage;
  bool? needsDecision;
  String? stockDecision;
  bool? canContinueAvailable;
  num? totalRequestedPieces;
  num? totalAvailablePieces;
  num? totalShortPieces;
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
        shortItems: json["short_items"] == null
            ? []
            : List<ShortItem>.from(
                json["short_items"]!.map((x) => ShortItem.fromJson(x))),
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
        "short_items": shortItems == null
            ? []
            : List<dynamic>.from(shortItems!.map((x) => x.toJson())),
        "message": message,
      };
}

class ShortItem {
  String? itemId;
  dynamic productId;
  String? productCode;
  String? brand;
  dynamic sph;
  dynamic cyl;
  dynamic axis;
  dynamic add;
  String? unit;
  num? requestedPieces;
  num? availablePieces;
  num? shortPieces;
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
        cyl: json["cyl"],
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
