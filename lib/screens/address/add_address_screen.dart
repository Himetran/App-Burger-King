import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/address_dropdown.dart';

class AddAddressScreen extends StatefulWidget {
  final String? docId;
  final String? name;
  final String? phone;
  final String? address;

  const AddAddressScreen({
    super.key,
    this.docId,
    this.name,
    this.phone,
    this.address,
  });

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final detailController = TextEditingController();

  String? selectedProvince;
  String? selectedDistrict;
  String? selectedWard;

  @override
  void initState() {
    super.initState();
    if (widget.name != null) {
      nameController.text = widget.name!;
      phoneController.text = widget.phone!;
      // Lưu ý: Logic tách fullAddress cũ ra lại các dropdown cần xử lý chuỗi phức tạp,
      // nên ở đây giữ nguyên logic khởi tạo của bạn.
    }
  }

  void saveAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    // Kiểm tra số điện thoại
    if (phoneController.text.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Số điện thoại không hợp lệ")),
      );
      return;
    }

    if (selectedProvince == null ||
        selectedDistrict == null ||
        selectedWard == null ||
        detailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập đầy đủ địa chỉ"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    String fullAddress =
        "${detailController.text}, $selectedWard, $selectedDistrict, $selectedProvince";

    if (widget.docId == null) {
      await FirebaseFirestore.instance.collection("addresses").add({
        "userId": user!.uid,
        "name": nameController.text,
        "phone": phoneController.text,

        "province": selectedProvince,
        "district": selectedDistrict,
        "ward": selectedWard,
        "detail": detailController.text,

        "address": fullAddress,
        "isDefault": false,
        "createdAt": FieldValue.serverTimestamp(),
      });
    } else {
      await FirebaseFirestore.instance
          .collection("addresses")
          .doc(widget.docId)
          .update({
            "name": nameController.text,
            "phone": phoneController.text,
            "address": fullAddress,
          });
    }

    Navigator.pop(context);
  }

  // Widget hỗ trợ tạo tiêu đề nhóm
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Tùy chỉnh InputDecoration dùng chung
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.orange, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.orange, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        title: Text(
          widget.docId == null ? "Thêm địa chỉ mới" : "Chỉnh sửa địa chỉ",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange.shade700,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("THÔNG TIN LIÊN HỆ"),
            TextField(
              controller: nameController,
              decoration: _buildInputDecoration(
                "Tên người nhận",
                Icons.person_outline,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: _buildInputDecoration(
                "Số điện thoại",
                Icons.phone_android_outlined,
              ),
            ),

            const SizedBox(height: 20),
            _buildSectionTitle("ĐỊA CHỈ NHẬN HÀNG"),

            AddressDropdown(
              onChanged: (province, district, ward) {
                setState(() {
                  selectedProvince = province;
                  selectedDistrict = district;
                  selectedWard = ward;
                });
              },
            ),

            const SizedBox(height: 15),
            TextField(
              controller: detailController,
              maxLines: 2,
              decoration: _buildInputDecoration(
                "Số nhà, tên đường...",
                Icons.home_outlined,
              ),
            ),
            const SizedBox(height: 40),

            // Nút lưu thiết kế mới
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  colors: [Colors.orange.shade700, Colors.orange.shade400],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: saveAddress,
                child: const Text(
                  "LƯU ĐỊA CHỈ",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    detailController.dispose();
    super.dispose();
  }
}
