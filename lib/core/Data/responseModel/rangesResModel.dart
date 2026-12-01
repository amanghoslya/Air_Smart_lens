import 'dart:convert';

RangesResModel rangesResModelFromJson(String str) => RangesResModel.fromJson(json.decode(str));

String rangesResModelToJson(RangesResModel data) => json.encode(data.toJson());

class RangesResModel {
  String? message;
  int? code;
  bool? error;
  RangesData? data;

  RangesResModel({this.message, this.code, this.error, this.data});

  factory RangesResModel.fromJson(Map<String, dynamic> json) => RangesResModel(
        message: json['message'],
        code: json['code'] is num ? (json['code'] as num).toInt() : null,
        error: json['error'] is bool ? json['error'] : null,
        data: json['data'] == null ? null : RangesData.fromJson(json['data']),
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class RangesData {
  String? selectedType;
  Map<String, int>? typeCounts;
  int? totalRanges;
  List<RangeGroup>? groups;
  List<RangeItem>? ranges;

  RangesData({
    this.selectedType,
    this.typeCounts,
    this.totalRanges,
    this.groups,
    this.ranges,
  });

  factory RangesData.fromJson(Map<String, dynamic> json) {
    Map<String, int>? counts;
    if (json['type_counts'] is Map) {
      counts = (json['type_counts'] as Map).map(
        (key, value) => MapEntry(key.toString(), (value as num?)?.toInt() ?? 0),
      );
    }
    return RangesData(
      selectedType: json['selected_type']?.toString(),
      typeCounts: counts,
      totalRanges: json['total_ranges'] is num ? (json['total_ranges'] as num).toInt() : null,
      groups: json['groups'] == null
          ? []
          : List<RangeGroup>.from((json['groups'] as List).map((x) => RangeGroup.fromJson(x))),
      ranges: json['ranges'] == null
          ? []
          : List<RangeItem>.from((json['ranges'] as List).map((x) => RangeItem.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        'selected_type': selectedType,
        'type_counts': typeCounts,
        'total_ranges': totalRanges,
        'groups': groups == null ? [] : List<dynamic>.from(groups!.map((x) => x.toJson())),
        'ranges': ranges == null ? [] : List<dynamic>.from(ranges!.map((x) => x.toJson())),
      };

  int countForType(String type) {
    if (typeCounts == null) return 0;
    final upper = type.trim().toUpperCase();
    if (upper == 'SV' || upper == 'SINGLE VISION') {
      return typeCounts!['SV'] ?? typeCounts!['Single Vision'] ?? 0;
    }
    if (upper == 'KT') {
      return typeCounts!['KT'] ?? 0;
    }
    if (upper == 'PROG' || upper == 'PROGRESSIVE') {
      return typeCounts!['PROG'] ?? typeCounts!['Progressive'] ?? 0;
    }
    return typeCounts![type] ?? 0;
  }
}

class RangeGroup {
  String? name;
  int? count;
  List<RangeItem>? ranges;

  RangeGroup({this.name, this.count, this.ranges});

  factory RangeGroup.fromJson(Map<String, dynamic> json) => RangeGroup(
        name: json['name']?.toString(),
        count: json['count'] is num ? (json['count'] as num).toInt() : null,
        ranges: json['ranges'] == null
            ? []
            : List<RangeItem>.from((json['ranges'] as List).map((x) => RangeItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'count': count,
        'ranges': ranges == null ? [] : List<dynamic>.from(ranges!.map((x) => x.toJson())),
      };
}

class RangeItem {
  String? code;
  String? read;
  String? group;
  int? lensesCount;
  num? fromPrice;

  RangeItem({
    this.code,
    this.read,
    this.group,
    this.lensesCount,
    this.fromPrice,
  });

  factory RangeItem.fromJson(Map<String, dynamic> json) => RangeItem(
        code: json['code']?.toString(),
        read: json['read']?.toString(),
        group: json['group']?.toString(),
        lensesCount: json['lenses_count'] is num ? (json['lenses_count'] as num).toInt() : null,
        fromPrice: json['from_price'] is num ? (json['from_price'] as num) : null,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'read': read,
        'group': group,
        'lenses_count': lensesCount,
        'from_price': fromPrice,
      };
}
