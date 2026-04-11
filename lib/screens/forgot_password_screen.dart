import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  bool isLoading = false;

  // BURGER KING COLOR PALETTE
  static const Color bkOrange = Color(0xFFF17B00);
  static const Color bkCream = Color(0xFFFDF8F2);
  static const Color bkDark = Color(0xFF502314);

  Future<void> sendReset() async {
    String email = emailController.text.trim();
    RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Email không hợp lệ",
            style: TextStyle(fontFamily: 'Flame'),
          ),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await AuthService().resetPassword(email);
      if (!context.mounted) return;

      _showSuccessDialog();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }

    setState(() => isLoading = false);
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: const Text(
          "KIỂM TRA EMAIL",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkDark),
        ),
        content: const Text(
          "Link đổi mật khẩu đã được gửi. Vui lòng kiểm tra hòm thư của bạn.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              "ĐỒNG Ý",
              style: TextStyle(color: bkOrange, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkCream,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: bkDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            const SizedBox(height: 40),

            // ICON NHẤN NHÁ
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: bkOrange.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 80,
                color: bkOrange,
              ),
            ),

            const SizedBox(height: 30),

            // TIÊU ĐỀ
            const Text(
              "QUÊN MẬT KHẨU?",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: bkDark,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "Đừng lo lắng! Hãy nhập email của bạn bên dưới để nhận hướng dẫn khôi phục mật khẩu.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
            ),

            const SizedBox(height: 40),

            // INPUT FIELD
            TextField(
              controller: emailController,
              cursorColor: bkOrange,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Email của bạn",
                prefixIcon: const Icon(Icons.email_outlined, color: bkOrange),
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: bkOrange, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // NÚT GỬI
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
                onPressed: isLoading ? null : sendReset,
                child: isLoading
                    ? const SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : const Text(
                        "GỬI YÊU CẦU",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // QUAY LẠI ĐĂNG NHẬP
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Quay lại đăng nhập",
                style: TextStyle(color: bkDark, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
