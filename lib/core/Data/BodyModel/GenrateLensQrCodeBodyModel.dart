// To parse this JSON data, do
//
//     final genrateLensQrCodeBodyModel = genrateLensQrCodeBodyModelFromJson(jsonString);

import 'dart:convert';

GenrateLensQrCodeBodyModel genrateLensQrCodeBodyModelFromJson(String str) => GenrateLensQrCodeBodyModel.fromJson(json.decode(str));

String genrateLensQrCodeBodyModelToJson(GenrateLensQrCodeBodyModel data) => json.encode(data.toJson());

class GenrateLensQrCodeBodyModel {
    String? productId;
    String? eye;
    Rx? rx;
    String? productLId;
    Rx? rxL;
    String? label;

    GenrateLensQrCodeBodyModel({
        this.productId,
        this.eye,
        this.rx,
        this.productLId,
        this.rxL,
        this.label,
    });

    factory GenrateLensQrCodeBodyModel.fromJson(Map<String, dynamic> json) => GenrateLensQrCodeBodyModel(
        productId: json["productId"]?.toString(),
        eye: json["eye"]?.toString(),
        rx: json["rx"] == null ? null : Rx.fromJson(json["rx"]),
        productLId: json["productLId"]?.toString(),
        rxL: json["rxL"] == null ? null : Rx.fromJson(json["rxL"]),
        label: json["label"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        if (productId != null) "productId": productId,
        if (eye != null) "eye": eye,
        if (rx != null) "rx": rx!.toJson(),
        "productLId": productLId,
        "rxL": rxL?.toJson(),
        if (label != null && label!.trim().isNotEmpty) "label": label!.trim(),
    };

    @override
    bool operator ==(Object other) =>
        identical(this, other) ||
        other is GenrateLensQrCodeBodyModel &&
            runtimeType == other.runtimeType &&
            productId == other.productId &&
            eye == other.eye &&
            rx == other.rx &&
            productLId == other.productLId &&
            rxL == other.rxL &&
            label == other.label;

    @override
    int get hashCode => Object.hash(productId, eye, rx, productLId, rxL, label);
}

class Rx {
    num? sph;
    num? cyl;
    int? axis;
    num? add;

    Rx({
        this.sph,
        this.cyl,
        this.axis,
        this.add,
    });

    factory Rx.fromJson(Map<String, dynamic> json) => Rx(
        sph: json["sph"] as num?,
        cyl: json["cyl"] as num?,
        axis: (json["axis"] as num?)?.toInt(),
        add: json["add"] as num?,
    );

    Map<String, dynamic> toJson() => {
        "sph": sph,
        "cyl": cyl,
        "axis": axis,
        "add": add,
    };

    @override
    bool operator ==(Object other) =>
        identical(this, other) ||
        other is Rx &&
            runtimeType == other.runtimeType &&
            sph == other.sph &&
            cyl == other.cyl &&
            axis == other.axis &&
            add == other.add;

    @override
    int get hashCode => Object.hash(sph, cyl, axis, add);
}
