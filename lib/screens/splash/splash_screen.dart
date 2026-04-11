import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../login/login_screen.dart';
import '../main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // BK Color Palette
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkBrown = Color(0xFF502314);
  static const Color bkWhite = Color(0xFFF5EBD7);

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {
    // Tăng thời gian delay một chút để người dùng kịp ngắm logo xịn
    await Future.delayed(const Duration(seconds: 3));

    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Sử dụng Gradient để giao diện có chiều sâu hơn
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bkBrown, Color(0xFF3D1B0F)], // Nâu đậm sang trọng
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Trang trí các hình tròn mờ phía sau tạo điểm nhấn
            Positioned(
              top: -100,
              right: -50,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: bkOrange.withOpacity(0.05),
              ),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. LOGO BOX
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: bkWhite,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: bkOrange.withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fastfood_rounded,
                    size: 80,
                    color: bkRed, // Icon đỏ trên nền trắng ngà chuẩn BK
                  ),
                ),

                const SizedBox(height: 30),

                // 2. BRAND NAME
                const Text(
                  "BURGER KING",
                  style: TextStyle(
                    fontSize: 32,
                    color: bkWhite,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontFamily: 'Roboto', // Hoặc font chữ mập nếu bạn đã cài
                  ),
                ),

                Text(
                  "HAVE IT YOUR WAY",
                  style: TextStyle(
                    fontSize: 12,
                    color: bkOrange.withOpacity(0.8),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),

                const SizedBox(height: 60),

                // 3. LOADING INDICATOR
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: bkOrange,
                    strokeWidth: 5,
                  ),
                ),
              ],
            ),

            // 4. FOOTER TEXT
            Positioned(
              bottom: 40,
              child: Text(
                "© 2026 Burger King Corporation",
                style: TextStyle(
                  color: bkWhite.withOpacity(0.3),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
