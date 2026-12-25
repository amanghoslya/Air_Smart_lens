import 'dart:convert';

SmartSearchResModel smartSearchResModelFromJson(String str) =>
    SmartSearchResModel.fromJson(json.decode(str));

String smartSearchResModelToJson(SmartSearchResModel data) =>
    json.encode(data.toJson());

class SmartSearchResModel {
  String? message;
  int? code;
  bool? error;
  SmartSearchData? data;

  SmartSearchResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory SmartSearchResModel.fromJson(Map<String, dynamic> json) =>
      SmartSearchResModel(
        message: json["message"],
        code: json["code"],
        error: json["error"],
        data: json["data"] == null ? null : SmartSearchData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "code": code,
        "error": error,
        "data": data?.toJson(),
      };
}

class SmartSearchData {
  int? total;
  int? totalPages;
  int? pageNo;
  int? limit;
  ParsedQuery? parsedQuery;
  Facets? facets;
  List<SmartSearchItem>? list;

  SmartSearchData({
    this.total,
    this.totalPages,
    this.pageNo,
    this.limit,
    this.parsedQuery,
    this.facets,
    this.list,
  });

  factory SmartSearchData.fromJson(Map<String, dynamic> json) =>
      SmartSearchData(
        total: json["total"],
        totalPages: json["totalPages"],
        pageNo: json["pageNo"],
        limit: json["limit"],
        parsedQuery: json["parsedQuery"] == null
            ? null
            : ParsedQuery.fromJson(json["parsedQuery"]),
        facets: json["facets"] == null ? null : Facets.fromJson(json["facets"]),
        list: json["list"] == null
            ? null
            : List<SmartSearchItem>.from(
                json["list"]!.map((x) => SmartSearchItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "totalPages": totalPages,
        "pageNo": pageNo,
        "limit": limit,
        "parsedQuery": parsedQuery?.toJson(),
        "facets": facets?.toJson(),
        "list": list == null
            ? null
            : List<dynamic>.from(list!.map((x) => x.toJson())),
      };
}

class ParsedQuery {
  String? text;
  double? minSph;
  double? maxSph;
  int? axis;
  dynamic index;

  ParsedQuery({
    this.text,
    this.minSph,
    this.maxSph,
    this.axis,
    this.index,
  });

  factory ParsedQuery.fromJson(Map<String, dynamic> json) => ParsedQuery(
        text: json["text"],
        minSph: (json["min_sph"] as num?)?.toDouble(),
        maxSph: (json["max_sph"] as num?)?.toDouble(),
        axis: json["axis"],
        index: json["index"],
      );

  Map<String, dynamic> toJson() => {
        "text": text,
        "min_sph": minSph,
        "max_sph": maxSph,
        "axis": axis,
        "index": index,
      };
}

class Facets {
  List<FacetCount>? brands;
  List<IndexFacet>? indices;
  List<FacetCount>? coatings;
  List<FacetCount>? lensTypes;

  Facets({
    this.brands,
    this.indices,
    this.coatings,
    this.lensTypes,
  });

  factory Facets.fromJson(Map<String, dynamic> json) => Facets(
        brands: json["brands"] == null
            ? null
            : List<FacetCount>.from(
                json["brands"]!.map((x) => FacetCount.fromJson(x))),
        indices: json["indices"] == null
            ? null
            : List<IndexFacet>.from(
                json["indices"]!.map((x) => IndexFacet.fromJson(x))),
        coatings: json["coatings"] == null
            ? null
            : List<FacetCount>.from(
                json["coatings"]!.map((x) => FacetCount.fromJson(x))),
        lensTypes: json["lens_types"] == null
            ? null
            : List<FacetCount>.from(
                json["lens_types"]!.map((x) => FacetCount.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "brands": brands == null
            ? null
            : List<dynamic>.from(brands!.map((x) => x.toJson())),
        "indices": indices == null
            ? null
            : List<dynamic>.from(indices!.map((x) => x.toJson())),
        "coatings": coatings == null
            ? null
            : List<dynamic>.from(coatings!.map((x) => x.toJson())),
        "lens_types": lensTypes == null
            ? null
            : List<dynamic>.from(lensTypes!.map((x) => x.toJson())),
      };
}

class FacetCount {
  String? name;
  int? count;

  FacetCount({this.name, this.count});

  factory FacetCount.fromJson(Map<String, dynamic> json) => FacetCount(
        name: json["name"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "count": count,
      };
}

class IndexFacet {
  double? index;
  String? label;
  int? count;

  IndexFacet({this.index, this.label, this.count});

  factory IndexFacet.fromJson(Map<String, dynamic> json) => IndexFacet(
        index: (json["index"] as num?)?.toDouble(),
        label: json["label"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "index": index,
        "label": label,
        "count": count,
      };
}

class SmartSearchItem {
  String? id;
  String? brand;
  String? brandImage;
  String? productImage;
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
  String? rangeLabel;
  String? productName;
  String? powerKind;
  double? stepSph;
  double? stepCyl;
  double? minAdd;
  double? maxAdd;
  double? stepAdd;
  int? axis;
  String? axisRule;
  dynamic axisStep;
  bool? sphereSmallerThanCylinder;
  dynamic gradeQuantity;
  dynamic gradeRate;
  String? lensNature;
  String? purchaseStatus;
  String? returnStatus;
  String? partNumber;
  bool? isActive;
  bool? isDisable;
  bool? isDeleted;
  String? stockGrade;
  String? saleUnit;
  bool? isNegotiated;
  bool? priceOnRequest;
  bool? cityExclusive;
  double? customerPrice;
  double? pricePerPair;
  bool? available;
  bool? isWishlisted;

  SmartSearchItem({
    this.id,
    this.brand,
    this.brandImage,
    this.productImage,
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
    this.rangeLabel,
    this.productName,
    this.powerKind,
    this.stepSph,
    this.stepCyl,
    this.minAdd,
    this.maxAdd,
    this.stepAdd,
    this.axis,
    this.axisRule,
    this.axisStep,
    this.sphereSmallerThanCylinder,
    this.gradeQuantity,
    this.gradeRate,
    this.lensNature,
    this.purchaseStatus,
    this.returnStatus,
    this.partNumber,
    this.isActive,
    this.isDisable,
    this.isDeleted,
    this.stockGrade,
    this.saleUnit,
    this.isNegotiated,
    this.priceOnRequest,
    this.cityExclusive,
    this.customerPrice,
    this.pricePerPair,
    this.available,
    this.isWishlisted,
  });

  factory SmartSearchItem.fromJson(Map<String, dynamic> json) =>
      SmartSearchItem(
        id: json["_id"],
        brand: json["brand"],
        brandImage: json["brand_image"],
        productImage: json["product_image"],
        index: (json["index"] as num?)?.toDouble(),
        base: json["base"],
        coating: json["coating"],
        lensType: json["lens_type"],
        diameter: (json["diameter"] as num?)?.toInt(),
        productCode: json["product_code"],
        valueTier: json["value_tier"],
        minSph: (json["min_sph"] as num?)?.toDouble(),
        maxSph: (json["max_sph"] as num?)?.toDouble(),
        minCyl: (json["min_cyl"] as num?)?.toDouble(),
        maxCyl: (json["max_cyl"] as num?)?.toDouble(),
        rangeLabel: json["range_label"],
        productName: json["product_name"],
        powerKind: json["power_kind"],
        stepSph: (json["step_sph"] as num?)?.toDouble(),
        stepCyl: (json["step_cyl"] as num?)?.toDouble(),
        minAdd: (json["min_add"] as num?)?.toDouble(),
        maxAdd: (json["max_add"] as num?)?.toDouble(),
        stepAdd: (json["step_add"] as num?)?.toDouble(),
        axis: (json["axis"] as num?)?.toInt(),
        axisRule: json["axis_rule"],
        axisStep: json["axis_step"],
        sphereSmallerThanCylinder: json["sphere_smaller_than_cylinder"],
        gradeQuantity: json["grade_quantity"],
        gradeRate: json["grade_rate"],
        lensNature: json["lens_nature"],
        purchaseStatus: json["purchase_status"],
        returnStatus: json["return_status"],
        partNumber: json["part_number"],
        isActive: json["is_active"],
        isDisable: json["is_disable"],
        isDeleted: json["is_deleted"],
        stockGrade: json["stock_grade"],
        saleUnit: json["sale_unit"],
        isNegotiated: json["is_negotiated"],
        priceOnRequest: json["price_on_request"],
        cityExclusive: json["city_exclusive"],
        customerPrice: (json["customer_price"] as num?)?.toDouble(),
        pricePerPair: (json["price_per_pair"] as num?)?.toDouble(),
        available: json["available"],
        isWishlisted: json["is_wishlisted"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "brand": brand,
        "brand_image": brandImage,
        "product_image": productImage,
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
        "range_label": rangeLabel,
        "product_name": productName,
        "power_kind": powerKind,
        "step_sph": stepSph,
        "step_cyl": stepCyl,
        "min_add": minAdd,
        "max_add": maxAdd,
        "step_add": stepAdd,
        "axis": axis,
        "axis_rule": axisRule,
        "axis_step": axisStep,
        "sphere_smaller_than_cylinder": sphereSmallerThanCylinder,
        "grade_quantity": gradeQuantity,
        "grade_rate": gradeRate,
        "lens_nature": lensNature,
        "purchase_status": purchaseStatus,
        "return_status": returnStatus,
        "part_number": partNumber,
        "is_active": isActive,
        "is_disable": isDisable,
        "is_deleted": isDeleted,
        "stock_grade": stockGrade,
        "sale_unit": saleUnit,
        "is_negotiated": isNegotiated,
        "price_on_request": priceOnRequest,
        "city_exclusive": cityExclusive,
        "customer_price": customerPrice,
        "price_per_pair": pricePerPair,
        "available": available,
        "is_wishlisted": isWishlisted,
      };
}
