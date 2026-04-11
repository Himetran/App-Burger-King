import 'package:flutter/material.dart';
import 'manage_products.dart';
import 'manage_orders.dart';
import 'manage_categories.dart';
import 'admin_stats.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../login/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  // BK Color Palette đồng bộ
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7); // Nền kem giấy gói đặc trưng
  static const Color bkBrown = Color(0xFF502314); // Màu nâu Burger nướng
  Stream<int> pendingOrderCount() {
    return FirebaseFirestore.instance
        .collection("orders")
        .where("status", isEqualTo: "pending")
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Widget tạo Card Menu tinh tế hơn
  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color accentColor,
    required Widget page,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: bkBrown.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => page),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Icon được đặt trong khung tròn có màu nhấn
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 30, color: accentColor),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.toUpperCase(), // Viết hoa cho mạnh mẽ
                        style: const TextStyle(
                          fontSize: 16,
                          color: bkBrown,
                          fontWeight: FontWeight.w900, // Font siêu đậm
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: bkBrown.withOpacity(0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite, // Sử dụng nền kem thay vì xám nhạt
      body: CustomScrollView(
        slivers: [
          // AppBar Sliver phong cách BK
          SliverAppBar(
            pinned: true,
            expandedHeight: 140.0,
            backgroundColor: bkBrown,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.power_settings_new_rounded,
                  color: bkWhite,
                ),
                onPressed: () => _confirmLogout(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text(
                "Burger King MANAGEMENT",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: bkWhite,
                  letterSpacing: 1.5,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [bkBrown, Color(0xFF35170D)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.admin_panel_settings_rounded,
                    size: 80,
                    color: bkWhite.withOpacity(0.05),
                  ),
                ),
              ),
            ),
          ),

          // Phần lời chào
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(25, 30, 25, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Chào mừng trở lại,",
                    style: TextStyle(
                      fontSize: 16,
                      color: bkBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    "ADMINSTRATOR",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: bkRed,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: bkOrange,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Menu Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildListDelegate([
                _buildMenuCard(
                  context: context,
                  icon: Icons.analytics_rounded,
                  title: "Thống kê",
                  subtitle: "Doanh thu & Số liệu",
                  accentColor: Colors.blueAccent,
                  page: const AdminStats(),
                ),
                _buildMenuCard(
                  context: context,
                  icon: Icons.fastfood_rounded,
                  title: "Sản phẩm",
                  subtitle: "Quản lý kho hàng",
                  accentColor: bkOrange,
                  page: const ManageProducts(),
                ),
                _buildMenuCard(
                  context: context,
                  icon: Icons.delivery_dining_rounded,
                  title: "Đơn hàng",
                  subtitle: "Vận chuyển & Xử lý",
                  accentColor: bkRed,
                  page: const ManageOrders(),
                ),
                _buildMenuCard(
                  context: context,
                  icon: Icons.category_rounded,
                  title: "Danh mục",
                  subtitle: "Phân loại menu",
                  accentColor: Colors.teal,
                  page: const ManageCategories(),
                ),
              ]),
            ),
          ),

          // Info Banner (Footer)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: bkBrown,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: bkOrange,
                    size: 30,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: StreamBuilder<int>(
                      stream: pendingOrderCount(),
                      builder: (context, snapshot) {
                        int count = snapshot.data ?? 0;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "THÔNG BÁO HỆ THỐNG",
                              style: TextStyle(
                                color: bkWhite,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "Hôm nay bạn có $count đơn hàng mới cần xử lý ngay.",
                              style: const TextStyle(
                                color: bkWhite,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: bkWhite.withOpacity(0.3),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  // Dialog đăng xuất phong cách BK
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bkWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text(
          "ĐĂNG XUẤT?",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkBrown),
        ),
        content: const Text(
          "Bạn có chắc chắn muốn rời khỏi hệ thống quản trị không?",
        ),
        actions: [
          TextButton(
            child: const Text(
              "HỦY",
              style: TextStyle(color: bkBrown, fontWeight: FontWeight.bold),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bkRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "ĐĂNG XUẤT",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
