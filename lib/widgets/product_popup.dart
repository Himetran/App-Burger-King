import 'dart:ui';
import 'package:flutter/material.dart';

class ProductPopup extends StatelessWidget {
  final VoidCallback onClose;

  const ProductPopup({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),

      child: Container(
        color: Colors.black.withOpacity(0.3),

        child: Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClose,
                  ),
                ),

                Image.asset("assets/images/burger_new.jpg", height: 150),

                const SizedBox(height: 10),

                const Text(
                  "Sản phẩm mới",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
