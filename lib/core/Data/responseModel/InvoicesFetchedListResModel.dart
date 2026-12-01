// To parse this JSON data, do
//
//     final invoicesFetchedListResModel = invoicesFetchedListResModelFromJson(jsonString);

import 'dart:convert';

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
        list: json["list"] == null ? [] : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        summary: json["summary"] == null ? null : Summary.fromJson(json["summary"]),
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
    int? subtotal;
    int? gstRate;
    int? gstAmount;
    int? urgentSurcharge;
    int? cartageCharge;
    bool? isCartageFree;
    int? totalAmount;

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
        id: json["_id"],
        invoiceNumber: json["invoice_number"],
        orderId: json["order_id"],
        orderNumber: json["order_number"],
        date: json["date"],
        status: json["status"],
        statusLabel: json["status_label"],
        orderType: json["order_type"],
        isUrgent: json["is_urgent"],
        dispatchedAt: json["dispatched_at"],
        courier: json["courier"],
        trackingNumber: json["tracking_number"],
        billedBy: json["billed_by"],
        billedTo: json["billed_to"] == null ? null : BilledTo.fromJson(json["billed_to"]),
        placedBy: json["placed_by"] == null ? null : PlacedBy.fromJson(json["placed_by"]),
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        pieces: json["pieces"],
        subtotal: json["subtotal"],
        gstRate: json["gst_rate"],
        gstAmount: json["gst_amount"],
        urgentSurcharge: json["urgent_surcharge"],
        cartageCharge: json["cartage_charge"],
        isCartageFree: json["is_cartage_free"],
        totalAmount: json["total_amount"],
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
        name: json["name"],
        owner: json["owner"],
        customerCode: json["customer_code"],
        phone: json["phone"],
        gstNo: json["gst_no"],
        address: json["address"],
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
    int? add;
    String? unit;
    double? quantity;
    int? pieces;
    int? rate;
    int? amount;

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
        productId: json["product_id"],
        product: json["product"],
        productCode: json["product_code"],
        lensType: json["lens_type"],
        index: json["index"]?.toDouble(),
        coating: json["coating"],
        brandImage: json["brand_image"],
        power: json["power"],
        sph: json["sph"]?.toDouble(),
        cyl: json["cyl"]?.toDouble(),
        axis: json["axis"],
        add: json["add"],
        unit: json["unit"],
        quantity: json["quantity"]?.toDouble(),
        pieces: json["pieces"],
        rate: json["rate"],
        amount: json["amount"],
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
        id: json["_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
    };
}

class Summary {
    int? count;
    int? subtotal;
    int? gstAmount;
    int? totalAmount;

    Summary({
        this.count,
        this.subtotal,
        this.gstAmount,
        this.totalAmount,
    });

    factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        count: json["count"],
        subtotal: json["subtotal"],
        gstAmount: json["gst_amount"],
        totalAmount: json["total_amount"],
    );

    Map<String, dynamic> toJson() => {
        "count": count,
        "subtotal": subtotal,
        "gst_amount": gstAmount,
        "total_amount": totalAmount,
    };
}
