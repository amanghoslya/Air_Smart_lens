// To parse this JSON data, do
//
//     final invoicesFetchedListResModel = invoicesFetchedListResModelFromJson(jsonString);

import 'dart:convert';

import 'package:air_smart_lens/core/Utils/json_parse.dart';

InvoicesFetchedListResModel invoicesFetchedListResModelFromJson(String str) => InvoicesFetchedListResModel.fromJson(json.decode(str));

String invoicesFetchedListResModelToJson(InvoicesFetchedListResModel data) => json.encode(data.toJson());

class InvoicesFetchedListResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    InvoicesFetchedListResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory InvoicesFetchedListResModel.fromJson(Map<String, dynamic> json) => InvoicesFetchedListResModel(
        message: jsonString(json["message"]),
        code: jsonInt(json["code"]),
        error: jsonBool(json["error"]),
        data: _readData(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
    };
}

/// `data` is normally `{list, total, ...}`; accept a bare list too.
Data? _readData(dynamic v) {
    if (v is List) return Data(list: jsonList(v, ListElement.fromJson));
    final m = jsonMap(v);
    return m == null ? null : Data.fromJson(m);
}

class Data {
    List<ListElement>? list;
    int? total;
    int? page;
    int? limit;
    int? totalPages;
    Summary? summary;

    Data({
        this.list,
        this.total,
        this.page,
        this.limit,
        this.totalPages,
        this.summary,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        list: jsonList(json["list"] ?? json["invoices"], ListElement.fromJson),
        total: jsonInt(json["total"]),
        page: jsonInt(json["page"]),
        limit: jsonInt(json["limit"]),
        totalPages: jsonInt(json["totalPages"]),
        summary: jsonMap(json["summary"]) == null ? null : Summary.fromJson(jsonMap(json["summary"])!),
    );

    Map<String, dynamic> toJson() => {
        "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "summary": summary?.toJson(),
    };
}

class ListElement {
    String? id;
    String? invoiceNumber;
    String? orderId;
    String? orderNumber;
    int? date;
    String? status;
    String? statusLabel;
    String? orderType;
    bool? isUrgent;
    int? dispatchedAt;
    String? courier;
    String? trackingNumber;
    String? billedBy;
    BilledTo? billedTo;
    PlacedBy? placedBy;
    List<Item>? items;
    int? pieces;
    num? subtotal;
    int? gstRate;
    num? gstAmount;
    num? urgentSurcharge;
    num? cartageCharge;
    bool? isCartageFree;
    num? totalAmount;

    ListElement({
        this.id,
        this.invoiceNumber,
        this.orderId,
        this.orderNumber,
        this.date,
        this.status,
        this.statusLabel,
        this.orderType,
        this.isUrgent,
        this.dispatchedAt,
        this.courier,
        this.trackingNumber,
        this.billedBy,
        this.billedTo,
        this.placedBy,
        this.items,
        this.pieces,
        this.subtotal,
        this.gstRate,
        this.gstAmount,
        this.urgentSurcharge,
        this.cartageCharge,
        this.isCartageFree,
        this.totalAmount,
    });

    factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
        id: jsonString(json["_id"] ?? json["id"]),
        invoiceNumber: jsonString(json["invoice_number"]),
        orderId: jsonId(json["order_id"]),
        orderNumber: jsonString(json["order_number"]),
        date: jsonEpoch(json["date"]),
        status: jsonString(json["status"]),
        statusLabel: jsonString(json["status_label"]),
        orderType: jsonString(json["order_type"]),
        isUrgent: jsonBool(json["is_urgent"]),
        dispatchedAt: jsonEpoch(json["dispatched_at"]),
        courier: jsonString(json["courier"]),
        trackingNumber: jsonString(json["tracking_number"]),
        billedBy: jsonString(json["billed_by"]),
        billedTo: jsonMap(json["billed_to"]) == null ? null : BilledTo.fromJson(jsonMap(json["billed_to"])!),
        placedBy: jsonMap(json["placed_by"]) == null ? null : PlacedBy.fromJson(jsonMap(json["placed_by"])!),
        items: jsonList(json["items"], Item.fromJson),
        pieces: jsonInt(json["pieces"]),
        subtotal: jsonNum(json["subtotal"]),
        gstRate: jsonInt(json["gst_rate"]),
        gstAmount: jsonNum(json["gst_amount"]),
        urgentSurcharge: jsonNum(json["urgent_surcharge"]),
        cartageCharge: jsonNum(json["cartage_charge"]),
        isCartageFree: jsonBool(json["is_cartage_free"]),
        totalAmount: jsonNum(json["total_amount"]),
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "invoice_number": invoiceNumber,
        "order_id": orderId,
        "order_number": orderNumber,
        "date": date,
        "status": status,
        "status_label": statusLabel,
        "order_type": orderType,
        "is_urgent": isUrgent,
        "dispatched_at": dispatchedAt,
        "courier": courier,
        "tracking_number": trackingNumber,
        "billed_by": billedBy,
        "billed_to": billedTo?.toJson(),
        "placed_by": placedBy?.toJson(),
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
        "pieces": pieces,
        "subtotal": subtotal,
        "gst_rate": gstRate,
        "gst_amount": gstAmount,
        "urgent_surcharge": urgentSurcharge,
        "cartage_charge": cartageCharge,
        "is_cartage_free": isCartageFree,
        "total_amount": totalAmount,
    };
}

class BilledTo {
    String? name;
    String? owner;
    String? customerCode;
    String? phone;
    String? gstNo;
    String? address;

    BilledTo({
        this.name,
        this.owner,
        this.customerCode,
        this.phone,
        this.gstNo,
        this.address,
    });

    factory BilledTo.fromJson(Map<String, dynamic> json) => BilledTo(
        name: jsonString(json["name"]),
        owner: jsonString(json["owner"]),
        customerCode: jsonString(json["customer_code"]),
        phone: jsonString(json["phone"]),
        gstNo: jsonString(json["gst_no"]),
        address: jsonString(json["address"]),
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "owner": owner,
        "customer_code": customerCode,
        "phone": phone,
        "gst_no": gstNo,
        "address": address,
    };
}

class Item {
    String? productId;
    String? product;
    String? productCode;
    String? lensType;
    double? index;
    String? coating;
    String? brandImage;
    String? power;
    double? sph;
    double? cyl;
    int? axis;
    double? add;
    String? unit;
    double? quantity;
    int? pieces;
    num? rate;
    num? amount;

    Item({
        this.productId,
        this.product,
        this.productCode,
        this.lensType,
        this.index,
        this.coating,
        this.brandImage,
        this.power,
        this.sph,
        this.cyl,
        this.axis,
        this.add,
        this.unit,
        this.quantity,
        this.pieces,
        this.rate,
        this.amount,
    });

    factory Item.fromJson(Map<String, dynamic> json) => Item(
        productId: jsonId(json["product_id"]),
        product: jsonString(json["product"]),
        productCode: jsonString(json["product_code"]),
        lensType: jsonString(json["lens_type"]),
        index: jsonDouble(json["index"]),
        coating: jsonString(json["coating"]),
        brandImage: jsonString(json["brand_image"]),
        power: jsonString(json["power"]),
        sph: jsonDouble(json["sph"]),
        cyl: jsonDouble(json["cyl"]),
        axis: jsonInt(json["axis"]),
        add: jsonDouble(json["add"]),
        unit: jsonString(json["unit"]),
        quantity: jsonDouble(json["quantity"]),
        pieces: jsonInt(json["pieces"]),
        rate: jsonNum(json["rate"]),
        amount: jsonNum(json["amount"]),
    );

    Map<String, dynamic> toJson() => {
        "product_id": productId,
        "product": product,
        "product_code": productCode,
        "lens_type": lensType,
        "index": index,
        "coating": coating,
        "brand_image": brandImage,
        "power": power,
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
        "unit": unit,
        "quantity": quantity,
        "pieces": pieces,
        "rate": rate,
        "amount": amount,
    };
}

class PlacedBy {
    String? id;
    String? name;

    PlacedBy({
        this.id,
        this.name,
    });

    factory PlacedBy.fromJson(Map<String, dynamic> json) => PlacedBy(
        id: jsonString(json["_id"] ?? json["id"]),
        name: jsonString(json["name"]),
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
    };
}

class Summary {
    int? count;
    num? subtotal;
    num? gstAmount;
    num? totalAmount;

    Summary({
        this.count,
        this.subtotal,
        this.gstAmount,
        this.totalAmount,
    });

    factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        count: jsonInt(json["count"]),
        subtotal: jsonNum(json["subtotal"]),
        gstAmount: jsonNum(json["gst_amount"]),
        totalAmount: jsonNum(json["total_amount"]),
    );

    Map<String, dynamic> toJson() => {
        "count": count,
        "subtotal": subtotal,
        "gst_amount": gstAmount,
        "total_amount": totalAmount,
    };
}
