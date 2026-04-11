import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:math';

import '../../services/email_service.dart';
import '../otp/otp_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final hoController = TextEditingController();
  final tenController = TextEditingController();

  String gender = "Nam";
  File? image;
  String? avatarUrl;

  final picker = ImagePicker();

  // BURGER KING COLOR PALETTE
  static const Color bkOrange = Color(0xFFF17B00);
  static const Color bkCream = Color(0xFFFDF8F2);
  static const Color bkDark = Color(0xFF502314);

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    final data = doc.data();
    setState(() {
      hoController.text = data?["ho"] ?? "";
      tenController.text = data?["ten"] ?? "";
      gender = data?["gender"] ?? "Nam";
      avatarUrl = data?["avatar"];
    });
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;
    setState(() {
      image = File(picked.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: bkCream,
      appBar: AppBar(
        title: const Text(
          "CHỈNH SỬA HỒ SƠ",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: bkDark,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: bkDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const SizedBox(height: 20),

            /// AVATAR EDIT SECTION
            Center(
              child: GestureDetector(
                onTap: pickImage,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 10),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: bkCream,
                        backgroundImage: image != null
                            ? FileImage(image!)
                            : (avatarUrl != null
                                  ? MemoryImage(base64Decode(avatarUrl!))
                                  : null),
                        child: (image == null && avatarUrl == null)
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: bkOrange,
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: bkOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            /// INPUT FIELDS
            _buildTextField(hoController, "Họ", Icons.person_outline),
            const SizedBox(height: 20),
            _buildTextField(tenController, "Tên", Icons.badge_outlined),
            const SizedBox(height: 20),

            // EMAIL FIELD (READ ONLY)
            TextField(
              enabled: false,
              controller: TextEditingController(text: user?.email ?? ""),
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Colors.grey,
                ),
                filled: true,
                fillColor: Colors.black.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// GENDER DROPDOWN
            DropdownButtonFormField<String>(
              value: gender,
              dropdownColor: Colors.white,
              decoration: InputDecoration(
                labelText: "Giới tính",
                prefixIcon: const Icon(Icons.wc_rounded, color: bkOrange),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                "Nam",
                "Nữ",
                "Khác",
              ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (value) => setState(() => gender = value!),
            ),

            const SizedBox(height: 40),

            /// SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: bkOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => onSave(context, user!.email!),
                child: const Text(
                  "LƯU THAY ĐỔI",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper widget cho TextField
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      cursorColor: bkOrange,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: bkOrange),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: bkOrange, width: 2),
        ),
      ),
    );
  }

  void onSave(BuildContext context, String email) async {
    String otp = (100000 + Random().nextInt(900000)).toString();
    bool success = await EmailService.sendOTP(email, otp);

    if (success) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            correctOtp: otp,
            ho: hoController.text,
            ten: tenController.text,
            gender: gender,
            image: image,
          ),
        ),
      );
    }
  }
}
