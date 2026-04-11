import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../ads/video_ads_screen.dart';
import '../signup_screen.dart';
import 'package:provider/provider.dart';
import '../forgot_password_screen.dart';
import '../admin/admin_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/cart_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool showPass = false;

  /// 🔐 LOGIN FUNCTION
  Future<void> login() async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );

      final uid = credential.user!.uid;

      /// LẤY ROLE
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      final role = doc.data()?["role"] ?? "user";

      /// ADMIN
      if (role == "Admin") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboard()),
        );
      }
      /// USER
      else {
        await context.read<CartProvider>().loadCart();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VideoAdsScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = "Đăng nhập thất bại";

      if (e.code == "user-not-found") {
        message = "Email không tồn tại";
      }

      if (e.code == "wrong-password") {
        message = "Sai mật khẩu";
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF57C00),

      body: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            /// LOGO
            Image.asset("assets/images/logo.png", height: 80),

            const SizedBox(height: 20),

            const Text(
              "BURGER KING",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 40),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Nhập email",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: passController,
              obscureText: !showPass,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Nhập mật khẩu",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),

                /// ICON MẮT
                suffixIcon: IconButton(
                  icon: Icon(
                    showPass ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      showPass = !showPass;
                    });
                  },
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ForgotPasswordScreen()),
                );
              },
              child: const Text(
                "Quên mật khẩu?",
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 30),

            /// LOGIN BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.yellow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
              ),
              onPressed: login,
              child: const Text("Đăng nhập"),
            ),

            const SizedBox(height: 15),

            /// SIGNUP
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen()),
                );
              },
              child: const Text(
                "Tạo tài khoản mới",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
