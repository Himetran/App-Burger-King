import 'package:flutter/material.dart';

class TopHeader extends StatelessWidget {
  const TopHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFF7A00),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// LOGO
            Row(
              children: [
                Image.asset(
                  "assets/images/logo.png", // 👈 đổi đúng path logo của bạn
                  width: 40,
                ),
                const SizedBox(width: 8),
                const Text(
                  "BURGER KING",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            /// MENU
            Row(
              children: const [
                Text("HỖ TRỢ", style: _style),
                SizedBox(width: 16),
                Text("GIỚI THIỆU", style: _style),
                SizedBox(width: 16),
                Text("CỬA HÀNG", style: _style),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _style = TextStyle(
  color: Colors.white,
  fontSize: 12,
  fontWeight: FontWeight.w500,
);
