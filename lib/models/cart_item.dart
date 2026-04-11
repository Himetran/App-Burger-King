class CartItem {
  final String name;
  final int price;
  final String image;
  int qty;
  bool selected;

  CartItem({
    required this.name,
    required this.price,
    required this.image,
    this.qty = 1,
    this.selected = true,
  });

  Map<String, dynamic> toMap() {
    return {"name": name, "price": price, "quantity": qty, "image": image};
  }
}
