// To parse this JSON data, do
//
//     final orderCancelledResModel = orderCancelledResModelFromJson(jsonString);

import 'dart:convert';

OrderCancelledResModel orderCancelledResModelFromJson(String str) => OrderCancelledResModel.fromJson(json.decode(str));

String orderCancelledResModelToJson(OrderCancelledResModel data) => json.encode(data.toJson());

class OrderCancelledResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    OrderCancelledResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory OrderCancelledResModel.fromJson(Map<String, dynamic> json) => OrderCancelledResModel(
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

    Data({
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
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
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
    };
}

class Item {
    String? etaDate;
    String? stockNote;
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
    List<dynamic>? boxLocations;
    String? id;

    Item({
        this.etaDate,
        this.stockNote,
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
    });

    factory Item.fromJson(Map<String, dynamic> json) => Item(
        etaDate: json["eta_date"],
        stockNote: json["stock_note"],
        productId: json["product_id"],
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
    );

    Map<String, dynamic> toJson() => {
        "eta_date": etaDate,
        "stock_note": stockNote,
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
        "box_locations": boxLocations == null ? [] : List<dynamic>.from(boxLocations!.map((x) => x)),
        "_id": id,
    };
}
