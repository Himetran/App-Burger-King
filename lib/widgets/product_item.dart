import 'package:flutter/material.dart';

Widget productItem(
  BuildContext context,
  String name,
  String description,
  String price,
  String image,
  VoidCallback onTap,
) {
  return Card(
    elevation: 3,
    margin: const EdgeInsets.all(6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 🖼 IMAGE (FULL, KHÔNG BỊ CẮT)
        Container(
          height: 140,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              image,
              fit: BoxFit.contain,

              /// loading
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },

              /// lỗi ảnh
              errorBuilder: (_, __, ___) {
                return const Icon(Icons.image, size: 40);
              },
            ),
          ),
        ),

        /// 🧾 INFO
        Expanded(
          // 👈 QUAN TRỌNG: fix overflow GridView
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// NAME
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 6),

                /// DESCRIPTION
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),

                const Spacer(), // 👈 đẩy giá + button xuống dưới
                /// PRICE
                Center(
                  child: Text(
                    price,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                /// BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text("Đặt mua"),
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
