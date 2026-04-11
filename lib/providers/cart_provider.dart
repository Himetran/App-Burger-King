import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import 'package:provider/provider.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  /// số loại sản phẩm (Burger, Chicken...)
  int get totalTypes => _items.length;

  /// tổng số lượng item trong giỏ
  int get totalItems {
    int total = 0;

    for (var item in _items) {
      total += item.qty;
    }

    return total;
  }

  /// tổng tiền
  int get totalPrice {
    int total = 0;

    for (var item in _items) {
      if (item.selected) {
        total += item.price * item.qty;
      }
    }

    return total;
  }

  /// thêm sản phẩm vào giỏ
  void addItem(CartItem item) {
    final index = _items.indexWhere((e) => e.name == item.name);

    if (index != -1) {
      _items[index].qty++;
    } else {
      _items.add(item);
    }

    saveCart(); // thêm dòng này
    notifyListeners();
  }

  /// tăng số lượng
  void increaseQty(int index) {
    _items[index].qty++;

    saveCart();
    notifyListeners();
  }

  /// giảm số lượng
  void decreaseQty(int index) {
    if (_items[index].qty > 1) {
      _items[index].qty--;
    } else {
      _items.removeAt(index);
    }

    saveCart();
    notifyListeners();
  }

  /// chọn / bỏ chọn tất cả
  void toggleAll() {
    bool allSelected = _items.every((item) => item.selected);

    for (var item in _items) {
      item.selected = !allSelected;
    }

    notifyListeners();
  }

  /// chọn từng item
  void toggleItem(int index) {
    _items[index].selected = !_items[index].selected;
    notifyListeners();
  }

  /// xoá sản phẩm
  void removeItem(int index) {
    _items.removeAt(index);

    saveCart();
    notifyListeners();
  }

  /// xoá toàn bộ
  void clearCart() {
    _items.clear();

    saveCart();
    notifyListeners();
  }

  Future<void> saveCart() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance.collection("carts").doc(user.uid).set({
      "items": _items
          .map(
            (e) => {
              "name": e.name,
              "price": e.price,
              "image": e.image,
              "qty": e.qty,
              "selected": e.selected,
            },
          )
          .toList(),
    });
  }

  Future<void> loadCart() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("carts")
        .doc(user.uid)
        .get();

    if (!doc.exists) return;

    final data = doc.data();
    final List list = data?["items"] ?? [];

    _items.clear();

    for (var item in list) {
      _items.add(
        CartItem(
          name: item["name"],
          price: item["price"],
          image: item["image"],
          qty: item["qty"],
          selected: item["selected"],
        ),
      );
    }

    notifyListeners();
  }
}
