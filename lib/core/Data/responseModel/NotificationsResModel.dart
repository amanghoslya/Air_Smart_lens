import 'dart:convert';

NotificationsResModel notificationsResModelFromJson(String str) =>
    NotificationsResModel.fromJson(json.decode(str) as Map<String, dynamic>);

String notificationsResModelToJson(NotificationsResModel data) =>
    json.encode(data.toJson());

class NotificationsResModel {
  final String? message;
  final int? code;
  final bool? error;
  final NotificationsData? data;

  const NotificationsResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory NotificationsResModel.fromJson(Map<String, dynamic> json) =>
      NotificationsResModel(
        message: json['message'] as String?,
        code: (json['code'] as num?)?.toInt(),
        error: json['error'] as bool?,
        data: json['data'] is Map<String, dynamic>
            ? NotificationsData.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class NotificationsData {
  final int? total;
  final int? unreadCount;
  final int? page;
  final int? limit;
  final int? totalPages;
  final List<NotificationItem> list;

  const NotificationsData({
    this.total,
    this.unreadCount,
    this.page,
    this.limit,
    this.totalPages,
    this.list = const [],
  });

  factory NotificationsData.fromJson(Map<String, dynamic> json) =>
      NotificationsData(
        total: (json['total'] as num?)?.toInt(),
        unreadCount: (json['unread_count'] as num?)?.toInt(),
        page: (json['page'] as num?)?.toInt(),
        limit: (json['limit'] as num?)?.toInt(),
        totalPages: (json['totalPages'] as num?)?.toInt(),
        list: json['list'] is List
            ? [
                for (final item in (json['list'] as List))
                  if (item is Map<String, dynamic>) NotificationItem.fromJson(item),
              ]
            : const [],
      );

  Map<String, dynamic> toJson() => {
        'total': total,
        'unread_count': unreadCount,
        'page': page,
        'limit': limit,
        'totalPages': totalPages,
        'list': [for (final item in list) item.toJson()],
      };
}

class NotificationItem {
  final String? id;
  final String? type;
  final String? title;
  final String? message;
  final String? entityType;
  final String? entityId;
  final NotificationMetadata? metadata;
  final bool? isRead;
  final DateTime? createdAt;

  const NotificationItem({
    this.id,
    this.type,
    this.title,
    this.message,
    this.entityType,
    this.entityId,
    this.metadata,
    this.isRead,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: (json['_id'] ?? json['id'])?.toString(),
        type: json['type'] as String?,
        title: json['title'] as String?,
        message: json['message'] as String?,
        entityType: json['entity_type'] as String?,
        entityId: json['entity_id']?.toString(),
        metadata: json['metadata'] is Map<String, dynamic>
            ? NotificationMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
            : null,
        isRead: json['is_read'] as bool?,
        createdAt: _parseDate(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'type': type,
        'title': title,
        'message': message,
        'entity_type': entityType,
        'entity_id': entityId,
        'metadata': metadata?.toJson(),
        'is_read': isRead,
        'created_at': createdAt?.toIso8601String(),
      };

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is int) {
      final ms = raw > 1000000000000 ? raw : raw * 1000;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }
    return DateTime.tryParse(raw.toString())?.toLocal();
  }
}

class NotificationMetadata {
  final String? orderId;
  final String? orderNumber;
  final String? trackingNumber;
  final String? deliveryPartner;
  final String? receiptImageUrl;
  final num? shippedWeightKg;

  const NotificationMetadata({
    this.orderId,
    this.orderNumber,
    this.trackingNumber,
    this.deliveryPartner,
    this.receiptImageUrl,
    this.shippedWeightKg,
  });

  factory NotificationMetadata.fromJson(Map<String, dynamic> json) =>
      NotificationMetadata(
        orderId: json['order_id']?.toString(),
        orderNumber: json['order_number']?.toString(),
        trackingNumber: json['tracking_number']?.toString(),
        deliveryPartner: json['delivery_partner']?.toString(),
        receiptImageUrl: json['receipt_image_url']?.toString(),
        shippedWeightKg: json['shipped_weight_kg'] as num?,
      );

  Map<String, dynamic> toJson() => {
        'order_id': orderId,
        'order_number': orderNumber,
        'tracking_number': trackingNumber,
        'delivery_partner': deliveryPartner,
        'receipt_image_url': receiptImageUrl,
        'shipped_weight_kg': shippedWeightKg,
      };
}
