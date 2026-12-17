// Response of GET /customer/media?type=&page=&limit=
// Without `type` the list holds posters and videos together.
import 'dart:convert';

MediaResModel mediaResModelFromJson(String str) => MediaResModel.fromJson(json.decode(str));

class MediaResModel {
  String? message;
  int? code;
  bool? error;
  MediaData? data;

  MediaResModel({this.message, this.code, this.error, this.data});

  factory MediaResModel.fromJson(Map<String, dynamic> json) => MediaResModel(
        message: json['message'],
        code: json['code'],
        error: json['error'],
        data: json['data'] is Map<String, dynamic> ? MediaData.fromJson(json['data']) : null,
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class MediaData {
  List<MediaItem>? list;
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  MediaData({this.list, this.total, this.page, this.limit, this.totalPages});

  factory MediaData.fromJson(Map<String, dynamic> json) => MediaData(
        list: json['list'] is List ? List<MediaItem>.from((json['list'] as List).map((x) => MediaItem.fromJson(x))) : [],
        total: json['total'],
        page: json['page'],
        limit: json['limit'],
        totalPages: json['totalPages'],
      );

  Map<String, dynamic> toJson() => {
        'list': list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
        'total': total,
        'page': page,
        'limit': limit,
        'totalPages': totalPages,
      };
}

class MediaItem {
  String? id;
  String? type; // 'poster' or 'video'
  String? title;
  String? thumbnailUrl;
  List<String>? urls; // poster: extra pictures; video: the .mp4 file(s)
  bool? isActive;
  bool? isDisable;
  bool? isDeleted;
  int? date;
  int? createdAt;
  int? updatedAt;

  MediaItem({
    this.id,
    this.type,
    this.title,
    this.thumbnailUrl,
    this.urls,
    this.isActive,
    this.isDisable,
    this.isDeleted,
    this.date,
    this.createdAt,
    this.updatedAt,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) => MediaItem(
        id: json['_id'],
        type: json['type'],
        title: json['title'],
        thumbnailUrl: json['thumbnail_url'],
        urls: json['urls'] is List ? List<String>.from((json['urls'] as List).whereType<String>()) : [],
        isActive: json['is_active'],
        isDisable: json['isDisable'],
        isDeleted: json['isDeleted'],
        date: json['date'],
        createdAt: json['createdAt'],
        updatedAt: json['updatedAt'],
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'type': type,
        'title': title,
        'thumbnail_url': thumbnailUrl,
        'urls': urls ?? [],
        'is_active': isActive,
        'isDisable': isDisable,
        'isDeleted': isDeleted,
        'date': date,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  bool get isVideo => (type ?? '').toLowerCase() == 'video';

  /// Shown on the app: active, not disabled, not deleted.
  bool get visible => isActive != false && isDisable != true && isDeleted != true;

  List<String> get _cleanUrls => [for (final u in urls ?? const <String>[]) if (u.trim().isNotEmpty) u.trim()];

  /// The video file to play (first url), or null for a poster / a video without a file.
  String? get videoUrl => isVideo && _cleanUrls.isNotEmpty ? _cleanUrls.first : null;

  /// The picture on the card: the thumbnail, else the poster's first picture.
  String? get cover {
    final t = thumbnailUrl?.trim();
    if (t != null && t.isNotEmpty) return t;
    if (!isVideo && _cleanUrls.isNotEmpty) return _cleanUrls.first;
    return null;
  }

  /// Every picture of a poster, for the popup: the thumbnail, then the other pictures.
  List<String> get posterImages {
    final out = <String>[];
    for (final u in [thumbnailUrl?.trim() ?? '', ..._cleanUrls]) {
      if (u.isNotEmpty && !out.contains(u)) out.add(u);
    }
    return out;
  }
}
