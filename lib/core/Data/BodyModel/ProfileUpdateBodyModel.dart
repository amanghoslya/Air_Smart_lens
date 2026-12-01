// To parse this JSON data, do
//
//     final profileUpdateBodyModel = profileUpdateBodyModelFromJson(jsonString);

import 'dart:convert';

ProfileUpdateBodyModel profileUpdateBodyModelFromJson(String str) => ProfileUpdateBodyModel.fromJson(json.decode(str));

String profileUpdateBodyModelToJson(ProfileUpdateBodyModel data) => json.encode(data.toJson());

class ProfileUpdateBodyModel {
    String? name;
    String? companyName;
    String? email;
    String? whatsappNumber;
    String? address;
    String? city;
    String? state;
    String? pincode;
    String? profilePic;

    ProfileUpdateBodyModel({
        this.name,
        this.companyName,
        this.email,
        this.whatsappNumber,
        this.address,
        this.city,
        this.state,
        this.pincode,
        this.profilePic,
    });

    factory ProfileUpdateBodyModel.fromJson(Map<String, dynamic> json) => ProfileUpdateBodyModel(
        name: json["name"],
        companyName: json["company_name"],
        email: json["email"],
        whatsappNumber: json["whatsapp_number"],
        address: json["address"],
        city: json["city"],
        state: json["state"],
        pincode: json["pincode"],
        profilePic: json["profilePic"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "company_name": companyName,
        "email": email,
        "whatsapp_number": whatsappNumber,
        "address": address,
        "city": city,
        "state": state,
        "pincode": pincode,
        "profilePic": profilePic,
    };
}
