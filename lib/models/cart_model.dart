
import 'dart:convert';

CartModel cartModelFromJson(String str) => CartModel.fromJson(json.decode(str));

String cartModelToJson(CartModel data) => json.encode(data.toJson());

class CartModel {
  CartModel({
    required this.products,
    required this.quantity,
    required this.sizes,
    required this.orderStatus,
  });

  List<int> products;
  List<int> quantity;
  List<String> sizes;
  String orderStatus;

  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
    products: List<int>.from(json["products"].map((x) => x)),
    quantity: List<int>.from(json["quantity"].map((x) => x)),
    sizes: List<String>.from(json["sizes"].map((x) => x)),
    orderStatus: json["orderStatus"],

  );

  Map<String, dynamic> toJson() => {
    "products": List<dynamic>.from(products.map((x) => x)),
    "quantity": List<dynamic>.from(quantity.map((x) => x)),
    "sizes": List<dynamic>.from(sizes.map((x) => x)),
    "orderStatus":orderStatus
  };
}
