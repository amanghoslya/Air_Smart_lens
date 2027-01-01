// // Response of POST /customer/search/power and POST /customer/order/add-to-cart.
// //
// //     final searchPowerResModel = searchPowerResModelFromJson(jsonString);
// //
// // Fields are plain strings and numbers (no enums): brands, coatings, product
// // names and powers depend on what is in stock, so any value has to parse.

// import 'dart:convert';

// SearchPowerResModel searchPowerResModelFromJson(String str) => SearchPowerResModel.fromJson(json.decode(str));

// String searchPowerResModelToJson(SearchPowerResModel data) => json.encode(data.toJson());

// String? _str(dynamic v) => v == null ? null : (v is String ? v : v.toString());
// num? _num(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);
// int? _int(dynamic v) => _num(v)?.toInt();
// bool? _bool(dynamic v) => v is bool ? v : null;
// List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
//     v is List ? [for (final x in v) if (x is Map<String, dynamic>) f(x)] : <T>[];

// class SearchPowerResModel {
//   String? message;
//   int? code;
//   bool? error;
//   SearchPowerData? data;

//   SearchPowerResModel({this.message, this.code, this.error, this.data});

//   factory SearchPowerResModel.fromJson(Map<String, dynamic> json) => SearchPowerResModel(
//         message: _str(json["message"]),
//         code: _int(json["code"]),
//         error: _bool(json["error"]),
//         data: json["data"] is Map<String, dynamic> ? SearchPowerData.fromJson(json["data"]) : null,
//       );

//   Map<String, dynamic> toJson() => {
//         "message": message,
//         "code": code,
//         "error": error,
//         "data": data?.toJson(),
//       };
// }

// class SearchPowerData {
//   String? dataRangeCode;
//   String? rangeCode;
//   int? totalMatches;
//   SearchPowerFacets? facets;
//   List<SearchPowerItem>? list;
//   List<SearchPowerMatch>? matches;

//   SearchPowerData({this.dataRangeCode, this.rangeCode, this.totalMatches, this.facets, this.list, this.matches});

//   factory SearchPowerData.fromJson(Map<String, dynamic> json) => SearchPowerData(
//         dataRangeCode: _str(json["range_code"]),
//         rangeCode: _str(json["rangeCode"]),
//         totalMatches: _int(json["total_matches"]),
//         facets: json["facets"] is Map<String, dynamic> ? SearchPowerFacets.fromJson(json["facets"]) : null,
//         list: _list(json["list"], SearchPowerItem.fromJson),
//         matches: _list(json["matches"], SearchPowerMatch.fromJson),
//       );

//   Map<String, dynamic> toJson() => {
//         "range_code": dataRangeCode,
//         "rangeCode": rangeCode,
//         "total_matches": totalMatches,
//         "facets": facets?.toJson(),
//         "list": [for (final x in list ?? const <SearchPowerItem>[]) x.toJson()],
//         "matches": [for (final x in matches ?? const <SearchPowerMatch>[]) x.toJson()],
//       };
// }

// class SearchPowerFacets {
//   List<SearchPowerIndex>? indices;
//   List<SearchPowerCoating>? coatings;
//   List<SearchPowerBrand>? brands;

//   SearchPowerFacets({this.indices, this.coatings, this.brands});

//   factory SearchPowerFacets.fromJson(Map<String, dynamic> json) => SearchPowerFacets(
//         indices: _list(json["indices"], SearchPowerIndex.fromJson),
//         coatings: _list(json["coatings"], SearchPowerCoating.fromJson),
//         brands: _list(json["brands"], SearchPowerBrand.fromJson),
//       );

//   Map<String, dynamic> toJson() => {
//         "indices": [for (final x in indices ?? const <SearchPowerIndex>[]) x.toJson()],
//         "coatings": [for (final x in coatings ?? const <SearchPowerCoating>[]) x.toJson()],
//         "brands": [for (final x in brands ?? const <SearchPowerBrand>[]) x.toJson()],
//       };
// }

// class SearchPowerBrand {
//   String? name;
//   int? count;

//   SearchPowerBrand({this.name, this.count});

//   factory SearchPowerBrand.fromJson(Map<String, dynamic> json) => SearchPowerBrand(
//         name: _str(json["name"]),
//         count: _int(json["count"]),
//       );

//   Map<String, dynamic> toJson() => {"name": name, "count": count};
// }

// class SearchPowerCoating {
//   String? name;
//   String? code;
//   String? color;
//   int? count;

//   SearchPowerCoating({this.name, this.code, this.color, this.count});

//   factory SearchPowerCoating.fromJson(Map<String, dynamic> json) => SearchPowerCoating(
//         name: _str(json["name"]),
//         code: _str(json["code"]),
//         color: _str(json["color"]),
//         count: _int(json["count"]),
//       );

//   Map<String, dynamic> toJson() => {"name": name, "code": code, "color": color, "count": count};
// }

// class SearchPowerIndex {
//   num? index;
//   String? label;
//   int? count;

//   SearchPowerIndex({this.index, this.label, this.count});

//   factory SearchPowerIndex.fromJson(Map<String, dynamic> json) => SearchPowerIndex(
//         index: _num(json["index"]),
//         label: _str(json["label"]),
//         count: _int(json["count"]),
//       );

//   Map<String, dynamic> toJson() => {"index": index, "label": label, "count": count};
// }

// /// One lens (product + range) that stocks the searched power.
// class SearchPowerItem {
//   String? id;
//   String? listId;
//   String? pid;
//   String? name;
//   String? productName;
//   String? brand;
//   String? brandImage;
//   String? productImage;
//   String? image;
//   num? index;
//   String? indexLabel;
//   String? coating;
//   String? coatingCode;
//   String? coatingColor;
//   String? lensType;
//   String? base;
//   num? diameter;
//   String? rangeLabel;
//   String? productCode;
//   num? customerPrice;
//   num? price;
//   bool? isNegotiated;
//   String? pricingTier;
//   num? stockQuantity;
//   String? stockStatus;
//   bool? isMto;
//   List<SearchPowerLine>? lines;

//   SearchPowerItem({
//     this.id,
//     this.listId,
//     this.pid,
//     this.name,
//     this.productName,
//     this.brand,
//     this.brandImage,
//     this.productImage,
//     this.image,
//     this.index,
//     this.indexLabel,
//     this.coating,
//     this.coatingCode,
//     this.coatingColor,
//     this.lensType,
//     this.base,
//     this.diameter,
//     this.rangeLabel,
//     this.productCode,
//     this.customerPrice,
//     this.price,
//     this.isNegotiated,
//     this.pricingTier,
//     this.stockQuantity,
//     this.stockStatus,
//     this.isMto,
//     this.lines,
//   });

//   factory SearchPowerItem.fromJson(Map<String, dynamic> json) => SearchPowerItem(
//         id: _str(json["_id"]),
//         listId: _str(json["id"]),
//         pid: _str(json["pid"]),
//         name: _str(json["name"]),
//         productName: _str(json["product_name"]),
//         brand: _str(json["brand"]),
//         brandImage: _str(json["brand_image"]),
//         productImage: _str(json["product_image"]),
//         image: _str(json["image"]),
//         index: _num(json["index"]),
//         indexLabel: _str(json["index_label"]),
//         coating: _str(json["coating"]),
//         coatingCode: _str(json["coating_code"]),
//         coatingColor: _str(json["coating_color"]),
//         lensType: _str(json["lens_type"]),
//         base: _str(json["base"]),
//         diameter: _num(json["diameter"]),
//         rangeLabel: _str(json["range_label"]),
//         productCode: _str(json["product_code"]),
//         customerPrice: _num(json["customer_price"]),
//         price: _num(json["price"]),
//         isNegotiated: _bool(json["is_negotiated"]),
//         pricingTier: _str(json["pricing_tier"]),
//         stockQuantity: _num(json["stock_quantity"]),
//         stockStatus: _str(json["stock_status"]),
//         isMto: _bool(json["is_mto"]),
//         lines: _list(json["lines"], SearchPowerLine.fromJson),
//       );

//   Map<String, dynamic> toJson() => {
//         "_id": id,
//         "id": listId,
//         "pid": pid,
//         "name": name,
//         "product_name": productName,
//         "brand": brand,
//         "brand_image": brandImage,
//         "product_image": productImage,
//         "image": image,
//         "index": index,
//         "index_label": indexLabel,
//         "coating": coating,
//         "coating_code": coatingCode,
//         "coating_color": coatingColor,
//         "lens_type": lensType,
//         "base": base,
//         "diameter": diameter,
//         "range_label": rangeLabel,
//         "product_code": productCode,
//         "customer_price": customerPrice,
//         "price": price,
//         "is_negotiated": isNegotiated,
//         "pricing_tier": pricingTier,
//         "stock_quantity": stockQuantity,
//         "stock_status": stockStatus,
//         "is_mto": isMto,
//         "lines": [for (final x in lines ?? const <SearchPowerLine>[]) x.toJson()],
//       };
// }

// class SearchPowerLine {
//   String? range;
//   num? dia;
//   num? listPrice;

//   SearchPowerLine({this.range, this.dia, this.listPrice});

//   factory SearchPowerLine.fromJson(Map<String, dynamic> json) => SearchPowerLine(
//         range: _str(json["range"]),
//         dia: _num(json["dia"]),
//         listPrice: _num(json["listPrice"]),
//       );

//   Map<String, dynamic> toJson() => {"range": range, "dia": dia, "listPrice": listPrice};
// }

// class SearchPowerMatch {
//   String? pid;
//   String? productId;
//   SearchPowerItem? product;
//   int? li;
//   int? liL;
//   SearchPowerEyePower? uR;
//   SearchPowerEyePower? uL;
//   bool? dR;
//   bool? dL;
//   bool? diff;
//   bool? mto;
//   num? price;
//   SearchPowerStock? stock;

//   SearchPowerMatch({
//     this.pid,
//     this.productId,
//     this.product,
//     this.li,
//     this.liL,
//     this.uR,
//     this.uL,
//     this.dR,
//     this.dL,
//     this.diff,
//     this.mto,
//     this.price,
//     this.stock,
//   });

//   factory SearchPowerMatch.fromJson(Map<String, dynamic> json) => SearchPowerMatch(
//         pid: _str(json["pid"]),
//         productId: _str(json["product_id"]),
//         product: json["product"] is Map<String, dynamic> ? SearchPowerItem.fromJson(json["product"]) : null,
//         li: _int(json["li"]),
//         liL: _int(json["liL"]),
//         uR: json["uR"] is Map<String, dynamic> ? SearchPowerEyePower.fromJson(json["uR"]) : null,
//         uL: json["uL"] is Map<String, dynamic> ? SearchPowerEyePower.fromJson(json["uL"]) : null,
//         dR: _bool(json["dR"]),
//         dL: _bool(json["dL"]),
//         diff: _bool(json["diff"]),
//         mto: _bool(json["mto"]),
//         price: _num(json["price"]),
//         stock: json["stock"] is Map<String, dynamic> ? SearchPowerStock.fromJson(json["stock"]) : null,
//       );

//   Map<String, dynamic> toJson() => {
//         "pid": pid,
//         "product_id": productId,
//         "product": product?.toJson(),
//         "li": li,
//         "liL": liL,
//         "uR": uR?.toJson(),
//         "uL": uL?.toJson(),
//         "dR": dR,
//         "dL": dL,
//         "diff": diff,
//         "mto": mto,
//         "price": price,
//         "stock": stock?.toJson(),
//       };
// }

// class SearchPowerStock {
//   String? status;
//   num? totalQuantity;

//   SearchPowerStock({this.status, this.totalQuantity});

//   factory SearchPowerStock.fromJson(Map<String, dynamic> json) => SearchPowerStock(
//         status: _str(json["status"]),
//         totalQuantity: _num(json["total_quantity"]),
//       );

//   Map<String, dynamic> toJson() => {"status": status, "total_quantity": totalQuantity};
// }

// class SearchPowerEyePower {
//   num? sph;
//   num? cyl;
//   num? axis;
//   num? add;

//   SearchPowerEyePower({this.sph, this.cyl, this.axis, this.add});

//   factory SearchPowerEyePower.fromJson(Map<String, dynamic> json) => SearchPowerEyePower(
//         sph: _num(json["sph"]),
//         cyl: _num(json["cyl"]),
//         axis: _num(json["axis"]),
//         add: _num(json["add"]),
//       );

//   Map<String, dynamic> toJson() => {"sph": sph, "cyl": cyl, "axis": axis, "add": add};
// }

// Response of POST /customer/search/power and POST /customer/order/add-to-cart.
//
//     final searchPowerResModel = searchPowerResModelFromJson(jsonString);
//
// Fields are plain strings and numbers (no enums): brands, coatings, product
// names and powers depend on what is in stock, so any value has to parse.

import 'dart:convert';

SearchPowerResModel searchPowerResModelFromJson(String str) => SearchPowerResModel.fromJson(json.decode(str));

String searchPowerResModelToJson(SearchPowerResModel data) => json.encode(data.toJson());

String? _str(dynamic v) => v == null ? null : (v is String ? v : v.toString());
num? _num(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);
int? _int(dynamic v) => _num(v)?.toInt();
bool? _bool(dynamic v) => v is bool ? v : null;
List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) => v is List
    ? [
        for (final x in v)
          if (x is Map<String, dynamic>) f(x)
      ]
    : <T>[];

class SearchPowerResModel {
  String? message;
  int? code;
  bool? error;
  SearchPowerData? data;

  SearchPowerResModel({this.message, this.code, this.error, this.data});

  factory SearchPowerResModel.fromJson(Map<String, dynamic> json) => SearchPowerResModel(
        message: _str(json["message"]),
        code: _int(json["code"]),
        error: _bool(json["error"]),
        data: json["data"] is Map<String, dynamic> ? SearchPowerData.fromJson(json["data"]) : null,
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class SearchPowerData {
  String? dataRangeCode;
  String? rangeCode;
  int? totalMatches;
  SearchPowerFacets? facets;
  List<SearchPowerItem>? list;

  /// One entry per lens; read from `list` when the server sends no `matches`.
  List<SearchPowerMatch>? matches;

  SearchPowerData({this.dataRangeCode, this.rangeCode, this.totalMatches, this.facets, this.list, this.matches});

  factory SearchPowerData.fromJson(Map<String, dynamic> json) => SearchPowerData(
        dataRangeCode: _str(json["range_code"]),
        rangeCode: _str(json["rangeCode"]),
        totalMatches: _int(json["total_matches"]),
        facets: json["facets"] is Map<String, dynamic> ? SearchPowerFacets.fromJson(json["facets"]) : null,
        list: _list(json["list"], SearchPowerItem.fromJson),
        matches: _list(json["matches"] is List ? json["matches"] : json["list"], SearchPowerMatch.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "range_code": dataRangeCode,
        "rangeCode": rangeCode,
        "total_matches": totalMatches,
        "facets": facets?.toJson(),
        "list": [for (final x in list ?? const <SearchPowerItem>[]) x.toJson()],
        "matches": [for (final x in matches ?? const <SearchPowerMatch>[]) x.toJson()],
      };
}

class SearchPowerFacets {
  List<SearchPowerIndex>? indices;
  List<SearchPowerCoating>? coatings;
  List<SearchPowerBrand>? brands;

  SearchPowerFacets({this.indices, this.coatings, this.brands});

  factory SearchPowerFacets.fromJson(Map<String, dynamic> json) => SearchPowerFacets(
        indices: _list(json["indices"], SearchPowerIndex.fromJson),
        coatings: _list(json["coatings"], SearchPowerCoating.fromJson),
        brands: _list(json["brands"], SearchPowerBrand.fromJson),
      );

  Map<String, dynamic> toJson() => {
        "indices": [for (final x in indices ?? const <SearchPowerIndex>[]) x.toJson()],
        "coatings": [for (final x in coatings ?? const <SearchPowerCoating>[]) x.toJson()],
        "brands": [for (final x in brands ?? const <SearchPowerBrand>[]) x.toJson()],
      };
}

class SearchPowerBrand {
  String? name;
  int? count;

  SearchPowerBrand({this.name, this.count});

  factory SearchPowerBrand.fromJson(Map<String, dynamic> json) => SearchPowerBrand(
        name: _str(json["name"]),
        count: _int(json["count"]),
      );

  Map<String, dynamic> toJson() => {"name": name, "count": count};
}

class SearchPowerCoating {
  String? name;
  String? code;
  String? color;
  int? count;

  SearchPowerCoating({this.name, this.code, this.color, this.count});

  factory SearchPowerCoating.fromJson(Map<String, dynamic> json) => SearchPowerCoating(
        name: _str(json["name"]),
        code: _str(json["code"]),
        color: _str(json["color"]),
        count: _int(json["count"]),
      );

  Map<String, dynamic> toJson() => {"name": name, "code": code, "color": color, "count": count};
}

class SearchPowerIndex {
  num? index;
  String? label;
  int? count;

  SearchPowerIndex({this.index, this.label, this.count});

  factory SearchPowerIndex.fromJson(Map<String, dynamic> json) => SearchPowerIndex(
        index: _num(json["index"]),
        label: _str(json["label"]),
        count: _int(json["count"]),
      );

  Map<String, dynamic> toJson() => {"index": index, "label": label, "count": count};
}

/// One lens (product + range) that stocks the searched power.
class SearchPowerItem {
  String? id;
  String? listId;
  String? pid;
  String? name;
  String? productName;
  String? brand;
  String? brandImage;
  String? productImage;
  String? image;
  num? index;
  String? indexLabel;
  String? coating;
  String? coatingCode;
  String? coatingColor;
  String? lensType;
  String? base;
  num? diameter;
  String? rangeLabel;
  String? productCode;
  num? customerPrice;
  num? price;
  bool? isNegotiated;
  String? pricingTier;
  num? stockQuantity;
  String? stockStatus;
  bool? isMto;
  List<SearchPowerLine>? lines;

  /// The lens's range, when the server sends it.
  num? minSph, maxSph, minCyl, maxCyl, minAdd, maxAdd, stepSph, stepCyl, axis;
  bool? sphereSmallerThanCylinder;
  num? pricePerPair;
  num? lowStockThreshold;
  String? lensNature;
  bool? isWishlisted;

  SearchPowerItem({
    this.id,
    this.listId,
    this.pid,
    this.name,
    this.productName,
    this.brand,
    this.brandImage,
    this.productImage,
    this.image,
    this.index,
    this.indexLabel,
    this.coating,
    this.coatingCode,
    this.coatingColor,
    this.lensType,
    this.base,
    this.diameter,
    this.rangeLabel,
    this.productCode,
    this.customerPrice,
    this.price,
    this.isNegotiated,
    this.pricingTier,
    this.stockQuantity,
    this.stockStatus,
    this.isMto,
    this.lines,
    this.minSph,
    this.maxSph,
    this.minCyl,
    this.maxCyl,
    this.minAdd,
    this.maxAdd,
    this.stepSph,
    this.stepCyl,
    this.axis,
    this.sphereSmallerThanCylinder,
    this.pricePerPair,
    this.lowStockThreshold,
    this.lensNature,
    this.isWishlisted,
  });

  factory SearchPowerItem.fromJson(Map<String, dynamic> json) => SearchPowerItem(
        id: _str(json["_id"]),
        listId: _str(json["id"]),
        pid: _str(json["pid"]),
        name: _str(json["name"]),
        productName: _str(json["product_name"]),
        brand: _str(json["brand"] is Map ? json["brand"]["name"] : json["brand"]),
        brandImage: _str(json["brand_image"]),
        productImage: _str(json["product_image"]),
        image: _str(json["image"]),
        index: _num(json["index"]),
        indexLabel: _str(json["index_label"]),
        coating: _str(json["coating"]),
        coatingCode: _str(json["coating_code"]),
        coatingColor: _str(json["coating_color"]),
        lensType: _str(json["lens_type"]),
        base: _str(json["base"]),
        diameter: _num(json["diameter"]),
        rangeLabel: _str(json["range_label"]),
        productCode: _str(json["product_code"]),
        customerPrice: _num(json["customer_price"]),
        price: _num(json["price"]),
        isNegotiated: _bool(json["is_negotiated"]),
        pricingTier: _str(json["pricing_tier"]),
        stockQuantity: _num(json["stock_quantity"]),
        stockStatus: _str(json["stock_status"]),
        isMto: _bool(json["is_mto"]),
        lines: _list(json["lines"], SearchPowerLine.fromJson),
        minSph: _num(json["min_sph"]),
        maxSph: _num(json["max_sph"]),
        minCyl: _num(json["min_cyl"]),
        maxCyl: _num(json["max_cyl"]),
        minAdd: _num(json["min_add"]),
        maxAdd: _num(json["max_add"]),
        stepSph: _num(json["step_sph"]),
        stepCyl: _num(json["step_cyl"]),
        axis: _num(json["axis"]),
        sphereSmallerThanCylinder: _bool(json["sphere_smaller_than_cylinder"]),
        pricePerPair: _num(json["price_per_pair"]),
        lowStockThreshold: _num(json["low_stock_threshold"]),
        lensNature: _str(json["lens_nature"]),
        isWishlisted: _bool(json["is_wishlisted"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "id": listId,
        "pid": pid,
        "name": name,
        "product_name": productName,
        "brand": brand,
        "brand_image": brandImage,
        "product_image": productImage,
        "image": image,
        "index": index,
        "index_label": indexLabel,
        "coating": coating,
        "coating_code": coatingCode,
        "coating_color": coatingColor,
        "lens_type": lensType,
        "base": base,
        "diameter": diameter,
        "range_label": rangeLabel,
        "product_code": productCode,
        "customer_price": customerPrice,
        "price": price,
        "is_negotiated": isNegotiated,
        "pricing_tier": pricingTier,
        "stock_quantity": stockQuantity,
        "stock_status": stockStatus,
        "is_mto": isMto,
        "lines": [for (final x in lines ?? const <SearchPowerLine>[]) x.toJson()],
      };
}

class SearchPowerLine {
  String? range;
  num? dia;
  num? listPrice;

  SearchPowerLine({this.range, this.dia, this.listPrice});

  factory SearchPowerLine.fromJson(Map<String, dynamic> json) => SearchPowerLine(
        range: _str(json["range"]),
        dia: _num(json["dia"]),
        listPrice: _num(json["listPrice"]),
      );

  Map<String, dynamic> toJson() => {"range": range, "dia": dia, "listPrice": listPrice};
}

class SearchPowerMatch {
  String? pid;
  String? productId;
  SearchPowerItem? product;
  int? li;
  int? liL;
  SearchPowerEyePower? uR;
  SearchPowerEyePower? uL;
  bool? dR;
  bool? dL;
  bool? diff;
  bool? mto;
  num? price;
  SearchPowerStock? stock;

  SearchPowerMatch({
    this.pid,
    this.productId,
    this.product,
    this.li,
    this.liL,
    this.uR,
    this.uL,
    this.dR,
    this.dL,
    this.diff,
    this.mto,
    this.price,
    this.stock,
  });

  factory SearchPowerMatch.fromJson(Map<String, dynamic> json) => SearchPowerMatch(
        pid: _str(json["pid"]),
        productId: _str(json["product_id"]),
        // the lens is in `product`, or its details stand in the match itself
        product: json["product"] is Map<String, dynamic>
            ? SearchPowerItem.fromJson(json["product"])
            : (json["_id"] != null || json["product_name"] != null || json["name"] != null)
                ? SearchPowerItem.fromJson(json)
                : null,
        li: _int(json["li"]),
        liL: _int(json["liL"]),
        uR: json["uR"] is Map<String, dynamic> ? SearchPowerEyePower.fromJson(json["uR"]) : null,
        uL: json["uL"] is Map<String, dynamic> ? SearchPowerEyePower.fromJson(json["uL"]) : null,
        dR: _bool(json["dR"]),
        dL: _bool(json["dL"]),
        diff: _bool(json["diff"]),
        mto: _bool(json["mto"]),
        price: _num(json["price"]),
        stock: json["stock"] is Map<String, dynamic> ? SearchPowerStock.fromJson(json["stock"]) : null,
      );

  Map<String, dynamic> toJson() => {
        "pid": pid,
        "product_id": productId,
        "product": product?.toJson(),
        "li": li,
        "liL": liL,
        "uR": uR?.toJson(),
        "uL": uL?.toJson(),
        "dR": dR,
        "dL": dL,
        "diff": diff,
        "mto": mto,
        "price": price,
        "stock": stock?.toJson(),
      };
}

class SearchPowerStock {
  String? status;
  num? totalQuantity;

  SearchPowerStock({this.status, this.totalQuantity});

  factory SearchPowerStock.fromJson(Map<String, dynamic> json) => SearchPowerStock(
        status: _str(json["status"]),
        totalQuantity: _num(json["total_quantity"]),
      );

  Map<String, dynamic> toJson() => {"status": status, "total_quantity": totalQuantity};
}

class SearchPowerEyePower {
  num? sph;
  num? cyl;
  num? axis;
  num? add;

  SearchPowerEyePower({this.sph, this.cyl, this.axis, this.add});

  factory SearchPowerEyePower.fromJson(Map<String, dynamic> json) => SearchPowerEyePower(
        sph: _num(json["sph"]),
        cyl: _num(json["cyl"]),
        axis: _num(json["axis"]),
        add: _num(json["add"]),
      );

  Map<String, dynamic> toJson() => {"sph": sph, "cyl": cyl, "axis": axis, "add": add};
}
