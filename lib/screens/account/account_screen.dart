import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import '../order/order_history_screen.dart';
import '../login/login_screen.dart';
import '../account/edit_profile_screen.dart';
import '../address/address_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  // MÀU CHỦ ĐẠO BURGER KING
  static const Color bkOrange = Color(0xFFF17B00); // Cam
  static const Color bkCream = Color(0xFFFDF8F2); // Kem nhạt
  static const Color bkDark = Color(0xFF502314); // Nâu đậm

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: bkCream,
        body: Center(child: Text("Chưa đăng nhập")),
      );
    }

    return Scaffold(
      backgroundColor: bkCream,
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// 👤 HEADER PROFILE (Phần đầu cam bo góc)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 40),
              decoration: const BoxDecoration(
                color: bkOrange,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
              ),
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  String ho = data["ho"] ?? "";
                  String ten = data["ten"] ?? "";
                  String? avatarBase64 = data["avatar"];

                  return Column(
                    children: [
                      /// AVATAR CÓ VIỀN TRẮNG
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 54,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: bkCream,
                                backgroundImage: avatarBase64 != null
                                    ? MemoryImage(base64Decode(avatarBase64))
                                    : null,
                                child: avatarBase64 == null
                                    ? const Icon(
                                        Icons.person,
                                        size: 50,
                                        color: bkOrange,
                                      )
                                    : null,
                              ),
                            ),
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.edit,
                                size: 16,
                                color: bkOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "$ho $ten".toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900, // Font siêu đậm BK
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        user.email ?? "",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            /// 📋 DANH SÁCH CHỨC NĂNG (Đặt trong Container trắng bo góc)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMenuCard([
                    _buildMenuItem(
                      context,
                      icon: Icons.receipt_long_rounded,
                      title: "Lịch sử đơn hàng",
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen(),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      context,
                      icon: Icons.location_on_rounded,
                      title: "Địa chỉ của tôi",
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddressScreen(),
                        ),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 20),

                  _buildMenuCard([
                    _buildMenuItem(
                      context,
                      icon: Icons.lock_rounded,
                      title: "Đổi mật khẩu",
                      onTap: () async {
                        if (user.email != null) {
                          await FirebaseAuth.instance.sendPasswordResetEmail(
                            email: user.email!,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Đã gửi email đổi mật khẩu 📧"),
                            ),
                          );
                        }
                      },
                    ),
                    _buildMenuItem(
                      context,
                      icon: Icons.logout_rounded,
                      title: "Đăng xuất",
                      onTap: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 20),

                  /// NÚT XÓA TÀI KHOẢN (Tách biệt để tránh bấm nhầm)
                  _buildMenuCard([
                    _buildMenuItem(
                      context,
                      icon: Icons.delete_forever_rounded,
                      title: "Xóa tài khoản",
                      textColor: Colors.red.shade700,
                      iconColor: Colors.red.shade700,
                      onTap: () => _showDeleteDialog(context),
                    ),
                  ]),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET CARD CHỨA NHIỀU MENU
  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bkDark.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // WIDGET DÒNG MENU CHI TIẾT
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? bkOrange).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? bkOrange, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor ?? bkDark,
          fontSize: 15,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Xóa tài khoản",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkDark),
        ),
        content: const Text(
          "Dữ liệu của bạn sẽ bị xóa vĩnh viễn. Bạn có chắc không?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("HỦY", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.currentUser?.delete();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              "XÓA NGAY",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
