// Response of GET /customer/credit-history?pageNo=&size=&type=
// `type` is DEBIT or CREDIT; without it the history holds both.
import 'dart:convert';

CreditHistoryResModel creditHistoryResModelFromJson(String str) => CreditHistoryResModel.fromJson(json.decode(str));

num? _num(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);

class CreditHistoryResModel {
  String? message;
  int? code;
  bool? error;
  CreditHistoryData? data;

  CreditHistoryResModel({this.message, this.code, this.error, this.data});

  factory CreditHistoryResModel.fromJson(Map<String, dynamic> json) => CreditHistoryResModel(
        message: json['message'],
        code: json['code'],
        error: json['error'],
        data: json['data'] is Map<String, dynamic> ? CreditHistoryData.fromJson(json['data']) : null,
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'error': error,
        'data': data?.toJson(),
      };
}

class CreditHistoryData {
  CreditSummary? summary;
  CreditPagination? pagination;
  List<CreditHistoryItem>? history;

  CreditHistoryData({this.summary, this.pagination, this.history});

  factory CreditHistoryData.fromJson(Map<String, dynamic> json) => CreditHistoryData(
        summary: json['summary'] is Map<String, dynamic> ? CreditSummary.fromJson(json['summary']) : null,
        pagination: json['pagination'] is Map<String, dynamic> ? CreditPagination.fromJson(json['pagination']) : null,
        history: json['history'] is List
            ? List<CreditHistoryItem>.from(
                (json['history'] as List).whereType<Map<String, dynamic>>().map(CreditHistoryItem.fromJson),
              )
            : [],
      );

  Map<String, dynamic> toJson() => {
        'summary': summary?.toJson(),
        'pagination': pagination?.toJson(),
        'history': history == null ? [] : List<dynamic>.from(history!.map((x) => x.toJson())),
      };
}

class CreditSummary {
  num? totalLimit;
  num? outstanding;
  num? currentBalance; // what is still available to spend

  CreditSummary({this.totalLimit, this.outstanding, this.currentBalance});

  factory CreditSummary.fromJson(Map<String, dynamic> json) => CreditSummary(
        totalLimit: _num(json['total_limit']),
        outstanding: _num(json['outstanding']),
        currentBalance: _num(json['current_balance']),
      );

  Map<String, dynamic> toJson() => {
        'total_limit': totalLimit,
        'outstanding': outstanding,
        'current_balance': currentBalance,
      };
}

class CreditPagination {
  int? total;
  int? pageNo;
  int? size;
  int? totalPages;

  CreditPagination({this.total, this.pageNo, this.size, this.totalPages});

  factory CreditPagination.fromJson(Map<String, dynamic> json) => CreditPagination(
        total: _num(json['total'])?.toInt(),
        pageNo: _num(json['pageNo'])?.toInt(),
        size: _num(json['size'])?.toInt(),
        totalPages: _num(json['totalPages'])?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'total': total,
        'pageNo': pageNo,
        'size': size,
        'totalPages': totalPages,
      };
}

class CreditHistoryItem {
  String? id;
  String? type; // DEBIT | CREDIT
  bool? isRefund;
  String? title;
  num? amount;
  num? currentBalance; // available after this entry
  num? outstanding; // owed after this entry
  String? paymentMode;
  String? referenceNumber;
  String? remarks;
  String? paymentDate; // ISO, UTC
  CreditOrder? order;

  CreditHistoryItem({
    this.id,
    this.type,
    this.isRefund,
    this.title,
    this.amount,
    this.currentBalance,
    this.outstanding,
    this.paymentMode,
    this.referenceNumber,
    this.remarks,
    this.paymentDate,
    this.order,
  });

  factory CreditHistoryItem.fromJson(Map<String, dynamic> json) => CreditHistoryItem(
        id: json['_id'],
        type: json['type'],
        isRefund: json['is_refund'],
        title: json['title'],
        amount: _num(json['amount']),
        currentBalance: _num(json['current_balance']),
        outstanding: _num(json['outstanding']),
        paymentMode: json['payment_mode'],
        referenceNumber: json['reference_number'],
        remarks: json['remarks'],
        paymentDate: json['payment_date'],
        order: json['order'] is Map<String, dynamic> ? CreditOrder.fromJson(json['order']) : null,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'type': type,
        'is_refund': isRefund,
        'title': title,
        'amount': amount,
        'current_balance': currentBalance,
        'outstanding': outstanding,
        'payment_mode': paymentMode,
        'reference_number': referenceNumber,
        'remarks': remarks,
        'payment_date': paymentDate,
        'order': order?.toJson(),
      };

  /// A bill (raises what is owed). CREDIT entries are payments, refunds and released credit.
  bool get isDebit => (type ?? '').toUpperCase() == 'DEBIT';

  /// The entry's date in the phone's time zone.
  DateTime? get date => DateTime.tryParse(paymentDate ?? '')?.toLocal();
}

class CreditOrder {
  String? orderNumber;
  String? status;
  int? itemCount;
  num? totalAmount;
  num? subtotal;
  num? gstAmount;
  bool? isUrgent;
  num? urgentSurcharge;
  int? placedOn;

  CreditOrder({
    this.orderNumber,
    this.status,
    this.itemCount,
    this.totalAmount,
    this.subtotal,
    this.gstAmount,
    this.isUrgent,
    this.urgentSurcharge,
    this.placedOn,
  });

  factory CreditOrder.fromJson(Map<String, dynamic> json) => CreditOrder(
        orderNumber: json['order_number'],
        status: json['status'],
        itemCount: _num(json['item_count'])?.toInt(),
        totalAmount: _num(json['total_amount']),
        subtotal: _num(json['subtotal']),
        gstAmount: _num(json['gst_amount']),
        isUrgent: json['is_urgent'],
        urgentSurcharge: _num(json['urgent_surcharge']),
        placedOn: _num(json['placed_on'])?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'order_number': orderNumber,
        'status': status,
        'item_count': itemCount,
        'total_amount': totalAmount,
        'subtotal': subtotal,
        'gst_amount': gstAmount,
        'is_urgent': isUrgent,
        'urgent_surcharge': urgentSurcharge,
        'placed_on': placedOn,
      };
}
