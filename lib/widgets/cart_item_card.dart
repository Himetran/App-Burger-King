import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import 'qty_button.dart';
import 'package:intl/intl.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final int index;

  const CartItemCard({super.key, required this.item, required this.index});

  String priceFormat(int price) {
    final f = NumberFormat("#,###", "vi_VN");
    return "${f.format(price).replaceAll(",", ".")} VND";
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Dismissible(
      key: Key(item.name + index.toString()),

      direction: DismissDirection.endToStart, // ✅ phải → trái
      /// 🟥 BACKGROUND
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center, // ✅ icon bên phải
        color: Colors.red,
        child: GestureDetector(
          onTap: () {
            context.read<CartProvider>().removeItem(index);
          },
          child: const Icon(Icons.delete, color: Colors.white, size: 30),
        ),
      ),

      /// (optional) xác nhận trước khi xóa
      confirmDismiss: (_) async {
        return true; // hoặc show dialog nếu muốn
      },

      onDismissed: (_) {
        cart.removeItem(index);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Đã xóa ${item.name}")));
      },

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            /// CHECKBOX
            GestureDetector(
              onTap: () => cart.toggleItem(index),
              child: Icon(
                item.selected ? Icons.check_circle : Icons.circle_outlined,
                color: Colors.orange,
              ),
            ),

            const SizedBox(width: 12),

            /// IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.image,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 12),

            /// INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    priceFormat(item.price),
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Row(
              children: [
                QtyButton(
                  icon: Icons.remove,
                  onTap: () => cart.decreaseQty(index),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(item.qty.toString()),
                ),
                QtyButton(
                  icon: Icons.add,
                  onTap: () => cart.increaseQty(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
