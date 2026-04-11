import 'dart:convert';
import 'package:http/http.dart' as http;

class Product {
  final String title;
  final double price;
  final String image;

  Product({required this.title, required this.price, required this.image});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      title: json["title"],
      price: json["price"].toDouble(),
      image: json["image"],
    );
  }
}

class ApiService {
  static Future<List<Product>> fetchProducts() async {
    final res = await http.get(Uri.parse("https://fakestoreapi.com/products"));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data.map<Product>((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }
}
