// To parse this JSON data, do
//
//     final menuModel = menuModelFromJson(jsonString);

import 'dart:convert';

MenuModel menuModelFromJson(String str) => MenuModel.fromJson(json.decode(str));

String menuModelToJson(MenuModel data) => json.encode(data.toJson());

class MenuModel {
  MenuModel({
    required this.products,
    required this.categories,
  });

  List<Product> products;
  List<Category> categories;

  factory MenuModel.fromJson(Map<String, dynamic> json) => MenuModel(
    products: List<Product>.from(json["products"].map((x) => Product.fromJson(x))),
    categories: List<Category>.from(json["categories"].map((x) => Category.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "products": List<dynamic>.from(products.map((x) => x.toJson())),
    "categories": List<dynamic>.from(categories.map((x) => x.toJson())),
  };
}

class Category {
  Category({
    required this.id,
    required this.name,
    this.icon,
  });

  int id;
  String name;
  dynamic icon;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json["id"],
    name: json["name"],
    icon: json["icon"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "icon": icon,
  };
}

class Product {
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    required this.dimensions,
    required this.shapes,
    required this.relatedProducts,
    required this.productKey,
    required this.matchingProduct,
    required this.colors,
    required this.price,
    required this.category,
  });

  int id;
  String title;
  String description;
  List<String> images;
  List<String> dimensions;
  List<String> shapes;
  List<int> relatedProducts;
  String productKey;
  List<int> matchingProduct;
  List<String> colors;
  String price;
  int category;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"],
    title: json["title"],
    description: json["description"],
    images: List<String>.from(json["images"].map((x) => x)),
    dimensions: List<String>.from(json["dimensions"].map((x) => x)),
    shapes: json["shapes"]!=null?List<String>.from(json["shapes"].map((x) => x)):[],
    relatedProducts: List<int>.from(json["relatedProducts"].map((x) => x)),
    productKey: json["product_key"],
    matchingProduct: List<int>.from(json["matching_product"].map((x) => x)),
    colors: List<String>.from(json["color"].map((x) => x)),
    price: json["price"],
    category: json["category"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "description": description,
    "images": List<dynamic>.from(images.map((x) => x)),
    "dimensions": List<dynamic>.from(dimensions.map((x) => x)),
    "shapes": List<dynamic>.from(shapes.map((x) => x)),
    "relatedProducts": List<dynamic>.from(relatedProducts.map((x) => x)),
    "product_key": productKey,
    "matching_product": List<dynamic>.from(matchingProduct.map((x) => x)),
    "color": List<dynamic>.from(matchingProduct.map((x) => x)),
    "price": price,
    "category": category,
  };
}
