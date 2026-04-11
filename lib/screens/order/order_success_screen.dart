import 'package:flutter/material.dart';
import 'order_history_screen.dart';
import '../../utils/money_format.dart';

class OrderSuccessScreen extends StatelessWidget {
  final int total;

  const OrderSuccessScreen({super.key, required this.total});

  // BURGER KING COLOR PALETTE
  static const Color bkOrange = Color(0xFFF17B00); // Cam chủ đạo
  static const Color bkCream = Color(0xFFFDF8F2); // Nền kem nhạt chuyên nghiệp
  static const Color bkDark = Color(0xFF502314); // Nâu đậm cho chữ/icon nhấn

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkCream, // Sử dụng nền kem thay vì trắng tinh
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ICON VỚI HIỆU ỨNG ĐỔ BÓNG NHẸ
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: bkOrange.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: bkOrange,
                size: 100,
              ),
            ),

            const SizedBox(height: 40),

            // TIÊU ĐỀ ĐẬM CHẤT BURGER KING
            const Text(
              "THANH TOÁN THÀNH CÔNG!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: bkDark,
                fontSize: 26,
                fontWeight: FontWeight.w900, // Font siêu đậm
                letterSpacing: 1.1,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              "Đơn hàng của bạn đã được tiếp nhận.\nChúng tôi sẽ giao hàng sớm nhất có thể!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF85776E),
                fontSize: 15,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            // HIỂN THỊ TỔNG TIỀN TRONG CARD TRẮNG
            Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: bkOrange.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Tổng thanh toán: ",
                    style: TextStyle(
                      color: bkDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formatMoney(total),
                    style: const TextStyle(
                      color: bkOrange,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            // NÚT XEM ĐƠN HÀNG (CAM CHỦ ĐẠO)
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: bkOrange,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shadowColor: bkOrange.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryScreen(),
                    ),
                  );
                },
                child: const Text(
                  "XEM ĐƠN HÀNG",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // NÚT TIẾP TỤC MUA SẮM (VIỀN NÂU NHẸ)
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: bkDark, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text(
                  "TIẾP TỤC MUA SẮM",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: bkDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
