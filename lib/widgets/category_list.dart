import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryList extends StatelessWidget {
  final List<Category> categories;
  final int selectedIndex;
  final Function(int) onSelect;

  const CategoryList({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120, // Tăng nhẹ chiều cao để không bị cắt chữ
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = index == selectedIndex;

          return GestureDetector(
            onTap: () => onSelect(index),
            child: Container(
              width: 90, // Cố định chiều rộng để các item đều nhau
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Phần hình ảnh tròn có viền
                  Container(
                    width: 70,
                    height: 70,
                    padding: const EdgeInsets.all(
                      2,
                    ), // Khoảng hở giữa viền và ảnh
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.orange : Colors.grey.shade300,
                        width: selected ? 3 : 1, // Viền đậm hơn khi chọn
                      ),
                      color: Colors.white,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [],
                    ),
                    child: ClipOval(
                      child: Image.network(
                        category.icon,
                        fit: BoxFit.cover, // Để ảnh lấp đầy hình tròn
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.fastfood),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Phần chữ danh mục
                  Text(
                    category.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13,
                      color: selected ? Colors.orange : Colors.black,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
