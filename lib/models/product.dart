class Product {
  final String id;
  final String name;
  final String description;
  final int price;
  final String image;

  final String categoryId;
  final String categoryName;

  final String status;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.categoryId,
    required this.categoryName,
    required this.status,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      name: data["name"] ?? "",
      description: data["description"] ?? "",
      price: data["price"] ?? 0,
      image: data["image"] ?? "",

      categoryId: data["categoryId"] ?? "",
      categoryName: data["categoryName"] ?? "",

      status: data["status"] ?? "active",
    );
  }
}
