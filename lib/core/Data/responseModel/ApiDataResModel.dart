/// A server answer whose `data` is read by its caller: the update of a cart quantity, a lens's powers,
/// the lab lens of an RX power.
class ApiDataResModel {
  final String? message;
  final int? code;
  final bool? error;
  final dynamic data;

  const ApiDataResModel({this.message, this.code, this.error, this.data});

  factory ApiDataResModel.fromJson(Map<String, dynamic> json) => ApiDataResModel(
        message: json['message']?.toString(),
        code: json['code'] is num ? (json['code'] as num).toInt() : int.tryParse('${json['code']}'),
        error: json['error'] is bool ? json['error'] as bool : null,
        data: json['data'],
      );
}
