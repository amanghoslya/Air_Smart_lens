// To parse this JSON data, do
//
//     final profileUpdateResModel = profileUpdateResModelFromJson(jsonString);

import 'dart:convert';

ProfileUpdateResModel profileUpdateResModelFromJson(String str) => ProfileUpdateResModel.fromJson(json.decode(str));

String profileUpdateResModelToJson(ProfileUpdateResModel data) => json.encode(data.toJson());

class ProfileUpdateResModel {
    String? message;
    int? code;
    bool? error;
    Data? data;

    ProfileUpdateResModel({
        this.message,
        this.code,
        this.error,
        this.data,
    });

    factory ProfileUpdateResModel.fromJson(Map<String, dynamic> json) => ProfileUpdateResModel(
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
    Switches? switches;
    SubcustomerPermissions? subcustomerPermissions;
    Approval? accountsApproval;
    Approval? ownerApproval;
    dynamic addedBy;
    dynamic addedVia;
    dynamic distributorId;
    int? openOrdersValue;
    String? id;
    String? name;
    String? phone;
    String? companyName;
    String? whatsappNumber;
    dynamic landlineNumber;
    String? email;
    String? state;
    String? city;
    String? address;
    String? pincode;
    String? country;
    String? gstNo;
    String? gstImage;
    String? panNumber;
    String? adharNumber;
    String? adharImage;
    String? panImage;
    String? profilePic;
    String? visitingCard;
    String? entity;
    String? assignedSalesperson;
    dynamic parentCustomerId;
    String? pricingTier;
    String? accountStatus;
    int? creditLimit;
    String? paymentTerm;
    String? approvalStatus;
    String? rejectionReason;
    dynamic rejectedBy;
    dynamic rejectedAt;
    String? deviceId;
    String? deviceName;
    String? webDeviceId;
    String? preferredCourier;
    String? webDeviceName;
    bool? isActive;
    bool? isDisable;
    bool? isDeleted;
    int? date;
    int? month;
    int? year;
    int? createdAt;
    int? updatedAt;
    int? currentBalance;
    int? usedBalance;
    bool? allowMultiDevice;
    List<LoggedInDevice>? loggedInDevices;
    String? paymentGrade;
    List<dynamic>? allowedStockGrades;
    bool? blankCheque;
    bool? isDistributor;
    int? monthlyTarget;
    String? premises;
    List<dynamic>? pushProducts;
    String? salesPitch;
    String? statusReason;
    int? followDays;
    DateTime? followSetAt;
    String? followSetBy;
    int? deviceLimit;

    Data({
        this.switches,
        this.subcustomerPermissions,
        this.accountsApproval,
        this.ownerApproval,
        this.addedBy,
        this.addedVia,
        this.distributorId,
        this.openOrdersValue,
        this.id,
        this.name,
        this.phone,
        this.companyName,
        this.whatsappNumber,
        this.landlineNumber,
        this.email,
        this.state,
        this.city,
        this.address,
        this.pincode,
        this.country,
        this.gstNo,
        this.gstImage,
        this.panNumber,
        this.adharNumber,
        this.adharImage,
        this.panImage,
        this.profilePic,
        this.visitingCard,
        this.entity,
        this.assignedSalesperson,
        this.parentCustomerId,
        this.pricingTier,
        this.accountStatus,
        this.creditLimit,
        this.paymentTerm,
        this.approvalStatus,
        this.rejectionReason,
        this.rejectedBy,
        this.rejectedAt,
        this.deviceId,
        this.deviceName,
        this.webDeviceId,
        this.preferredCourier,
        this.webDeviceName,
        this.isActive,
        this.isDisable,
        this.isDeleted,
        this.date,
        this.month,
        this.year,
        this.createdAt,
        this.updatedAt,
        this.currentBalance,
        this.usedBalance,
        this.allowMultiDevice,
        this.loggedInDevices,
        this.paymentGrade,
        this.allowedStockGrades,
        this.blankCheque,
        this.isDistributor,
        this.monthlyTarget,
        this.premises,
        this.pushProducts,
        this.salesPitch,
        this.statusReason,
        this.followDays,
        this.followSetAt,
        this.followSetBy,
        this.deviceLimit,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        switches: json["switches"] == null ? null : Switches.fromJson(json["switches"]),
        subcustomerPermissions: json["subcustomer_permissions"] == null ? null : SubcustomerPermissions.fromJson(json["subcustomer_permissions"]),
        accountsApproval: json["accounts_approval"] == null ? null : Approval.fromJson(json["accounts_approval"]),
        ownerApproval: json["owner_approval"] == null ? null : Approval.fromJson(json["owner_approval"]),
        addedBy: json["added_by"],
        addedVia: json["added_via"],
        distributorId: json["distributor_id"],
        openOrdersValue: json["open_orders_value"],
        id: json["_id"],
        name: json["name"],
        phone: json["phone"],
        companyName: json["company_name"],
        whatsappNumber: json["whatsapp_number"],
        landlineNumber: json["landline_number"],
        email: json["email"],
        state: json["state"],
        city: json["city"],
        address: json["address"],
        pincode: json["pincode"],
        country: json["country"],
        gstNo: json["gst_no"],
        gstImage: json["gst_image"],
        panNumber: json["pan_number"],
        adharNumber: json["adhar_number"],
        adharImage: json["adhar_image"],
        panImage: json["pan_image"],
        profilePic: json["profilePic"],
        visitingCard: json["visiting_card"],
        entity: json["entity"],
        assignedSalesperson: json["assigned_salesperson"],
        parentCustomerId: json["parent_customer_id"],
        pricingTier: json["pricing_tier"],
        accountStatus: json["account_status"],
        creditLimit: json["credit_limit"],
        paymentTerm: json["payment_term"],
        approvalStatus: json["approval_status"],
        rejectionReason: json["rejection_reason"],
        rejectedBy: json["rejected_by"],
        rejectedAt: json["rejected_at"],
        deviceId: json["device_id"],
        deviceName: json["device_name"],
        webDeviceId: json["web_device_id"],
        preferredCourier: json["preferred_courier"],
        webDeviceName: json["web_device_name"],
        isActive: json["is_active"],
        isDisable: json["isDisable"],
        isDeleted: json["isDeleted"],
        date: json["date"],
        month: json["month"],
        year: json["year"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        currentBalance: json["current_balance"],
        usedBalance: json["used_balance"],
        allowMultiDevice: json["allow_multi_device"],
        loggedInDevices: json["logged_in_devices"] == null ? [] : List<LoggedInDevice>.from(json["logged_in_devices"]!.map((x) => LoggedInDevice.fromJson(x))),
        paymentGrade: json["payment_grade"],
        allowedStockGrades: json["allowed_stock_grades"] == null ? [] : List<dynamic>.from(json["allowed_stock_grades"]!.map((x) => x)),
        blankCheque: json["blank_cheque"],
        isDistributor: json["is_distributor"],
        monthlyTarget: json["monthly_target"],
        premises: json["premises"],
        pushProducts: json["push_products"] == null ? [] : List<dynamic>.from(json["push_products"]!.map((x) => x)),
        salesPitch: json["sales_pitch"],
        statusReason: json["status_reason"],
        followDays: json["follow_days"],
        followSetAt: json["follow_set_at"] == null ? null : DateTime.parse(json["follow_set_at"]),
        followSetBy: json["follow_set_by"],
        deviceLimit: json["device_limit"],
    );

    Map<String, dynamic> toJson() => {
        "switches": switches?.toJson(),
        "subcustomer_permissions": subcustomerPermissions?.toJson(),
        "accounts_approval": accountsApproval?.toJson(),
        "owner_approval": ownerApproval?.toJson(),
        "added_by": addedBy,
        "added_via": addedVia,
        "distributor_id": distributorId,
        "open_orders_value": openOrdersValue,
        "_id": id,
        "name": name,
        "phone": phone,
        "company_name": companyName,
        "whatsapp_number": whatsappNumber,
        "landline_number": landlineNumber,
        "email": email,
        "state": state,
        "city": city,
        "address": address,
        "pincode": pincode,
        "country": country,
        "gst_no": gstNo,
        "gst_image": gstImage,
        "pan_number": panNumber,
        "adhar_number": adharNumber,
        "adhar_image": adharImage,
        "pan_image": panImage,
        "profilePic": profilePic,
        "visiting_card": visitingCard,
        "entity": entity,
        "assigned_salesperson": assignedSalesperson,
        "parent_customer_id": parentCustomerId,
        "pricing_tier": pricingTier,
        "account_status": accountStatus,
        "credit_limit": creditLimit,
        "payment_term": paymentTerm,
        "approval_status": approvalStatus,
        "rejection_reason": rejectionReason,
        "rejected_by": rejectedBy,
        "rejected_at": rejectedAt,
        "device_id": deviceId,
        "device_name": deviceName,
        "web_device_id": webDeviceId,
        "preferred_courier": preferredCourier,
        "web_device_name": webDeviceName,
        "is_active": isActive,
        "isDisable": isDisable,
        "isDeleted": isDeleted,
        "date": date,
        "month": month,
        "year": year,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "current_balance": currentBalance,
        "used_balance": usedBalance,
        "allow_multi_device": allowMultiDevice,
        "logged_in_devices": loggedInDevices == null ? [] : List<dynamic>.from(loggedInDevices!.map((x) => x.toJson())),
        "payment_grade": paymentGrade,
        "allowed_stock_grades": allowedStockGrades == null ? [] : List<dynamic>.from(allowedStockGrades!.map((x) => x)),
        "blank_cheque": blankCheque,
        "is_distributor": isDistributor,
        "monthly_target": monthlyTarget,
        "premises": premises,
        "push_products": pushProducts == null ? [] : List<dynamic>.from(pushProducts!.map((x) => x)),
        "sales_pitch": salesPitch,
        "status_reason": statusReason,
        "follow_days": followDays,
        "follow_set_at": followSetAt?.toIso8601String(),
        "follow_set_by": followSetBy,
        "device_limit": deviceLimit,
    };
}

class Approval {
    bool? status;
    String? approvedBy;
    DateTime? approvedAt;

    Approval({
        this.status,
        this.approvedBy,
        this.approvedAt,
    });

    factory Approval.fromJson(Map<String, dynamic> json) => Approval(
        status: json["status"],
        approvedBy: json["approved_by"],
        approvedAt: json["approved_at"] == null ? null : DateTime.parse(json["approved_at"]),
    );

    Map<String, dynamic> toJson() => {
        "status": status,
        "approved_by": approvedBy,
        "approved_at": approvedAt?.toIso8601String(),
    };
}

class LoggedInDevice {
    String? deviceId;
    String? deviceName;
    String? platform;
    DateTime? loggedInAt;
    DateTime? lastActive;
    String? id;

    LoggedInDevice({
        this.deviceId,
        this.deviceName,
        this.platform,
        this.loggedInAt,
        this.lastActive,
        this.id,
    });

    factory LoggedInDevice.fromJson(Map<String, dynamic> json) => LoggedInDevice(
        deviceId: json["device_id"],
        deviceName: json["device_name"],
        platform: json["platform"],
        loggedInAt: json["logged_in_at"] == null ? null : DateTime.parse(json["logged_in_at"]),
        lastActive: json["last_active"] == null ? null : DateTime.parse(json["last_active"]),
        id: json["_id"],
    );

    Map<String, dynamic> toJson() => {
        "device_id": deviceId,
        "device_name": deviceName,
        "platform": platform,
        "logged_in_at": loggedInAt?.toIso8601String(),
        "last_active": lastActive?.toIso8601String(),
        "_id": id,
    };
}

class SubcustomerPermissions {
    bool? allowOrder;
    bool? showQuantity;
    bool? allowCart;
    bool? hidePrice;
    bool? allowMultiDevice;

    SubcustomerPermissions({
        this.allowOrder,
        this.showQuantity,
        this.allowCart,
        this.hidePrice,
        this.allowMultiDevice,
    });

    factory SubcustomerPermissions.fromJson(Map<String, dynamic> json) => SubcustomerPermissions(
        allowOrder: json["allow_order"],
        showQuantity: json["show_quantity"],
        allowCart: json["allow_cart"],
        hidePrice: json["hide_price"],
        allowMultiDevice: json["allow_multi_device"],
    );

    Map<String, dynamic> toJson() => {
        "allow_order": allowOrder,
        "show_quantity": showQuantity,
        "allow_cart": allowCart,
        "hide_price": hidePrice,
        "allow_multi_device": allowMultiDevice,
    };
}

class Switches {
    bool? availability;
    bool? cart;
    bool? order;
    bool? prices;

    Switches({
        this.availability,
        this.cart,
        this.order,
        this.prices,
    });

    factory Switches.fromJson(Map<String, dynamic> json) => Switches(
        availability: json["availability"],
        cart: json["cart"],
        order: json["order"],
        prices: json["prices"],
    );

    Map<String, dynamic> toJson() => {
        "availability": availability,
        "cart": cart,
        "order": order,
        "prices": prices,
    };
}
