import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController hoCtrl = TextEditingController();
  final TextEditingController tenCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController rePassCtrl = TextEditingController();

  bool showPass = false;
  bool showRePass = false;

  String gender = "Nam";

  /// INPUT FIELD
  Widget input(
    TextEditingController ctrl,
    String hint, {
    bool isPassword = false,
    bool show = false,
    VoidCallback? toggle,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        obscureText: isPassword ? !show : false,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade200,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(show ? Icons.visibility : Icons.visibility_off),
                  onPressed: toggle,
                )
              : null,
        ),
      ),
    );
  }

  Future<void> signUp() async {
    try {
      /// CREATE USER FIREBASE AUTH
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailCtrl.text.trim(),
            password: passCtrl.text.trim(),
          );

      final user = credential.user;

      /// SAVE USER INFO FIRESTORE
      await FirebaseFirestore.instance.collection("users").doc(user!.uid).set({
        "ho": hoCtrl.text,
        "ten": tenCtrl.text,
        "email": emailCtrl.text,
        "gender": gender,
        "role": "user",
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đăng ký thành công 🎉")));

      Navigator.pop(context); // quay lại login
    } on FirebaseAuthException catch (e) {
      String message = "Đăng ký thất bại";

      if (e.code == "email-already-in-use") {
        message = "Email đã tồn tại";
      }

      if (e.code == "weak-password") {
        message = "Mật khẩu quá yếu";
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF57C00),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                const SizedBox(height: 10),

                /// LOGO
                Image.asset("assets/images/burger_logo.png", height: 60),

                const SizedBox(height: 10),

                const Text(
                  "BURGER KING",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const Text(
                  '"Have It Your Way"',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 25),

                /// FORM BOX
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xffF57C00),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Form(
                    key: _formKey,
                    autovalidateMode:
                        AutovalidateMode.onUserInteraction, // realtime validate
                    child: Column(
                      children: [
                        /// HỌ - TÊN
                        Row(
                          children: [
                            Expanded(
                              child: input(
                                hoCtrl,
                                "Họ",
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Không được để trống";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: input(
                                tenCtrl,
                                "Tên",
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Không được để trống";
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),

                        /// EMAIL / SĐT
                        input(
                          emailCtrl,
                          "Email hoặc sđt",
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Không được để trống";
                            }

                            if (!RegExp(r'^[0-9]{9,11}$').hasMatch(value) &&
                                !value.contains("@")) {
                              return "Email hoặc số điện thoại không hợp lệ";
                            }

                            return null;
                          },
                        ),

                        /// PASSWORD
                        input(
                          passCtrl,
                          "Mật khẩu",
                          isPassword: true,
                          show: showPass,
                          toggle: () {
                            setState(() => showPass = !showPass);
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Không được để trống";
                            }
                            if (value.length < 6) {
                              return "Ít nhất 6 ký tự";
                            }
                            return null;
                          },
                        ),

                        /// RE-PASSWORD
                        input(
                          rePassCtrl,
                          "Nhập lại mật khẩu",
                          isPassword: true,
                          show: showRePass,
                          toggle: () {
                            setState(() => showRePass = !showRePass);
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Không được để trống";
                            }
                            if (value != passCtrl.text) {
                              return "Mật khẩu không khớp";
                            }
                            return null;
                          },
                        ),

                        /// GENDER
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButton<String>(
                            value: gender,
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: ["Nam", "Nữ"].map((e) {
                              return DropdownMenuItem(value: e, child: Text(e));
                            }).toList(),
                            onChanged: (value) {
                              setState(() => gender = value!);
                            },
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// BUTTON
                        SizedBox(
                          width: 180,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.yellow.shade600,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                signUp();
                              }
                            },
                            child: const Text("Đăng ký"),
                          ),
                        ),

                        const SizedBox(height: 12),

                        /// BACK LOGIN
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Đã có tài khoản",
                            style: TextStyle(
                              color: Colors.white,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
