// To parse this JSON data, do
//
//     final wishlistFetchedResModel = wishlistFetchedResModelFromJson(jsonString);

import 'dart:convert';

WishlistFetchedResModel wishlistFetchedResModelFromJson(String str) => WishlistFetchedResModel.fromJson(json.decode(str));

String wishlistFetchedResModelToJson(WishlistFetchedResModel data) => json.encode(data.toJson());

class WishlistFetchedResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    WishlistFetchedResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory WishlistFetchedResModel.fromJson(Map<String, dynamic> json) => WishlistFetchedResModel(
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
    int? count;
    List<Product>? products;

    Data({
        this.count,
        this.products,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        count: json["count"],
        products: json["products"] == null ? [] : List<Product>.from(json["products"]!.map((x) => Product.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "count": count,
        "products": products == null ? [] : List<dynamic>.from(products!.map((x) => x.toJson())),
    };
}

class Product {
    String? id;
    String? brand;
    String? brandImage;
    double? index;
    String? base;
    String? coating;
    String? lensType;
    int? diameter;
    String? productCode;
    String? valueTier;
    double? minSph;
    double? maxSph;
    double? minCyl;
    double? maxCyl;
    bool? isActive;
    String? stockGrade;
    bool? isNegotiated;
    bool? priceOnRequest;
    bool? cityExclusive;
    num? customerPrice;
    num? pricePerPair;
    bool? available;
    String? brandName;
    bool? isWishlisted;

    Product({
        this.id,
        this.brand,
        this.brandImage,
        this.index,
        this.base,
        this.coating,
        this.lensType,
        this.diameter,
        this.productCode,
        this.valueTier,
        this.minSph,
        this.maxSph,
        this.minCyl,
        this.maxCyl,
        this.isActive,
        this.stockGrade,
        this.isNegotiated,
        this.priceOnRequest,
        this.cityExclusive,
        this.customerPrice,
        this.pricePerPair,
        this.available,
        this.brandName,
        this.isWishlisted,
    });

    factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json["_id"],
        brand: json["brand"],
        brandImage: json["brand_image"],
        index: json["index"]?.toDouble(),
        base: json["base"],
        coating: json["coating"],
        lensType: json["lens_type"],
        diameter: (json["diameter"] as num?)?.toInt(),
        productCode: json["product_code"],
        valueTier: json["value_tier"],
        minSph: json["min_sph"]?.toDouble(),
        maxSph: json["max_sph"]?.toDouble(),
        minCyl: json["min_cyl"]?.toDouble(),
        maxCyl: json["max_cyl"]?.toDouble(),
        isActive: json["is_active"],
        stockGrade: json["stock_grade"],
        isNegotiated: json["is_negotiated"],
        priceOnRequest: json["price_on_request"],
        cityExclusive: json["city_exclusive"],
        customerPrice: json["customer_price"] as num?,
        pricePerPair: json["price_per_pair"] as num?,
        available: json["available"],
        brandName: json["brand_name"],
        isWishlisted: json["is_wishlisted"],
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
        "value_tier": valueTier,
        "min_sph": minSph,
        "max_sph": maxSph,
        "min_cyl": minCyl,
        "max_cyl": maxCyl,
        "is_active": isActive,
        "stock_grade": stockGrade,
        "is_negotiated": isNegotiated,
        "price_on_request": priceOnRequest,
        "city_exclusive": cityExclusive,
        "customer_price": customerPrice,
        "price_per_pair": pricePerPair,
        "available": available,
        "brand_name": brandName,
        "is_wishlisted": isWishlisted,
    };
}
