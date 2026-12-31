// // To parse this JSON data, do
// //
// //     final addToCartListResModel = addToCartListResModelFromJson(jsonString);

// import 'dart:convert';

// AddToCartListResModel addToCartListResModelFromJson(String str) => AddToCartListResModel.fromJson(json.decode(str));

// String addToCartListResModelToJson(AddToCartListResModel data) => json.encode(data.toJson());

// class AddToCartListResModel {
//   final String message;
//   final int code;
//   final bool error;
//   final Data data;

//   AddToCartListResModel({
//     required this.message,
//     required this.code,
//     required this.error,
//     required this.data,
//   });

//   factory AddToCartListResModel.fromJson(Map<String, dynamic> json) => AddToCartListResModel(
//         message: json["message"],
//         code: json["code"],
//         error: json["error"],
//         data: Data.fromJson(json["data"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "message": message,
//         "code": code,
//         "error": error,
//         "data": data.toJson(),
//       };
// }

// class Data {
//   final String orderType;
//   final OrderTypeCounts orderTypeCounts;
//   final List<Item> items;
//   final BillingSummary billingSummary;
//   final String activeFilter;
//   final bool isConsolidated;
//   final List<ByPerson> byPerson;

//   Data({
//     required this.orderType,
//     required this.orderTypeCounts,
//     required this.items,
//     required this.billingSummary,
//     required this.activeFilter,
//     required this.isConsolidated,
//     required this.byPerson,
//   });

//   factory Data.fromJson(Map<String, dynamic> json) => Data(
//         orderType: json["order_type"],
//         orderTypeCounts: OrderTypeCounts.fromJson(json["order_type_counts"]),
//         items: List<Item>.from(json["items"].map((x) => Item.fromJson(x))),
//         billingSummary: BillingSummary.fromJson(json["billing_summary"]),
//         activeFilter: json["active_filter"],
//         isConsolidated: json["is_consolidated"],
//         byPerson: List<ByPerson>.from(json["by_person"].map((x) => ByPerson.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "order_type": orderType,
//         "order_type_counts": orderTypeCounts.toJson(),
//         "items": List<dynamic>.from(items.map((x) => x.toJson())),
//         "billing_summary": billingSummary.toJson(),
//         "active_filter": activeFilter,
//         "is_consolidated": isConsolidated,
//         "by_person": List<dynamic>.from(byPerson.map((x) => x.toJson())),
//       };
// }

// class BillingSummary {
//   final int totalItems;
//   final int totalQuantity;
//   final int totalPieces;
//   final int powerCharge;
//   final List<dynamic> differentPower;
//   final int subtotal;
//   final int gstRate;
//   final num gstAmount;
//   final String orderType;
//   final bool isUrgent;
//   final bool isUrgentDeliveryEnabled;
//   final int urgentDeliveryCharge;
//   final int bulkCartageCharge;
//   final int appliedUrgentSurcharge;
//   final int appliedCartageCharge;
//   final num totalAmount;
//   final int totalNormal;
//   final int totalIfUrgent;
//   final int totalParcelNormal;
//   final int totalParcelUrgent;
//   final int totalStockNormal;
//   final int totalStockUrgent;

//   BillingSummary({
//     required this.totalItems,
//     required this.totalQuantity,
//     required this.totalPieces,
//     required this.powerCharge,
//     required this.differentPower,
//     required this.subtotal,
//     required this.gstRate,
//     required this.gstAmount,
//     required this.orderType,
//     required this.isUrgent,
//     required this.isUrgentDeliveryEnabled,
//     required this.urgentDeliveryCharge,
//     required this.bulkCartageCharge,
//     required this.appliedUrgentSurcharge,
//     required this.appliedCartageCharge,
//     required this.totalAmount,
//     required this.totalNormal,
//     required this.totalIfUrgent,
//     required this.totalParcelNormal,
//     required this.totalParcelUrgent,
//     required this.totalStockNormal,
//     required this.totalStockUrgent,
//   });

//   factory BillingSummary.fromJson(Map<String, dynamic> json) => BillingSummary(
//         totalItems: json["total_items"],
//         totalQuantity: json["total_quantity"],
//         totalPieces: json["total_pieces"],
//         powerCharge: json["power_charge"],
//         differentPower: List<dynamic>.from(json["different_power"].map((x) => x)),
//         subtotal: json["subtotal"],
//         gstRate: json["gst_rate"],
//         gstAmount: json["gst_amount"],
//         orderType: json["order_type"],
//         isUrgent: json["is_urgent"],
//         isUrgentDeliveryEnabled: json["is_urgent_delivery_enabled"],
//         urgentDeliveryCharge: json["urgent_delivery_charge"],
//         bulkCartageCharge: json["bulk_cartage_charge"],
//         appliedUrgentSurcharge: json["applied_urgent_surcharge"],
//         appliedCartageCharge: json["applied_cartage_charge"],
//         totalAmount: json["total_amount"],
//         totalNormal: json["total_normal"],
//         totalIfUrgent: json["total_if_urgent"],
//         totalParcelNormal: json["total_parcel_normal"],
//         totalParcelUrgent: json["total_parcel_urgent"],
//         totalStockNormal: json["total_stock_normal"],
//         totalStockUrgent: json["total_stock_urgent"],
//       );

//   Map<String, dynamic> toJson() => {
//         "total_items": totalItems,
//         "total_quantity": totalQuantity,
//         "total_pieces": totalPieces,
//         "power_charge": powerCharge,
//         "different_power": List<dynamic>.from(differentPower.map((x) => x)),
//         "subtotal": subtotal,
//         "gst_rate": gstRate,
//         "gst_amount": gstAmount,
//         "order_type": orderType,
//         "is_urgent": isUrgent,
//         "is_urgent_delivery_enabled": isUrgentDeliveryEnabled,
//         "urgent_delivery_charge": urgentDeliveryCharge,
//         "bulk_cartage_charge": bulkCartageCharge,
//         "applied_urgent_surcharge": appliedUrgentSurcharge,
//         "applied_cartage_charge": appliedCartageCharge,
//         "total_amount": totalAmount,
//         "total_normal": totalNormal,
//         "total_if_urgent": totalIfUrgent,
//         "total_parcel_normal": totalParcelNormal,
//         "total_parcel_urgent": totalParcelUrgent,
//         "total_stock_normal": totalStockNormal,
//         "total_stock_urgent": totalStockUrgent,
//       };
// }

// class ByPerson {
//   final String addedBy;
//   final String name;
//   final bool isSelf;
//   final bool isSubCustomer;
//   final int itemCount;
//   final int totalQuantity;
//   final int subtotal;

//   ByPerson({
//     required this.addedBy,
//     required this.name,
//     required this.isSelf,
//     required this.isSubCustomer,
//     required this.itemCount,
//     required this.totalQuantity,
//     required this.subtotal,
//   });

//   factory ByPerson.fromJson(Map<String, dynamic> json) => ByPerson(
//         addedBy: json["added_by"],
//         name: json["name"],
//         isSelf: json["is_self"],
//         isSubCustomer: json["is_sub_customer"],
//         itemCount: json["item_count"],
//         totalQuantity: json["total_quantity"],
//         subtotal: json["subtotal"],
//       );

//   Map<String, dynamic> toJson() => {
//         "added_by": addedBy,
//         "name": name,
//         "is_self": isSelf,
//         "is_sub_customer": isSubCustomer,
//         "item_count": itemCount,
//         "total_quantity": totalQuantity,
//         "subtotal": subtotal,
//       };
// }

// class Item {
//   final ProductId productId;
//   final double sph;
//   final double cyl;
//   final dynamic axis;
//   final dynamic add;
//   final int quantity;
//   final num unitPrice;
//   final bool isBackorder;
//   final dynamic eye;
//   final String orderType;
//   final String unit;
//   final AddedBy addedBy;
//   final String id;
//   final int pieces;
//   final String priceStatus;
//   final Stock stock;
//   final num lineTotal;
//   final String brandImage;
//   final String addedByName;
//   final bool isSelf;
//   final bool isSubCustomer;

//   Item({
//     required this.productId,
//     required this.sph,
//     required this.cyl,
//     required this.axis,
//     required this.add,
//     required this.quantity,
//     required this.unitPrice,
//     required this.isBackorder,
//     required this.eye,
//     required this.orderType,
//     required this.unit,
//     required this.addedBy,
//     required this.id,
//     required this.pieces,
//     required this.priceStatus,
//     required this.stock,
//     required this.lineTotal,
//     required this.brandImage,
//     required this.addedByName,
//     required this.isSelf,
//     required this.isSubCustomer,
//   });

//   factory Item.fromJson(Map<String, dynamic> json) => Item(
//         productId: ProductId.fromJson(json["product_id"]),
//         sph: json["sph"]?.toDouble(),
//         cyl: json["cyl"]?.toDouble(),
//         axis: (json.containsKey("axis") ? json["axis"] : throw FormatException('Missing required property')),
//         add: (json.containsKey("add") ? json["add"] : throw FormatException('Missing required property')),
//         quantity: json["quantity"],
//         unitPrice: json["unit_price"],
//         isBackorder: json["is_backorder"],
//         eye: (json.containsKey("eye") ? json["eye"] : throw FormatException('Missing required property')),
//         orderType: json["order_type"],
//         unit: json["unit"],
//         addedBy: AddedBy.fromJson(json["added_by"]),
//         id: json["_id"],
//         pieces: json["pieces"],
//         priceStatus: json["price_status"],
//         stock: Stock.fromJson(json["stock"]),
//         lineTotal: json["line_total"],
//         brandImage: json["brand_image"],
//         addedByName: json["added_by_name"],
//         isSelf: json["is_self"],
//         isSubCustomer: json["is_sub_customer"],
//       );

//   Map<String, dynamic> toJson() => {
//         "product_id": productId.toJson(),
//         "sph": sph,
//         "cyl": cyl,
//         "axis": axis,
//         "add": add,
//         "quantity": quantity,
//         "unit_price": unitPrice,
//         "is_backorder": isBackorder,
//         "eye": eye,
//         "order_type": orderType,
//         "unit": unit,
//         "added_by": addedBy.toJson(),
//         "_id": id,
//         "pieces": pieces,
//         "price_status": priceStatus,
//         "stock": stock.toJson(),
//         "line_total": lineTotal,
//         "brand_image": brandImage,
//         "added_by_name": addedByName,
//         "is_self": isSelf,
//         "is_sub_customer": isSubCustomer,
//       };
// }

// class AddedBy {
//   final String id;
//   final String name;
//   final String companyName;
//   final String phone;
//   final bool isSelf;
//   final bool isSubCustomer;

//   AddedBy({
//     required this.id,
//     required this.name,
//     required this.companyName,
//     required this.phone,
//     required this.isSelf,
//     required this.isSubCustomer,
//   });

//   factory AddedBy.fromJson(Map<String, dynamic> json) => AddedBy(
//         id: json["_id"],
//         name: json["name"],
//         companyName: json["company_name"],
//         phone: json["phone"],
//         isSelf: json["is_self"],
//         isSubCustomer: json["is_sub_customer"],
//       );

//   Map<String, dynamic> toJson() => {
//         "_id": id,
//         "name": name,
//         "company_name": companyName,
//         "phone": phone,
//         "is_self": isSelf,
//         "is_sub_customer": isSubCustomer,
//       };
// }

// class ProductId {
//   final String id;
//   final String brand;
//   final String brandImage;
//   final double index;
//   final String base;
//   final String coating;
//   final String lensType;
//   final int diameter;
//   final String productCode;

//   ProductId({
//     required this.id,
//     required this.brand,
//     required this.brandImage,
//     required this.index,
//     required this.base,
//     required this.coating,
//     required this.lensType,
//     required this.diameter,
//     required this.productCode,
//   });

//   factory ProductId.fromJson(Map<String, dynamic> json) => ProductId(
//         id: json["_id"],
//         brand: json["brand"],
//         brandImage: json["brand_image"],
//         index: json["index"]?.toDouble(),
//         base: json["base"],
//         coating: json["coating"],
//         lensType: json["lens_type"],
//         diameter: json["diameter"],
//         productCode: json["product_code"],
//       );

//   Map<String, dynamic> toJson() => {
//         "_id": id,
//         "brand": brand,
//         "brand_image": brandImage,
//         "index": index,
//         "base": base,
//         "coating": coating,
//         "lens_type": lensType,
//         "diameter": diameter,
//         "product_code": productCode,
//       };
// }

// class Stock {
//   final String status;
//   final List<dynamic> choices;

//   Stock({
//     required this.status,
//     required this.choices,
//   });

//   factory Stock.fromJson(Map<String, dynamic> json) => Stock(
//         status: json["status"],
//         choices: List<dynamic>.from(json["choices"].map((x) => x)),
//       );

//   Map<String, dynamic> toJson() => {
//         "status": status,
//         "choices": List<dynamic>.from(choices.map((x) => x)),
//       };
// }

// class OrderTypeCounts {
//   final Bulk parcel;
//   final Bulk bulk;
//   final Bulk standard;

//   OrderTypeCounts({
//     required this.parcel,
//     required this.bulk,
//     required this.standard,
//   });

//   factory OrderTypeCounts.fromJson(Map<String, dynamic> json) => OrderTypeCounts(
//         parcel: Bulk.fromJson(json["parcel"]),
//         bulk: Bulk.fromJson(json["bulk"]),
//         standard: Bulk.fromJson(json["standard"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "parcel": parcel.toJson(),
//         "bulk": bulk.toJson(),
//         "standard": standard.toJson(),
//       };
// }

// class Bulk {
//   final int itemCount;
//   final int totalQuantity;
//   final int totalPieces;
//   final int shortLines;

//   Bulk({
//     required this.itemCount,
//     required this.totalQuantity,
//     required this.totalPieces,
//     required this.shortLines,
//   });

//   factory Bulk.fromJson(Map<String, dynamic> json) => Bulk(
//         itemCount: json["item_count"],
//         totalQuantity: json["total_quantity"],
//         totalPieces: json["total_pieces"],
//         shortLines: json["short_lines"],
//       );

//   Map<String, dynamic> toJson() => {
//         "item_count": itemCount,
//         "total_quantity": totalQuantity,
//         "total_pieces": totalPieces,
//         "short_lines": shortLines,
//       };
// }

import 'dart:convert';

// -----------------------------------------------------------------------------
// JSON helpers
// -----------------------------------------------------------------------------

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  if (value is String && value.trim().isNotEmpty) {
    try {
      final decoded = json.decode(value);
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {}
  }
  return <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  if (value is String && value.trim().isNotEmpty) {
    try {
      final decoded = json.decode(value);
      if (decoded is List) return decoded;
    } catch (_) {}
  }
  return <dynamic>[];
}

String _asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  return fallback;
}

num _asNum(dynamic value, {num fallback = 0}) {
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value.trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final text = value.trim();
    final parsedInt = int.tryParse(text);
    if (parsedInt != null) return parsedInt;
    final parsedNum = num.tryParse(text);
    if (parsedNum != null) return parsedNum.toInt();
  }
  return fallback;
}

double _asDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value.trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    switch (value.trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
      case 'y':
        return true;
      case 'false':
      case '0':
      case 'no':
      case 'n':
      case '':
        return false;
    }
  }
  return fallback;
}

List<dynamic> _asDynamicList(dynamic value) => _asList(value);

// -----------------------------------------------------------------------------
// Root response
// -----------------------------------------------------------------------------

AddToCartListResModel addToCartListResModelFromJson(String str) {
  return AddToCartListResModel.fromJson(_asMap(json.decode(str)));
}

String addToCartListResModelToJson(AddToCartListResModel data) {
  return json.encode(data.toJson());
}

class AddToCartListResModel {
  final String message;
  final int code;
  final bool error;
  final Data data;

  AddToCartListResModel({
    required this.message,
    required this.code,
    required this.error,
    required this.data,
  });

  factory AddToCartListResModel.fromJson(Map<String, dynamic> json) {
    return AddToCartListResModel(
      message: _asString(json['message']),
      code: _asInt(json['code']),
      error: _asBool(json['error']),
      data: Data.fromJson(_asMap(json['data'])),
    );
  }

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data.toJson(),
      };
}

// -----------------------------------------------------------------------------
// Data
// -----------------------------------------------------------------------------

class Data {
  final String orderType;
  final OrderTypeCounts orderTypeCounts;
  final List<Item> items;
  final BillingSummary billingSummary;
  final String activeFilter;
  final bool isConsolidated;
  final List<ByPerson> byPerson;

  Data({
    required this.orderType,
    required this.orderTypeCounts,
    required this.items,
    required this.billingSummary,
    required this.activeFilter,
    required this.isConsolidated,
    required this.byPerson,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        orderType: _asString(json['order_type']),
        orderTypeCounts: OrderTypeCounts.fromJson(_asMap(json['order_type_counts'])),
        items: _asList(json['items']).map((e) => Item.fromJson(_asMap(e))).toList(),
        billingSummary: BillingSummary.fromJson(_asMap(json['billing_summary'])),
        activeFilter: _asString(json['active_filter']),
        isConsolidated: _asBool(json['is_consolidated']),
        byPerson: _asList(json['by_person']).map((e) => ByPerson.fromJson(_asMap(e))).toList(),
      );

  Map<String, dynamic> toJson() => {
        'order_type': orderType,
        'order_type_counts': orderTypeCounts.toJson(),
        'items': items.map((e) => e.toJson()).toList(),
        'billing_summary': billingSummary.toJson(),
        'active_filter': activeFilter,
        'is_consolidated': isConsolidated,
        'by_person': byPerson.map((e) => e.toJson()).toList(),
      };
}

// -----------------------------------------------------------------------------
// Billing summary
// -----------------------------------------------------------------------------

class BillingSummary {
  final int totalItems;
  final int totalQuantity;
  final int totalPieces;
  final num powerCharge;
  final List<dynamic> differentPower;
  final num subtotal;
  final num gstRate;
  final num gstAmount;
  final String orderType;
  final bool isUrgent;
  final bool isUrgentDeliveryEnabled;
  final num urgentDeliveryCharge;
  final num bulkCartageCharge;
  final num appliedUrgentSurcharge;
  final num appliedCartageCharge;
  final num totalAmount;
  final num totalNormal;
  final num totalIfUrgent;
  final num totalParcelNormal;
  final num totalParcelUrgent;
  final num totalStockNormal;
  final num totalStockUrgent;

  BillingSummary({
    required this.totalItems,
    required this.totalQuantity,
    required this.totalPieces,
    required this.powerCharge,
    required this.differentPower,
    required this.subtotal,
    required this.gstRate,
    required this.gstAmount,
    required this.orderType,
    required this.isUrgent,
    required this.isUrgentDeliveryEnabled,
    required this.urgentDeliveryCharge,
    required this.bulkCartageCharge,
    required this.appliedUrgentSurcharge,
    required this.appliedCartageCharge,
    required this.totalAmount,
    required this.totalNormal,
    required this.totalIfUrgent,
    required this.totalParcelNormal,
    required this.totalParcelUrgent,
    required this.totalStockNormal,
    required this.totalStockUrgent,
  });

  factory BillingSummary.fromJson(Map<String, dynamic> json) => BillingSummary(
        totalItems: _asInt(json['total_items']),
        totalQuantity: _asInt(json['total_quantity']),
        totalPieces: _asInt(json['total_pieces']),
        powerCharge: _asNum(json['power_charge']),
        differentPower: _asDynamicList(json['different_power']),
        subtotal: _asNum(json['subtotal']),
        gstRate: _asNum(json['gst_rate']),
        gstAmount: _asNum(json['gst_amount']),
        orderType: _asString(json['order_type']),
        isUrgent: _asBool(json['is_urgent']),
        isUrgentDeliveryEnabled: _asBool(json['is_urgent_delivery_enabled']),
        urgentDeliveryCharge: _asNum(json['urgent_delivery_charge']),
        bulkCartageCharge: _asNum(json['bulk_cartage_charge']),
        appliedUrgentSurcharge: _asNum(json['applied_urgent_surcharge']),
        appliedCartageCharge: _asNum(json['applied_cartage_charge']),
        totalAmount: _asNum(json['total_amount']),
        totalNormal: _asNum(json['total_normal']),
        totalIfUrgent: _asNum(json['total_if_urgent']),
        totalParcelNormal: _asNum(json['total_parcel_normal']),
        totalParcelUrgent: _asNum(json['total_parcel_urgent']),
        totalStockNormal: _asNum(json['total_stock_normal']),
        totalStockUrgent: _asNum(json['total_stock_urgent']),
      );

  Map<String, dynamic> toJson() => {
        'total_items': totalItems,
        'total_quantity': totalQuantity,
        'total_pieces': totalPieces,
        'power_charge': powerCharge,
        'different_power': differentPower,
        'subtotal': subtotal,
        'gst_rate': gstRate,
        'gst_amount': gstAmount,
        'order_type': orderType,
        'is_urgent': isUrgent,
        'is_urgent_delivery_enabled': isUrgentDeliveryEnabled,
        'urgent_delivery_charge': urgentDeliveryCharge,
        'bulk_cartage_charge': bulkCartageCharge,
        'applied_urgent_surcharge': appliedUrgentSurcharge,
        'applied_cartage_charge': appliedCartageCharge,
        'total_amount': totalAmount,
        'total_normal': totalNormal,
        'total_if_urgent': totalIfUrgent,
        'total_parcel_normal': totalParcelNormal,
        'total_parcel_urgent': totalParcelUrgent,
        'total_stock_normal': totalStockNormal,
        'total_stock_urgent': totalStockUrgent,
      };
}

// -----------------------------------------------------------------------------
// By person
// -----------------------------------------------------------------------------

class ByPerson {
  final String addedBy;
  final String name;
  final bool isSelf;
  final bool isSubCustomer;
  final int itemCount;
  final int totalQuantity;
  final num subtotal;

  ByPerson({
    required this.addedBy,
    required this.name,
    required this.isSelf,
    required this.isSubCustomer,
    required this.itemCount,
    required this.totalQuantity,
    required this.subtotal,
  });

  factory ByPerson.fromJson(Map<String, dynamic> json) => ByPerson(
        addedBy: _asString(json['added_by']),
        name: _asString(json['name']),
        isSelf: _asBool(json['is_self']),
        isSubCustomer: _asBool(json['is_sub_customer']),
        itemCount: _asInt(json['item_count']),
        totalQuantity: _asInt(json['total_quantity']),
        subtotal: _asNum(json['subtotal']),
      );

  Map<String, dynamic> toJson() => {
        'added_by': addedBy,
        'name': name,
        'is_self': isSelf,
        'is_sub_customer': isSubCustomer,
        'item_count': itemCount,
        'total_quantity': totalQuantity,
        'subtotal': subtotal,
      };
}

// -----------------------------------------------------------------------------
// Cart item
// -----------------------------------------------------------------------------

class Item {
  final ProductId productId;
  final double sph;
  final double cyl;
  final dynamic axis;
  final dynamic add;
  final num quantity; // half pairs too: 0.5, 1.5
  final num unitPrice;
  final bool isBackorder;
  final dynamic eye;
  final String orderType;
  final String unit;
  final AddedBy addedBy;
  final String id;
  final int pieces;
  final String priceStatus;
  final Stock stock;
  final num lineTotal;
  final String brandImage;
  final String addedByName;
  final bool isSelf;
  final bool isSubCustomer;

  Item({
    required this.productId,
    required this.sph,
    required this.cyl,
    required this.axis,
    required this.add,
    required this.quantity,
    required this.unitPrice,
    required this.isBackorder,
    required this.eye,
    required this.orderType,
    required this.unit,
    required this.addedBy,
    required this.id,
    required this.pieces,
    required this.priceStatus,
    required this.stock,
    required this.lineTotal,
    required this.brandImage,
    required this.addedByName,
    required this.isSelf,
    required this.isSubCustomer,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        productId: ProductId.fromJson(_asMap(json['product_id'])),
        sph: _asDouble(json['sph']),
        cyl: _asDouble(json['cyl']),
        axis: json['axis'],
        add: json['add'],
        quantity: _asNum(json['quantity']),
        unitPrice: _asNum(json['unit_price']),
        isBackorder: _asBool(json['is_backorder']),
        eye: json['eye'],
        orderType: _asString(json['order_type']),
        unit: _asString(json['unit']),
        addedBy: AddedBy.fromJson(_asMap(json['added_by'])),
        id: _asString(json['_id']),
        pieces: _asInt(json['pieces']),
        priceStatus: _asString(json['price_status']),
        stock: Stock.fromJson(_asMap(json['stock'])),
        lineTotal: _asNum(json['line_total']),
        brandImage: _asString(json['brand_image']),
        addedByName: _asString(json['added_by_name']),
        isSelf: _asBool(json['is_self']),
        isSubCustomer: _asBool(json['is_sub_customer']),
      );

  Map<String, dynamic> toJson() => {
        'product_id': productId.toJson(),
        'sph': sph,
        'cyl': cyl,
        'axis': axis,
        'add': add,
        'quantity': quantity,
        'unit_price': unitPrice,
        'is_backorder': isBackorder,
        'eye': eye,
        'order_type': orderType,
        'unit': unit,
        'added_by': addedBy.toJson(),
        '_id': id,
        'pieces': pieces,
        'price_status': priceStatus,
        'stock': stock.toJson(),
        'line_total': lineTotal,
        'brand_image': brandImage,
        'added_by_name': addedByName,
        'is_self': isSelf,
        'is_sub_customer': isSubCustomer,
      };
}

// -----------------------------------------------------------------------------
// Added by
// -----------------------------------------------------------------------------

class AddedBy {
  final String id;
  final String name;
  final String companyName;
  final String phone;
  final bool isSelf;
  final bool isSubCustomer;

  AddedBy({
    required this.id,
    required this.name,
    required this.companyName,
    required this.phone,
    required this.isSelf,
    required this.isSubCustomer,
  });

  factory AddedBy.fromJson(Map<String, dynamic> json) => AddedBy(
        id: _asString(json['_id']),
        name: _asString(json['name']),
        companyName: _asString(json['company_name']),
        phone: _asString(json['phone']),
        isSelf: _asBool(json['is_self']),
        isSubCustomer: _asBool(json['is_sub_customer']),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'company_name': companyName,
        'phone': phone,
        'is_self': isSelf,
        'is_sub_customer': isSubCustomer,
      };
}

// -----------------------------------------------------------------------------
// Product
// -----------------------------------------------------------------------------

class ProductId {
  final String id;
  final String brand;
  final String brandImage;
  final double index;
  final String base;
  final String coating;
  final String lensType;
  final num diameter;
  final String productCode;

  ProductId({
    required this.id,
    required this.brand,
    required this.brandImage,
    required this.index,
    required this.base,
    required this.coating,
    required this.lensType,
    required this.diameter,
    required this.productCode,
  });

  factory ProductId.fromJson(Map<String, dynamic> json) => ProductId(
        id: _asString(json['_id']),
        brand: _asString(json['brand']),
        brandImage: _asString(json['brand_image']),
        index: _asDouble(json['index']),
        base: _asString(json['base']),
        coating: _asString(json['coating']),
        lensType: _asString(json['lens_type']),
        diameter: _asNum(json['diameter']),
        productCode: _asString(json['product_code']),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'brand': brand,
        'brand_image': brandImage,
        'index': index,
        'base': base,
        'coating': coating,
        'lens_type': lensType,
        'diameter': diameter,
        'product_code': productCode,
      };
}

// -----------------------------------------------------------------------------
// Stock
// -----------------------------------------------------------------------------

class Stock {
  final String status;
  final List<dynamic> choices;

  Stock({
    required this.status,
    required this.choices,
  });

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
        status: _asString(json['status']),
        choices: _asDynamicList(json['choices']),
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'choices': choices,
      };
}

// -----------------------------------------------------------------------------
// Order type counts
// -----------------------------------------------------------------------------

class OrderTypeCounts {
  final Bulk parcel;
  final Bulk bulk;
  final Bulk standard;

  OrderTypeCounts({
    required this.parcel,
    required this.bulk,
    required this.standard,
  });

  factory OrderTypeCounts.fromJson(Map<String, dynamic> json) => OrderTypeCounts(
        parcel: Bulk.fromJson(_asMap(json['parcel'])),
        bulk: Bulk.fromJson(_asMap(json['bulk'])),
        standard: Bulk.fromJson(_asMap(json['standard'])),
      );

  Map<String, dynamic> toJson() => {
        'parcel': parcel.toJson(),
        'bulk': bulk.toJson(),
        'standard': standard.toJson(),
      };
}

// -----------------------------------------------------------------------------
// Bulk counts
// -----------------------------------------------------------------------------

class Bulk {
  final int itemCount;
  final int totalQuantity;
  final int totalPieces;
  final int shortLines;

  Bulk({
    required this.itemCount,
    required this.totalQuantity,
    required this.totalPieces,
    required this.shortLines,
  });

  factory Bulk.fromJson(Map<String, dynamic> json) => Bulk(
        itemCount: _asInt(json['item_count']),
        totalQuantity: _asInt(json['total_quantity']),
        totalPieces: _asInt(json['total_pieces']),
        shortLines: _asInt(json['short_lines']),
      );

  Map<String, dynamic> toJson() => {
        'item_count': itemCount,
        'total_quantity': totalQuantity,
        'total_pieces': totalPieces,
        'short_lines': shortLines,
      };
}
