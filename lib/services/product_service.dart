import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  Future<List<Product>> getProducts(String categoryId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("products")
        .where("categoryId", isEqualTo: categoryId)
        .where("status", isEqualTo: "active")
        .get();

    return snapshot.docs.map((doc) {
      return Product.fromFirestore(doc.data(), doc.id);
    }).toList();
  }
}
