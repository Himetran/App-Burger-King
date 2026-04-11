import 'package:flutter/material.dart';
import 'home/home_screen.dart';
import 'account/account_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../screens/order/order_history_screen.dart';
import '../screens/order/order_screen.dart';
import '../../widgets/top_header.dart';
import '../screens/payment/payment_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> pages = [
    const HomeScreen(),
    const OrderScreen(),
    const OrderHistoryScreen(),
    const PaymentScreen(),
    const AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          /// HEADER
          const TopHeader(),

          /// PAGE
          Expanded(child: pages[currentIndex]),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
