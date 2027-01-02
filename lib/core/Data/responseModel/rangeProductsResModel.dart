import 'dart:convert';

RangeProductsResModel rangeProductsResModelFromJson(String str) =>
    RangeProductsResModel.fromJson(json.decode(str));

String rangeProductsResModelToJson(RangeProductsResModel data) =>
    json.encode(data.toJson());

class RangeProductsResModel {
  String? message;
  int? code;
  bool? error;
  RangeProductsData? data;

  RangeProductsResModel({this.message, this.code, this.error, this.data});

  factory RangeProductsResModel.fromJson(Map<String, dynamic> json) =>
      RangeProductsResModel(
        message: json['message']?.toString(),
        code: json['code'] is num ? (json['code'] as num).toInt() : null,
        error: json['error'] is bool ? json['error'] : null,
        data: json['data'] == null
            ? null
            : RangeProductsData.fromJson(json['data']),
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class RangeProductsData {
  String? rangeCode;
  String? rangeRead;
  String? rangeGroup;
  String? lensType;
  int? totalProducts;
  List<RangeBrandGroup>? brands;
  List<RangeProductItem>? products;

  RangeProductsData({
    this.rangeCode,
    this.rangeRead,
    this.rangeGroup,
    this.lensType,
    this.totalProducts,
    this.brands,
    this.products,
  });

  factory RangeProductsData.fromJson(Map<String, dynamic> json) =>
      RangeProductsData(
        rangeCode: json['range_code']?.toString(),
        rangeRead: json['range_read']?.toString(),
        rangeGroup: json['range_group']?.toString(),
        lensType: json['lens_type']?.toString(),
        totalProducts: json['total_products'] is num
            ? (json['total_products'] as num).toInt()
            : null,
        brands: json['brands'] == null
            ? []
            : List<RangeBrandGroup>.from(
                (json['brands'] as List).map((x) => RangeBrandGroup.fromJson(x))),
        products: json['products'] == null
            ? []
            : List<RangeProductItem>.from(
                (json['products'] as List).map((x) => RangeProductItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'range_code': rangeCode,
        'range_read': rangeRead,
        'range_group': rangeGroup,
        'lens_type': lensType,
        'total_products': totalProducts,
        'brands': brands == null ? [] : List<dynamic>.from(brands!.map((x) => x.toJson())),
        'products': products == null ? [] : List<dynamic>.from(products!.map((x) => x.toJson())),
      };
}

class RangeBrandGroup {
  String? brand;
  int? count;
  List<RangeProductItem>? products;

  RangeBrandGroup({this.brand, this.count, this.products});

  factory RangeBrandGroup.fromJson(Map<String, dynamic> json) => RangeBrandGroup(
        brand: json['brand']?.toString(),
        count: json['count'] is num ? (json['count'] as num).toInt() : null,
        products: json['products'] == null
            ? []
            : List<RangeProductItem>.from(
                (json['products'] as List).map((x) => RangeProductItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'brand': brand,
        'count': count,
        'products': products == null ? [] : List<dynamic>.from(products!.map((x) => x.toJson())),
      };
}

class RangeProductItem {
  String? id;
  String? productName;
  String? productCode;
  String? brand;
  String? brandImage;
  num? index;
  String? base;
  String? coating;
  int? diameter;
  String? lensType;
  num? minSph;
  num? maxSph;
  num? minCyl;
  num? maxCyl;
  String? rangeLabel;
  num? price;
  num? pricePerPair;
  bool? isNegotiated;
  bool? available;
  String? read;

  RangeProductItem({
    this.id,
    this.productName,
    this.productCode,
    this.brand,
    this.brandImage,
    this.index,
    this.base,
    this.coating,
    this.diameter,
    this.lensType,
    this.minSph,
    this.maxSph,
    this.minCyl,
    this.maxCyl,
    this.rangeLabel,
    this.price,
    this.pricePerPair,
    this.isNegotiated,
    this.available,
    this.read,
  });

  factory RangeProductItem.fromJson(Map<String, dynamic> json) => RangeProductItem(
        id: (json['_id'] ?? json['id'] ?? json['product_id'] ?? json['productId'])?.toString(),
        productName: (json['product_name'] ?? json['productName'])?.toString(),
        productCode: (json['product_code'] ?? json['productCode'])?.toString(),
        brand: json['brand']?.toString(),
        brandImage: (json['brand_image'] ?? json['brandImage'])?.toString(),
        index: json['index'] is num
            ? json['index']
            : (json['index'] != null ? num.tryParse(json['index'].toString()) : null),
        base: json['base']?.toString(),
        coating: json['coating']?.toString(),
        diameter: json['diameter'] is num
            ? (json['diameter'] as num).toInt()
            : (json['diameter'] != null ? int.tryParse(json['diameter'].toString()) : null),
        lensType: (json['lens_type'] ?? json['lensType'])?.toString(),
        minSph: json['min_sph'] is num
            ? json['min_sph']
            : (json['min_sph'] != null ? num.tryParse(json['min_sph'].toString()) : null),
        maxSph: json['max_sph'] is num
            ? json['max_sph']
            : (json['max_sph'] != null ? num.tryParse(json['max_sph'].toString()) : null),
        minCyl: json['min_cyl'] is num
            ? json['min_cyl']
            : (json['min_cyl'] != null ? num.tryParse(json['min_cyl'].toString()) : null),
        maxCyl: json['max_cyl'] is num
            ? json['max_cyl']
            : (json['max_cyl'] != null ? num.tryParse(json['max_cyl'].toString()) : null),
        rangeLabel: (json['range_label'] ?? json['rangeLabel'])?.toString(),
        price: json['price'] is num
            ? json['price']
            : (json['price'] != null ? num.tryParse(json['price'].toString()) : null),
        pricePerPair: json['price_per_pair'] is num
            ? json['price_per_pair']
            : (json['price_per_pair'] != null ? num.tryParse(json['price_per_pair'].toString()) : null),
        isNegotiated: json['is_negotiated'] is bool
            ? json['is_negotiated']
            : (json['isNegotiated'] is bool ? json['isNegotiated'] : null),
        available: json['available'] is bool ? json['available'] : null,
        read: json['read']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'product_name': productName,
        'product_code': productCode,
        'brand': brand,
        'brand_image': brandImage,
        'index': index,
        'base': base,
        'coating': coating,
        'diameter': diameter,
        'lens_type': lensType,
        'min_sph': minSph,
        'max_sph': maxSph,
        'min_cyl': minCyl,
        'max_cyl': maxCyl,
        'range_label': rangeLabel,
        'price': price,
        'price_per_pair': pricePerPair,
        'is_negotiated': isNegotiated,
        'available': available,
        'read': read,
      };
}
