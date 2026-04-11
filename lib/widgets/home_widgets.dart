import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

Widget bannerSlider() {
  return CarouselSlider(
    options: CarouselOptions(height: 160, autoPlay: true, viewportFraction: 1),
    items:
        [
          "assets/images/banner1.png",
          "assets/images/banner2.png",
          "assets/images/banner3.png",
        ].map((path) {
          return Image.asset(path, fit: BoxFit.cover, width: double.infinity);
        }).toList(),
  );
}

/// CATEGORY ITEM
Widget categoryItem(String name, IconData icon) {
  return Column(
    children: [
      CircleAvatar(
        radius: 24,
        backgroundColor: Colors.white,
        child: Icon(icon, color: Colors.orange, size: 24),
      ),
      const SizedBox(height: 4),
      Text(name, style: const TextStyle(fontSize: 12)),
    ],
  );
}

/// PRODUCT ITEM
Widget productItem(
  BuildContext context,
  String name,
  String price,
  Function(Offset) onAdd,
) {
  return Card(
    elevation: 3,
    margin: const EdgeInsets.all(4),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: Image.asset(
              "assets/images/burger.png",
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                price,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              /// BUTTON
              InkWell(
                onTap: () {
                  final box = context.findRenderObject() as RenderBox;
                  final position = box.localToGlobal(Offset.zero);

                  onAdd(position); // 👈 truyền vị trí ra ngoài
                },
                borderRadius: BorderRadius.circular(5),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Text(
                    "Đặt mua",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
