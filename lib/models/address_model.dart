
import 'dart:convert';

AddressModel addressModelFromJson(String str) => AddressModel.fromJson(json.decode(str));

String addressModelToJson(AddressModel data) => json.encode(data.toJson());

class AddressModel {
  AddressModel({
    required this.addresses,
  });

  List<Address> addresses;

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
    addresses: List<Address>.from(json["addresses"].map((x) => Address.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "addresses": List<dynamic>.from(addresses.map((x) => x)),
  };
}


class Address {
  Address({
    required this.id,
    required this.address,
  });

  int id;
  String address;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json["id"],
    address: json["address"],

  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "address":address
  };
}
