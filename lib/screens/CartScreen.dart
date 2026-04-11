import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_card.dart';
import 'package:intl/intl.dart';
import '../screens/payment/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // BURGER KING COLOR PALETTE
  static const Color bkOrange = Color(0xFFF17B00); // Cam chủ đạo
  static const Color bkCream = Color(0xFFFDF8F2); // Nền kem nhạt chuyên nghiệp
  static const Color bkDark = Color(0xFF502314); // Nâu đậm cho chữ nhấn

  String priceFormat(int price) {
    final f = NumberFormat("#,###", "vi_VN");
    return "${f.format(price).replaceAll(",", ".")} ₫";
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: bkCream,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bkOrange,
        title: Text(
          "Giỏ hàng (${cart.items.length})",
          style: const TextStyle(
            fontWeight: FontWeight.w900, // Font đậm chất Burger King
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: Column(
        children: [
          /// LIST PRODUCT
          Expanded(
            child: cart.items.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Dismissible(
                          key: Key(item.name + index.toString()),
                          direction: DismissDirection.endToStart,

                          /// BACKGROUND DELETE (Thiết kế bo tròn theo style mới)
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 25),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.delete_sweep_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          onDismissed: (_) {
                            cart.removeItem(index);
                          },
                          child: CartItemCard(item: item, index: index),
                        ),
                      );
                    },
                  ),
          ),

          /// STICKY CHECKOUT BAR (Thanh toán)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: bkDark.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(35),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      /// SELECT ALL CUSTOM
                      InkWell(
                        onTap: cart.toggleAll,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                cart.items.isNotEmpty &&
                                        cart.items.every(
                                          (item) => item.selected,
                                        )
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color:
                                    cart.items.isNotEmpty &&
                                        cart.items.every(
                                          (item) => item.selected,
                                        )
                                    ? bkOrange
                                    : Colors.grey,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Tất cả",
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: bkDark,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),

                      /// TỔNG CỘNG
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Tạm tính",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            priceFormat(cart.totalPrice),
                            style: const TextStyle(
                              color: bkOrange,
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  /// NÚT ĐẶT HÀNG (FULL WIDTH & BOLD)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: bkOrange,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: bkOrange.withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      onPressed: cart.totalPrice == 0
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CheckoutScreen(
                                    totalPrice: cart.totalPrice,
                                    cartItems: cart.items,
                                  ),
                                ),
                              );
                            },
                      child: const Text(
                        "ĐẶT HÀNG NGAY",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Giao diện giỏ hàng trống chuyên nghiệp theo phong cách Burger King
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: bkOrange.withOpacity(0.1), blurRadius: 20),
              ],
            ),
            child: const Icon(
              Icons.shopping_basket_outlined,
              size: 80,
              color: Color(0xFFDCD0C0),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "GIỎ HÀNG ĐANG TRỐNG",
            style: TextStyle(
              fontSize: 20,
              color: bkDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 50),
            child: Text(
              "Có vẻ như bạn chưa chọn món nào.\nĐừng để bụng đói nhé!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
