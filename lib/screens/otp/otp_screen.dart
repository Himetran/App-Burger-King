import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert';

import 'dart:io';

class OtpScreen extends StatefulWidget {
  final String correctOtp;
  final String ho;
  final String ten;
  final String gender;
  final File? image;

  const OtpScreen({
    super.key,
    required this.correctOtp,
    required this.ho,
    required this.ten,
    required this.gender,
    this.image,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otpController = TextEditingController();

  Future<String?> uploadAvatar(File file) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      final ref = FirebaseStorage.instance
          .ref()
          .child("avatars")
          .child("${user!.uid}.jpg");

      final uploadTask = await ref.putFile(file);

      if (uploadTask.state == TaskState.success) {
        return await ref.getDownloadURL();
      } else {
        print("UPLOAD FAILED");
        return null;
      }
    } catch (e) {
      print("UPLOAD ERROR: $e");
      return null;
    }
  }

  void verifyOTP() async {
    if (otpController.text.trim() == widget.correctOtp.trim()) {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      String? avatarBase64;

      /// convert image -> base64
      if (widget.image != null) {
        final bytes = await widget.image!.readAsBytes();
        avatarBase64 = base64Encode(bytes);
      }

      Map<String, dynamic> updateData = {
        "ho": widget.ho,
        "ten": widget.ten,
        "gender": widget.gender,
      };

      /// nếu có avatar thì lưu
      if (avatarBase64 != null) {
        updateData["avatar"] = avatarBase64;
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set(updateData, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật profile thành công")),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("OTP không đúng")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Xác nhận OTP"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 40),

            const Text(
              "Nhập mã OTP đã gửi vào email",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "OTP",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: verifyOTP,
                child: const Text("Xác nhận"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
