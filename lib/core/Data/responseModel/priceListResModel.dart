import 'dart:convert';

PriceListResModel priceListResModelFromJson(String str) =>
    PriceListResModel.fromJson(json.decode(str));

String priceListResModelToJson(PriceListResModel data) =>
    json.encode(data.toJson());

class PriceListResModel {
  String? message;
  int? code;
  bool? error;
  PriceListData? data;

  PriceListResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory PriceListResModel.fromJson(Map<String, dynamic> json) =>
      PriceListResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
        data: json["data"] == null ? null : PriceListData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class PriceListData {
  List<PriceListFacet>? brands;
  List<PriceListFacet>? lensTypes;
  List<PriceListItem>? list;
  int? total;
  int? page;
  int? limit;
  int? totalPages;
  int? onRequestCount;

  PriceListData({
    this.brands,
    this.lensTypes,
    this.list,
    this.total,
    this.page,
    this.limit,
    this.totalPages,
    this.onRequestCount,
  });

  factory PriceListData.fromJson(Map<String, dynamic> json) => PriceListData(
        brands: json["brands"] == null
            ? null
            : List<PriceListFacet>.from(
                json["brands"]!.map((x) => PriceListFacet.fromJson(x))),
        lensTypes: json["lens_types"] == null
            ? null
            : List<PriceListFacet>.from(
                json["lens_types"]!.map((x) => PriceListFacet.fromJson(x))),
        list: json["list"] == null
            ? null
            : List<PriceListItem>.from(
                json["list"]!.map((x) => PriceListItem.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        onRequestCount: json["on_request_count"],
      );

  Map<String, dynamic> toJson() => {
        "brands": brands == null
            ? null
            : List<dynamic>.from(brands!.map((x) => x.toJson())),
        "lens_types": lensTypes == null
            ? null
            : List<dynamic>.from(lensTypes!.map((x) => x.toJson())),
        "list": list == null
            ? null
            : List<dynamic>.from(list!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "on_request_count": onRequestCount,
      };
}

class PriceListFacet {
  String? name;
  int? count;

  PriceListFacet({this.name, this.count});

  factory PriceListFacet.fromJson(Map<String, dynamic> json) => PriceListFacet(
        name: json["name"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "count": count,
      };
}

class PriceListItem {
  String? productId;
  String? product;
  String? brand;
  String? brandImage;
  String? lensType;
  double? index;
  String? coating;
  String? range;
  String? productCode;
  int? diameter;
  double? pricePerPair;
  double? pricePerPiece;
  bool? priceOnRequest;
  bool? specialPrice;

  PriceListItem({
    this.productId,
    this.product,
    this.brand,
    this.brandImage,
    this.lensType,
    this.index,
    this.coating,
    this.range,
    this.productCode,
    this.diameter,
    this.pricePerPair,
    this.pricePerPiece,
    this.priceOnRequest,
    this.specialPrice,
  });

  factory PriceListItem.fromJson(Map<String, dynamic> json) => PriceListItem(
        productId: json["product_id"],
        product: json["product"],
        brand: json["brand"],
        brandImage: json["brand_image"],
        lensType: json["lens_type"],
        index: (json["index"] as num?)?.toDouble(),
        coating: json["coating"],
        range: json["range"],
        productCode: json["product_code"],
        diameter: (json["diameter"] as num?)?.toInt(),
        pricePerPair: (json["price_per_pair"] as num?)?.toDouble(),
        pricePerPiece: (json["price_per_piece"] as num?)?.toDouble(),
        priceOnRequest: json["price_on_request"],
        specialPrice: json["special_price"],
      );

  Map<String, dynamic> toJson() => {
        "product_id": productId,
        "product": product,
        "brand": brand,
        "brand_image": brandImage,
        "lens_type": lensType,
        "index": index,
        "coating": coating,
        "range": range,
        "product_code": productCode,
        "diameter": diameter,
        "price_per_pair": pricePerPair,
        "price_per_piece": pricePerPiece,
        "price_on_request": priceOnRequest,
        "special_price": specialPrice,
      };
}
