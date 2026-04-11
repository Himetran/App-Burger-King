import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  // BK Color Palette
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7);
  static const Color bkBrown = Color(0xFF502314);

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  String? categoryId;
  String? categoryName;
  String status = "active";
  bool isSubmitting = false;
  bool isFormValid() {
    return nameController.text.isNotEmpty &&
        priceController.text.isNotEmpty &&
        categoryId != null;
  }

  Future addProduct() async {
    if (nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập đầy đủ thông tin bắt buộc!"),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    // Logic giữ nguyên: lấy order lớn nhất
    final snapshot = await FirebaseFirestore.instance
        .collection("products")
        .orderBy("order", descending: true)
        .limit(1)
        .get();

    int nextOrder = 1;
    if (snapshot.docs.isNotEmpty) {
      nextOrder = snapshot.docs.first["order"] + 1;
    }

    await FirebaseFirestore.instance.collection("products").add({
      "name": nameController.text,
      "description": descriptionController.text,
      "price": int.tryParse(priceController.text) ?? 0,
      "image": imageController.text,
      "categoryId": categoryId,
      "categoryName": categoryName,
      "status": status,
      "sold": 0,
      "rating": 0,
      "order": nextOrder,
      "createdAt": Timestamp.now(),
    });

    if (mounted) Navigator.pop(context);
  }

  // Widget dùng chung cho các ô nhập liệu
  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: bkBrown,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite,
      appBar: AppBar(
        title: const Text(
          "THÊM MÓN MỚI",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkWhite),
        ),
        backgroundColor: bkBrown,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: bkWhite),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Preview Ảnh Sản Phẩm
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: bkBrown.withOpacity(0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: imageController.text.isNotEmpty
                    ? Image.network(
                        imageController.text,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.fastfood, size: 50, color: bkOrange),
                          SizedBox(height: 8),
                          Text(
                            "Chưa có ảnh preview",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
              ),
            ),

            _buildInputLabel("Tên sản phẩm"),
            _buildTextField(
              nameController,
              "Vd: Whopper Burger...",
              Icons.edit,
            ),

            _buildInputLabel("Mô tả"),
            _buildTextField(
              descriptionController,
              "Nhập mô tả món ăn...",
              Icons.notes,
              maxLines: 3,
            ),

            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildInputLabel("Giá bán (VND)"),
                      _buildTextField(
                        priceController,
                        "89000",
                        Icons.payments,
                        isNumber: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _buildInputLabel("Trạng thái"),
                      _buildDropdownStatus(),
                    ],
                  ),
                ),
              ],
            ),

            _buildInputLabel("Link hình ảnh"),
            _buildTextField(
              imageController,
              "https://...",
              Icons.link,
              onChanged: (v) => setState(() {}),
            ),

            _buildInputLabel("Danh mục thực đơn"),
            _buildCategoryDropdown(),

            const SizedBox(height: 40),

            // Nút Thêm sản phẩm
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: (isSubmitting || !isFormValid()) ? null : addProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bkRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 4,
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "XÁC NHẬN THÊM MÓN",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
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

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: bkBrown.withOpacity(0.5)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
    );
  }

  Widget _buildDropdownStatus() {
    return DropdownButtonFormField<String>(
      value: status,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
      items: const [
        DropdownMenuItem(value: "active", child: Text("Đang bán")),
        DropdownMenuItem(value: "out_of_stock", child: Text("Tạm hết")),
        DropdownMenuItem(value: "hidden", child: Text("Ẩn món")),
      ],
      onChanged: (v) => status = v!,
    );
  }

  Widget _buildCategoryDropdown() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection("categories").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const LinearProgressIndicator(color: bkOrange);
        final cats = snapshot.data!.docs;

        return DropdownButtonFormField(
          hint: const Text("Chọn danh mục"),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
          items: cats.map((doc) {
            return DropdownMenuItem(value: doc.id, child: Text(doc["name"]));
          }).toList(),
          onChanged: (v) {
            final cate = cats.firstWhere((e) => e.id == v);
            categoryId = v as String;
            categoryName = cate["name"];
          },
        );
      },
    );
  }
}
