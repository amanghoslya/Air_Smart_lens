import 'dart:convert';

SmartSearchBodyModel smartSearchBodyModelFromJson(String str) =>
    SmartSearchBodyModel.fromJson(json.decode(str));

String smartSearchBodyModelToJson(SmartSearchBodyModel data) =>
    json.encode(data.toJson());

class SmartSearchBodyModel {
  String? search;
  int? pageNo;
  int? limit;
  String? brand;
  String? lensType;
  String? coating;
  String? base;
  String? index;
  double? minSph;
  double? maxSph;
  int? axis;
  String? sortBy;

  SmartSearchBodyModel({
    this.search,
    this.pageNo,
    this.limit,
    this.brand,
    this.lensType,
    this.coating,
    this.base,
    this.index,
    this.minSph,
    this.maxSph,
    this.axis,
    this.sortBy,
  });

  factory SmartSearchBodyModel.fromJson(Map<String, dynamic> json) =>
      SmartSearchBodyModel(
        search: json["search"],
        pageNo: json["pageNo"],
        limit: json["limit"],
        brand: json["brand"],
        lensType: json["lens_type"],
        coating: json["coating"],
        base: json["base"],
        index: json["index"]?.toString(),
        minSph: (json["min_sph"] as num?)?.toDouble(),
        maxSph: (json["max_sph"] as num?)?.toDouble(),
        axis: json["axis"],
        sortBy: json["sortBy"],
      );

  Map<String, dynamic> toJson() => {
        "search": search ?? "",
        "pageNo": pageNo ?? 1,
        "limit": limit ?? 20,
        "brand": brand ?? "",
        "lens_type": lensType ?? "",
        "coating": coating ?? "",
        "base": base ?? "",
        "index": index ?? "",
        "min_sph": minSph,
        "max_sph": maxSph,
        "axis": axis,
        "sortBy": sortBy ?? "",
      };
}
