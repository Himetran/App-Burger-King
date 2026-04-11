import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:badges/badges.dart' as badges;
import 'package:provider/provider.dart';
import '../../widgets/home_widgets.dart';
import '../../widgets/video_banner.dart';
import '../../widgets/custom_bottom_nav_bar.dart';
import '../../widgets/category_list.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item.dart';
import '../CartScreen.dart';
import '../../services/category_service.dart';
import '../../models/category.dart';
import '../product_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  VideoPlayerController? controller;

  final GlobalKey cartKey = GlobalKey();
  final PageController pageController = PageController();

  int selectedCategory = 0;
  List<Category> categories = [];

  /// VIDEO INIT
  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.asset("assets/videos/ads.mp4")
      ..initialize().then((_) {
        setState(() {});
        controller!.play();
        controller!.setLooping(true);
      });

    loadCategories();
  }

  void loadCategories() async {
    final data = await CategoryService().getCategories();

    setState(() {
      categories = data.where((c) => c.name == "Món mới").toList();
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    pageController.dispose(); // thêm dòng này
    super.dispose();
  }

  /// 🛒 ADD TO CART
  void addToCart(String name, int price) {
    final cart = context.read<CartProvider>();

    cart.addItem(
      CartItem(name: name, price: price, image: "assets/images/burger.png"),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$name đã thêm vào giỏ hàng"),
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  /// 🎯 ANIMATION BAY VÀO GIỎ
  void animateToCart(BuildContext context, Offset startPosition) {
    final overlay = Overlay.of(context);

    final renderBox = cartKey.currentContext!.findRenderObject() as RenderBox;

    final endPosition = renderBox.localToGlobal(Offset.zero);

    final entry = OverlayEntry(
      builder: (_) {
        return TweenAnimationBuilder(
          tween: Tween(begin: startPosition, end: endPosition),
          duration: const Duration(milliseconds: 600),
          builder: (context, Offset value, child) {
            return Positioned(left: value.dx, top: value.dy, child: child!);
          },
          child: Image.asset("assets/images/burger.png", width: 40),
        );
      },
    );

    overlay.insert(entry);

    Future.delayed(const Duration(milliseconds: 600), () {
      entry.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      /// 🛒 FLOATING CART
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

      /// BODY
      body: Column(
        children: [
          /// VIDEO
          controller != null && controller!.value.isInitialized
              ? VideoBanner(controller: controller!)
              : const SizedBox(height: 200),

          /// BANNER
          bannerSlider(),

          /// PRODUCT
          Expanded(
            child: categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ProductPage(category: categories.first.id),
          ),
        ],
      ),
    );
  }
}
