import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminStats extends StatelessWidget {
  const AdminStats({super.key});

  // BK Color Palette chuẩn
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7);
  static const Color bkBrown = Color(0xFF502314);

  // Giữ nguyên Logic: Stream đếm số lượng tài liệu
  Stream<int> countCollection(String name) {
    return FirebaseFirestore.instance
        .collection(name)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Widget hiển thị thẻ thống kê phong cách BK
  Widget _buildStatCard({
    required String title,
    required Stream<int> stream,
    required IconData icon,
    required Color color,
  }) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final value = snapshot.data ?? 0;
        final bool isLoading =
            snapshot.connectionState == ConnectionState.waiting;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: bkBrown.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: bkBrown.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Icon chìm phía sau
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(icon, size: 90, color: color.withOpacity(0.05)),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(height: 10),
                    isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: bkBrown,
                            ),
                          )
                        : Text(
                            "$value",
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: bkBrown,
                            ),
                          ),
                    Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: bkBrown.withOpacity(0.6),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite,
      appBar: AppBar(
        title: const Text(
          "DASHBOARD STATS",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: bkWhite,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: bkBrown,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: bkWhite),
          onPressed: () => Navigator.pop(context),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "TỔNG QUAN HỆ THỐNG",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: bkBrown,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: bkRed,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 25),

            // Grid 2 cột
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9,
              children: [
                _buildStatCard(
                  title: "Sản phẩm",
                  stream: countCollection("products"),
                  icon: Icons.fastfood_rounded,
                  color: bkOrange,
                ),
                _buildStatCard(
                  title: "Danh mục",
                  stream: countCollection("categories"),
                  icon: Icons.grid_view_rounded,
                  color: Colors.teal,
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 170,
              width: double.infinity,
              child: _buildStatCard(
                title: "Tổng số đơn hàng đã nhận",
                stream: countCollection("orders"),
                icon: Icons.receipt_long_rounded,
                color: bkRed,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "TRẠNG THÁI VẬN HÀNH",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: bkBrown,
              ),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: bkBrown.withOpacity(0.05), blurRadius: 20),
                ],
              ),
              child: Column(
                children: [
                  _buildStatusRow("Đơn hàng mới", 0.75, bkOrange),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Divider(thickness: 1),
                  ),
                  _buildStatusRow("Đã giao thành công", 0.92, Colors.green),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Divider(thickness: 1),
                  ),
                  _buildStatusRow("Tỉ lệ hủy đơn", 0.08, bkRed),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: bkBrown,
                fontSize: 14,
              ),
            ),
            Text(
              "${(progress * 100).toInt()}%",
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: bkWhite,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 10,
          ),
        ),
      ],
    );
  }
}
