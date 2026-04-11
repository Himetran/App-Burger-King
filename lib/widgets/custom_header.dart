import 'package:flutter/material.dart';
import 'menuitem.dart';

class CustomHeader extends StatelessWidget {
  const CustomHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      color: Colors.orange,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          /// LOGO
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Image.asset("assets/images/logo.png", width: 45, height: 45),
          ),

          const Spacer(),

          /// MENU
          Row(
            children: const [
              MenuItem("HỖ TRỢ"),
              SizedBox(width: 20),
              MenuItem("GIỚI THIỆU"),
              SizedBox(width: 20),
              MenuItem("CỬA HÀNG"),
            ],
          ),
        ],
      ),
    );
  }
}
