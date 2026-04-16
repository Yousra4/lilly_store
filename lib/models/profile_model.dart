// To parse this JSON data, do
//
//     final profileModel = profileModelFromJson(jsonString);

import 'dart:convert';
import 'dart:ffi';

User UserFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());


class User {
  User({
    required this.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.d_shoulder,
    required this.d_bust,
    required this.d_waist,
    required this.d_hips,
    required this.shape,
    required this.size,
  });

  String? key;
  String? name;
  String? email;
  String? phone;
  String? password;
  double? d_shoulder;
  double? d_bust;
  double? d_waist;
  double? d_hips;
  String? shape;
  String? size;


  factory User.fromJson(Map<String, dynamic> json) => User(
    key: json["key"],
    name: json["name"],
    email: json["email"],
    phone: json["phone"],
    password: json["password"],
    d_shoulder: json["d_shoulder"],
    d_bust: json["d_bust"],
    d_waist: json["d_waist"],
    d_hips: json["d_hips"],
    shape: json["shape"],
    size: json["size"],

  );

  Map<String, dynamic> toJson() => {
    "key": key,
    "name": name,
    "email": email,
    "phone": phone,
    "password": password,
    "d_shoulder":d_shoulder,
    "d_bust": d_bust,
    "d_waist": d_waist,
    "d_hips":d_hips,
    "shape": shape,
    "size": size,
  };
}
