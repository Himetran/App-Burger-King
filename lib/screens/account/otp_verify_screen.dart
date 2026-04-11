import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String otp;
  final String newName;

  const OtpVerifyScreen({super.key, required this.otp, required this.newName});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final otpController = TextEditingController();

  void verifyOTP() {
    if (otpController.text.trim() == widget.otp) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lưu thành công ✅")));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lưu thông tin thất bại ❌")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nhập mã PIN")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 40),

            const Text(
              "Nhập mã PIN 6 số đã gửi qua email",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Nhập mã PIN",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(onPressed: verifyOTP, child: const Text("Xác nhận")),
          ],
        ),
      ),
    );
  }
}
