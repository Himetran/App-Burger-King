import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageCategories extends StatefulWidget {
  const ManageCategories({super.key});

  @override
  State<ManageCategories> createState() => _ManageCategoriesState();
}

class _ManageCategoriesState extends State<ManageCategories> {
  // BK Color Palette
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7); // Màu kem giấy gói đặc trưng
  static const Color bkBrown = Color(0xFF502314);

  final nameController = TextEditingController();
  final imageController = TextEditingController();
  final orderController = TextEditingController();

  // GIỮ NGUYÊN LOGIC: addCategory
  Future addCategory() async {
    if (nameController.text.isEmpty ||
        imageController.text.isEmpty ||
        orderController.text.isEmpty)
      return;
    int order = int.tryParse(orderController.text) ?? 0;
    final check = await FirebaseFirestore.instance
        .collection("categories")
        .where("order", isEqualTo: order)
        .get();

    if (check.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Thứ tự này đã tồn tại"),
          backgroundColor: bkRed,
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("categories").add({
      "name": nameController.text,
      "icon": imageController.text,
      "order": order,
      "createdAt": FieldValue.serverTimestamp(),
    });

    _clearControllers();
    if (mounted) Navigator.pop(context);
  }

  // GIỮ NGUYÊN LOGIC: deleteCategory
  Future deleteCategory(String id) async {
    final productCheck = await FirebaseFirestore.instance
        .collection("products")
        .where("categoryId", isEqualTo: id)
        .limit(1)
        .get();

    if (productCheck.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Danh mục đang có sản phẩm, không thể xóa"),
          backgroundColor: bkRed,
        ),
      );
      return;
    }
    await FirebaseFirestore.instance.collection("categories").doc(id).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Đã xóa danh mục"),
        backgroundColor: bkBrown,
      ),
    );
  }

  void _clearControllers() {
    nameController.clear();
    imageController.clear();
    orderController.clear();
  }

  // UI: Form BottomSheet chuyên nghiệp
  void _showCategoryForm({String? id, Map? data}) {
    final isEdit = id != null;
    if (isEdit) {
      nameController.text = data!["name"];
      imageController.text = data["icon"];
      orderController.text = data["order"].toString();
    } else {
      _clearControllers();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 25,
            left: 25,
            right: 25,
          ),
          decoration: const BoxDecoration(
            color: bkWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: bkBrown.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isEdit ? "CHỈNH SỬA" : "THÊM DANH MỤC",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: bkBrown,
                  ),
                ),
                const SizedBox(height: 25),
                _buildTextField(
                  nameController,
                  "Tên danh mục",
                  Icons.restaurant_menu,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  imageController,
                  "URL Hình ảnh",
                  Icons.image_search,
                  onChanged: (v) => setModalState(() {}),
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  orderController,
                  "Thứ tự hiển thị",
                  Icons.sort,
                  isNumber: true,
                ),
                const SizedBox(height: 20),

                // Image Preview
                if (imageController.text.isNotEmpty)
                  Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: bkOrange, width: 2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.network(
                        imageController.text,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, color: bkRed),
                      ),
                    ),
                  ),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bkRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: isEdit
                        ? () async {
                            await FirebaseFirestore.instance
                                .collection("categories")
                                .doc(id)
                                .update({
                                  "name": nameController.text,
                                  "icon": imageController.text,
                                  "order": int.parse(orderController.text),
                                });
                            Navigator.pop(context);
                          }
                        : addCategory,
                    child: Text(
                      isEdit ? "CẬP NHẬT" : "TẠO NGAY",
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: onChanged,
      style: const TextStyle(color: bkBrown, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: bkBrown),
        prefixIcon: Icon(icon, color: bkOrange),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite,
      appBar: AppBar(
        title: const Text(
          "MANAGE CATEGORIES",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: bkWhite,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: bkBrown,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: bkWhite),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryForm(),
        backgroundColor: bkOrange,
        icon: const Icon(Icons.add_circle, color: bkWhite),
        label: const Text(
          "DANH MỤC MỚI",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkWhite),
        ),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("categories")
            .orderBy("order")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator(color: bkRed));
          final categories = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final doc = categories[index];
              final data = doc.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: bkBrown.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  leading: Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: bkWhite,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: bkOrange.withOpacity(0.3)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        data["icon"],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.fastfood, color: bkOrange),
                      ),
                    ),
                  ),
                  title: Text(
                    data["name"].toString().toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: bkBrown,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: bkOrange,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          "ORDER: ${data["order"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_square, color: Colors.blue),
                        onPressed: () =>
                            _showCategoryForm(id: doc.id, data: data),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_forever_rounded,
                          color: bkRed,
                        ),
                        onPressed: () => _confirmDelete(doc.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bkWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "XÓA DANH MỤC?",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkBrown),
        ),
        content: const Text(
          "Hành động này sẽ xóa vĩnh viễn danh mục này khỏi hệ thống.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "HỦY",
              style: TextStyle(color: bkBrown, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bkRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              deleteCategory(id);
              Navigator.pop(context);
            },
            child: const Text(
              "XÁC NHẬN XÓA",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
