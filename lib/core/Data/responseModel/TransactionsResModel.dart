import 'dart:convert';

TransactionsResModel transactionsResModelFromJson(String str) =>
    TransactionsResModel.fromJson(json.decode(str));

String transactionsResModelToJson(TransactionsResModel data) =>
    json.encode(data.toJson());

class TransactionsResModel {
  String? message;
  int? code;
  bool? error;
  Data? data;

  TransactionsResModel({
    this.message,
    this.code,
    this.error,
    this.data,
  });

  factory TransactionsResModel.fromJson(Map<String, dynamic> json) =>
      TransactionsResModel(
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
  List<TransactionItem>? list;
  int? total;
  int? page;
  int? limit;
  int? totalPages;
  TransactionSummary? summary;
  dynamic nextInstalment;

  Data({
    this.list,
    this.total,
    this.page,
    this.limit,
    this.totalPages,
    this.summary,
    this.nextInstalment,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        list: json["list"] == null
            ? []
            : List<TransactionItem>.from(
                json["list"]!.map((x) => TransactionItem.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        summary: json["summary"] == null
            ? null
            : TransactionSummary.fromJson(json["summary"]),
        nextInstalment: json["next_instalment"],
      );

  Map<String, dynamic> toJson() => {
        "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "summary": summary?.toJson(),
        "next_instalment": nextInstalment,
      };
}

class TransactionSummary {
  num? payments;
  num? creditNotes;
  num? totalAmount;

  TransactionSummary({
    this.payments,
    this.creditNotes,
    this.totalAmount,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) =>
      TransactionSummary(
        payments: json["payments"],
        creditNotes: json["credit_notes"],
        totalAmount: json["total_amount"],
      );

  Map<String, dynamic> toJson() => {
        "payments": payments,
        "credit_notes": creditNotes,
        "total_amount": totalAmount,
      };
}

class TransactionItem {
  String? kind;
  String? id;
  dynamic date;
  num? amount;
  String? remarks;
  num? onAccount;
  List<SetAgainst>? setAgainst;

  // Payment specific fields
  String? receiptNumber;
  String? mode;
  String? reference;
  String? bank;
  String? chequeStatus;

  // Credit Note specific fields
  String? creditNoteNumber;
  String? returnId;
  String? returnNumber;
  String? orderId;
  String? orderNumber;
  dynamic orderDate;
  dynamic returnDate;
  String? reason;
  num? percent;
  num? lensAmount;
  num? gstRate;
  num? gstAmount;
  num? cartageRefund;
  num? urgentRefund;
  bool? vishalFault;
  String? cartageNote;
  String? pdf;
  OrderBill? orderBill;
  List<CreditLens>? lenses;

  TransactionItem({
    this.kind,
    this.id,
    this.date,
    this.amount,
    this.remarks,
    this.onAccount,
    this.setAgainst,
    this.receiptNumber,
    this.mode,
    this.reference,
    this.bank,
    this.chequeStatus,
    this.creditNoteNumber,
    this.returnId,
    this.returnNumber,
    this.orderId,
    this.orderNumber,
    this.orderDate,
    this.returnDate,
    this.reason,
    this.percent,
    this.lensAmount,
    this.gstRate,
    this.gstAmount,
    this.cartageRefund,
    this.urgentRefund,
    this.vishalFault,
    this.cartageNote,
    this.pdf,
    this.orderBill,
    this.lenses,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
        kind: json["kind"],
        id: json["_id"],
        date: json["date"],
        amount: json["amount"],
        remarks: json["remarks"],
        onAccount: json["on_account"],
        setAgainst: json["set_against"] == null
            ? []
            : List<SetAgainst>.from(
                json["set_against"]!.map((x) => SetAgainst.fromJson(x))),
        receiptNumber: json["receipt_number"],
        mode: json["mode"],
        reference: json["reference"],
        bank: json["bank"],
        chequeStatus: json["cheque_status"],
        creditNoteNumber: json["credit_note_number"],
        returnId: json["return_id"],
        returnNumber: json["return_number"],
        orderId: json["order_id"],
        orderNumber: json["order_number"],
        orderDate: json["order_date"],
        returnDate: json["return_date"],
        reason: json["reason"],
        percent: json["percent"],
        lensAmount: json["lens_amount"],
        gstRate: json["gst_rate"],
        gstAmount: json["gst_amount"],
        cartageRefund: json["cartage_refund"],
        urgentRefund: json["urgent_refund"],
        vishalFault: json["vishal_fault"],
        cartageNote: json["cartage_note"],
        pdf: json["pdf"],
        orderBill: json["order_bill"] == null
            ? null
            : OrderBill.fromJson(json["order_bill"]),
        lenses: json["lenses"] == null
            ? []
            : List<CreditLens>.from(
                json["lenses"]!.map((x) => CreditLens.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "kind": kind,
        "_id": id,
        "date": date,
        "amount": amount,
        "remarks": remarks,
        "on_account": onAccount,
        "set_against": setAgainst == null
            ? []
            : List<dynamic>.from(setAgainst!.map((x) => x.toJson())),
        "receipt_number": receiptNumber,
        "mode": mode,
        "reference": reference,
        "bank": bank,
        "cheque_status": chequeStatus,
        "credit_note_number": creditNoteNumber,
        "return_id": returnId,
        "return_number": returnNumber,
        "order_id": orderId,
        "order_number": orderNumber,
        "order_date": orderDate,
        "return_date": returnDate,
        "reason": reason,
        "percent": percent,
        "lens_amount": lensAmount,
        "gst_rate": gstRate,
        "gst_amount": gstAmount,
        "cartage_refund": cartageRefund,
        "urgent_refund": urgentRefund,
        "vishal_fault": vishalFault,
        "cartage_note": cartageNote,
        "pdf": pdf,
        "order_bill": orderBill?.toJson(),
        "lenses": lenses == null
            ? []
            : List<dynamic>.from(lenses!.map((x) => x.toJson())),
      };
}

class SetAgainst {
  String? invoiceNumber;
  String? orderId;
  num? amount;

  SetAgainst({
    this.invoiceNumber,
    this.orderId,
    this.amount,
  });

  factory SetAgainst.fromJson(Map<String, dynamic> json) => SetAgainst(
        invoiceNumber: json["invoice_number"],
        orderId: json["order_id"],
        amount: json["amount"],
      );

  Map<String, dynamic> toJson() => {
        "invoice_number": invoiceNumber,
        "order_id": orderId,
        "amount": amount,
      };
}

class OrderBill {
  num? lenses;
  num? gstRate;
  num? gst;
  num? cartage;
  num? urgent;
  num? total;

  OrderBill({
    this.lenses,
    this.gstRate,
    this.gst,
    this.cartage,
    this.urgent,
    this.total,
  });

  factory OrderBill.fromJson(Map<String, dynamic> json) => OrderBill(
        lenses: json["lenses"],
        gstRate: json["gst_rate"],
        gst: json["gst"],
        cartage: json["cartage"],
        urgent: json["urgent"],
        total: json["total"],
      );

  Map<String, dynamic> toJson() => {
        "lenses": lenses,
        "gst_rate": gstRate,
        "gst": gst,
        "cartage": cartage,
        "urgent": urgent,
        "total": total,
      };
}

class CreditLens {
  String? product;
  String? power;
  num? quantity;
  num? originalRate;
  num? creditedRate;
  num? percent;
  num? billedAmount;
  num? amount;
  String? condition;

  CreditLens({
    this.product,
    this.power,
    this.quantity,
    this.originalRate,
    this.creditedRate,
    this.percent,
    this.billedAmount,
    this.amount,
    this.condition,
  });

  factory CreditLens.fromJson(Map<String, dynamic> json) => CreditLens(
        product: json["product"],
        power: json["power"],
        quantity: json["quantity"],
        originalRate: json["original_rate"],
        creditedRate: json["credited_rate"],
        percent: json["percent"],
        billedAmount: json["billed_amount"],
        amount: json["amount"],
        condition: json["condition"],
      );

  Map<String, dynamic> toJson() => {
        "product": product,
        "power": power,
        "quantity": quantity,
        "original_rate": originalRate,
        "credited_rate": creditedRate,
        "percent": percent,
        "billed_amount": billedAmount,
        "amount": amount,
        "condition": condition,
      };
}
