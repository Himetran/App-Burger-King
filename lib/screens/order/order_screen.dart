import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:provider/provider.dart';
import '../../widgets/category_list.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item.dart';
import '../CartScreen.dart';
import '../../services/category_service.dart';
import '../../models/category.dart';
import '../product_page.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final GlobalKey cartKey = GlobalKey();
  final PageController pageController = PageController();

  // BK Color Palette - Ưu tiên Cam
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkBrown = Color(0xFF502314);
  static const Color bkWhite = Color(0xFFF5EBD7);

  int selectedCategory = 0;
  List<Category> categories = [];

  void loadCategories() async {
    final data = await CategoryService().getCategories();
    if (mounted) {
      setState(() {
        categories = data;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void addToCart(String name, int price) {
    final cart = context.read<CartProvider>();
    cart.addItem(
      CartItem(name: name, price: price, image: "assets/images/burger.png"),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: bkBrown,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          "🍔 $name đã thêm vào giỏ hàng",
          style: const TextStyle(color: bkWhite, fontWeight: FontWeight.bold),
        ),
        duration: const Duration(milliseconds: 1000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: bkWhite, // Nền trắng ngà giúp màu cam nổi bật
      /// --- APP BAR TỰ CHẾ CHO ĐẸP ---

      /// --- GIỎ HÀNG FLOATING (Cam chủ đạo) ---
      floatingActionButton: badges.Badge(
        position: badges.BadgePosition.topEnd(top: -6, end: -6),
        badgeContent: Text(
          "${cart.totalTypes}",
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
          child: Container(
            key: cartKey,
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF7A00),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 15),

          /// --- KHU VỰC CATEGORY (Style sạch sẽ) ---
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              boxShadow: [
                BoxShadow(
                  color: bkBrown.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CategoryList(
              categories: categories,
              selectedIndex: selectedCategory,
              onSelect: (index) {
                setState(() => selectedCategory = index);
                pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutBack,
                );
              },
            ),
          ),

          /// --- KHU VỰC PRODUCT GRID (PAGE VIEW) ---
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                child: PageView(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() => selectedCategory = index);
                  },
                  children: categories.isEmpty
                      ? [
                          const Center(
                            child: CircularProgressIndicator(color: bkOrange),
                          ),
                        ]
                      : categories.map((cat) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: ProductPage(category: cat.id),
                          );
                        }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
