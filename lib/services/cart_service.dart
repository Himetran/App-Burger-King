class CartService {
  static List<Map<String, dynamic>> cartItems = [];

  /// ADD
  static void addToCart(String name, int price, String image) {
    int index = cartItems.indexWhere((item) => item["name"] == name);

    if (index != -1) {
      cartItems[index]["qty"]++;
    } else {
      cartItems.add({"name": name, "price": price, "qty": 1, "image": image});
    }
  }

  /// REMOVE
  static void remove(int index) {
    cartItems.removeAt(index);
  }

  /// INCREASE
  static void increase(int index) {
    cartItems[index]["qty"]++;
  }

  /// DECREASE
  static void decrease(int index) {
    if (cartItems[index]["qty"] > 1) {
      cartItems[index]["qty"]--;
    }
  }

  /// TOTAL PRICE
  static int getTotalPrice() {
    return cartItems.fold(
      0,
      (sum, item) => sum + (item["price"] * item["qty"]) as int,
    );
  }

  /// TOTAL ITEM
  static int getTotalItems() {
    return cartItems.fold(0, (sum, item) => sum + (item["qty"]) as int);
  }
}
