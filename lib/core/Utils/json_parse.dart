/// Lenient JSON readers for API models.
///
/// The backend does not always send the same type for a field: an amount can
/// come as `1200` or `1180.5`, a power as `2` or `-1.25`, a date as an epoch
/// number or an ISO string. A plain `json["x"]` assigned to `int?` throws on
/// the first mismatch and fails the whole response, so models read through
/// these instead.
library;

int? jsonInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) {
    final s = v.trim();
    return int.tryParse(s) ?? double.tryParse(s)?.round();
  }
  return null;
}

num? jsonNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim());
  return null;
}

double? jsonDouble(dynamic v) => jsonNum(v)?.toDouble();

bool? jsonBool(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return null;
}

/// A string field. A populated object (`{"_id": .., "name": ..}`) where a
/// plain id or name was expected gives its name, else its id.
String? jsonString(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is Map) return (v['name'] ?? v['_id'] ?? v['id'])?.toString();
  return v.toString();
}

/// An id field. A populated object gives its `_id`.
String? jsonId(dynamic v) {
  if (v is Map) return (v['_id'] ?? v['id'])?.toString();
  return jsonString(v);
}

/// A date as epoch milliseconds or seconds, accepting an epoch number,
/// a numeric string, or an ISO-8601 string (returned as milliseconds).
int? jsonEpoch(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.round();
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty) return null;
    final n = num.tryParse(s);
    if (n != null) return n.round();
    return DateTime.tryParse(s)?.millisecondsSinceEpoch;
  }
  return null;
}

/// A nested object, or null when the field holds something else
/// (an id string, a list, ...).
Map<String, dynamic>? jsonMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

/// A list of objects; entries that are not objects are skipped.
List<T> jsonList<T>(dynamic v, T Function(Map<String, dynamic>) fromJson) {
  if (v is! List) return <T>[];
  return [
    for (final e in v)
      if (e is Map) fromJson(Map<String, dynamic>.from(e)),
  ];
}
