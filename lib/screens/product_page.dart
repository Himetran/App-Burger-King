import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../widgets/product_item.dart';
import '../models/product.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import '../utils/money_format.dart';

class ProductPage extends StatefulWidget {
  final String category;

  const ProductPage({super.key, required this.category});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  late Future<List<Product>> futureProducts;

  @override
  void initState() {
    super.initState();

    /// 👇 CHỈ LOAD 1 LẦN
    futureProducts = ProductService().getProducts(widget.category);
  }

  @override
  void didUpdateWidget(covariant ProductPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    /// 👇 CHỈ LOAD LẠI KHI ĐỔI CATEGORY
    if (oldWidget.category != widget.category) {
      futureProducts = ProductService().getProducts(widget.category);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: futureProducts, // 👈 dùng cache
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Không có sản phẩm"));
        }

        final products = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.63,
          ),
          itemBuilder: (context, index) {
            final product = products[index];

            return productItem(
              context,
              product.name,
              product.description,
              "${formatMoney(product.price)} ",
              product.image,
              () {
                final cart = context.read<CartProvider>();

                cart.addItem(
                  CartItem(
                    name: product.name,
                    price: product.price,
                    image: product.image,
                  ),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${(product.name)} đã thêm vào giỏ hàng"),
                    duration: const Duration(milliseconds: 700),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
