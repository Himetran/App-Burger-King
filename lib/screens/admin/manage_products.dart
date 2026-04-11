import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_product_page.dart';
// Giả sử bạn có trang quản lý category riêng, nếu chưa có hãy đổi tên class bên dưới
// import 'manage_categories_page.dart';

class ManageProducts extends StatefulWidget {
  const ManageProducts({super.key});

  @override
  State<ManageProducts> createState() => _ManageProductsState();
}

class _ManageProductsState extends State<ManageProducts> {
  // BK Color Palette
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7);
  static const Color bkBrown = Color(0xFF502314);

  String search = "";
  String selectedCategory = "all";
  String sort = "name";

  String formatPrice(num price) {
    return price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ".",
    );
  }

  // UI Reusable TextField for Dialog
  Widget _buildDialogTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label.toUpperCase(),
          labelStyle: const TextStyle(
            color: bkBrown,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          prefixIcon: Icon(icon, color: bkOrange, size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  void deleteProduct(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text(
          "XÁC NHẬN XÓA?",
          style: TextStyle(fontWeight: FontWeight.w900, color: bkBrown),
        ),
        content: const Text(
          "Món ăn này sẽ được gỡ bỏ khỏi thực đơn vĩnh viễn.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("HỦY", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bkRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection("products")
                  .doc(id)
                  .delete();
              Navigator.pop(context);
            },
            child: const Text(
              "XÓA NGAY",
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

  void editProduct(String id, Map data) {
    final name = TextEditingController(text: data["name"] ?? "");
    final description = TextEditingController(text: data["description"] ?? "");
    final price = TextEditingController(text: (data["price"] ?? 0).toString());
    final image = TextEditingController(text: data["image"] ?? "");
    String status = data["status"] ?? "active";
    // Lấy category hiện tại của sản phẩm
    String categoryId = data["categoryId"] ?? "";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bkWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          title: const Text(
            "CẬP NHẬT MÓN ĂN",
            style: TextStyle(fontWeight: FontWeight.w900, color: bkBrown),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField(name, "Tên món", Icons.fastfood),

                  // ĐOẠN STREAMBUILDER CHỌN CATEGORY ĐÃ QUAY LẠI ĐÂY
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("categories")
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return const LinearProgressIndicator();

                        final cats = snapshot.data!.docs;

                        return DropdownButtonFormField<String>(
                          value: categoryId.isEmpty ? null : categoryId,
                          decoration: InputDecoration(
                            labelText: "DANH MỤC",
                            labelStyle: const TextStyle(
                              color: bkBrown,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            prefixIcon: const Icon(
                              Icons.category,
                              color: bkOrange,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          hint: const Text(
                            "Chọn danh mục",
                            style: TextStyle(fontSize: 14),
                          ),
                          items: cats.map((doc) {
                            return DropdownMenuItem(
                              value: doc.id,
                              child: Text(
                                doc["name"],
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setDialogState(() {
                              categoryId = v!;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  _buildDialogTextField(
                    description,
                    "Mô tả",
                    Icons.subject,
                    maxLines: 2,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDialogTextField(
                          price,
                          "Giá",
                          Icons.payments,
                          isNumber: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: status,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                  value: "active",
                                  child: Text(
                                    "Đang bán",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: "out_of_stock",
                                  child: Text(
                                    "Hết hàng",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: "hidden",
                                  child: Text(
                                    "Ẩn món",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setDialogState(() => status = v!),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildDialogTextField(
                    image,
                    "Link ảnh",
                    Icons.link,
                    onChanged: (v) => setDialogState(() {}),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("HỦY", style: TextStyle(color: bkBrown)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: bkOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("products")
                    .doc(id)
                    .update({
                      "name": name.text,
                      "description": description.text,
                      "price": int.tryParse(price.text) ?? 0,
                      "image": image.text,
                      "status": status,
                      "categoryId": categoryId, // Lưu lại category mới
                    });
                Navigator.pop(context);
              },
              child: const Text(
                "LƯU THAY ĐỔI",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List filterProducts(List docs) {
    List list = docs;
    if (selectedCategory != "all") {
      list = list
          .where((e) => (e.data() as Map)["categoryId"] == selectedCategory)
          .toList();
    }
    if (search.isNotEmpty) {
      list = list
          .where(
            (e) => (e.data() as Map)["name"].toString().toLowerCase().contains(
              search,
            ),
          )
          .toList();
    }
    list.sort((a, b) {
      if (sort == "price") {
        return ((a.data() as Map)["price"] ?? 0).compareTo(
          (b.data() as Map)["price"] ?? 0,
        );
      }
      return (a.data() as Map)["name"].toString().compareTo(
        (b.data() as Map)["name"].toString(),
      );
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite,
      appBar: AppBar(
        title: const Text(
          "QUẢN LÝ THỰC ĐƠN",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: bkWhite,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: bkBrown,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: bkWhite),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // NÚT QUẢN LÝ CATEGORY ĐÃ QUAY TRỞ LẠI
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: const Icon(Icons.category_rounded, color: bkOrange),
              tooltip: "Quản lý danh mục",
              onPressed: () {
                // Điều hướng tới trang Category của bạn ở đây
                // Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageCategories()));
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
            decoration: const BoxDecoration(
              color: bkBrown,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => search = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: "Tìm tên món ăn...",
                    prefixIcon: const Icon(Icons.search, color: bkOrange),
                    filled: true,
                    fillColor: bkWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("categories")
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const SizedBox();
                          final cats = snapshot.data!.docs;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedCategory,
                                dropdownColor: bkBrown,
                                icon: const Icon(
                                  Icons.filter_alt,
                                  color: bkOrange,
                                  size: 20,
                                ),
                                isExpanded: true,
                                items: [
                                  const DropdownMenuItem(
                                    value: "all",
                                    child: Text(
                                      "Tất cả danh mục",
                                      style: TextStyle(
                                        color: bkWhite,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  ...cats.map(
                                    (doc) => DropdownMenuItem(
                                      value: doc.id,
                                      child: Text(
                                        doc["name"],
                                        style: const TextStyle(
                                          color: bkWhite,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => selectedCategory = v!),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Nút Sort
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: sort,
                            dropdownColor: bkBrown,
                            icon: const Icon(Icons.swap_vert, color: bkOrange),
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: "name",
                                child: Text(
                                  "Tên A-Z",
                                  style: TextStyle(
                                    color: bkWhite,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: "price",
                                child: Text(
                                  "Giá bán",
                                  style: TextStyle(
                                    color: bkWhite,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) => setState(() => sort = v!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("products")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(
                    child: CircularProgressIndicator(color: bkOrange),
                  );
                final docs = filterProducts(snapshot.data!.docs);

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final p = docs[i].data() as Map<String, dynamic>;
                    final status = p["status"] ?? "active";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      height: 115,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: bkBrown.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(25),
                            ),
                            child: Image.network(
                              p["image"] ?? "",
                              width: 115,
                              height: 115,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 115,
                                color: Colors.grey[100],
                                child: const Icon(
                                  Icons.fastfood,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p["name"].toString().toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: bkBrown,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "${formatPrice(p["price"])}đ",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: bkRed,
                                          fontSize: 17,
                                        ),
                                      ),
                                      _buildStatusBadge(status),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 50,
                            decoration: BoxDecoration(
                              color: bkBrown.withOpacity(0.04),
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(25),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_note_rounded,
                                    color: Colors.blue,
                                    size: 26,
                                  ),
                                  onPressed: () => editProduct(docs[i].id, p),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: bkRed,
                                    size: 24,
                                  ),
                                  onPressed: () => deleteProduct(docs[i].id),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProductPage()),
        ),
        backgroundColor: bkOrange,
        icon: const Icon(Icons.add_circle, color: Colors.white),
        label: const Text(
          "THÊM MÓN",
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.green;
    String text = "Đang bán";
    if (status == "out_of_stock") {
      color = bkOrange;
      text = "Hết hàng";
    } else if (status == "hidden") {
      color = Colors.grey;
      text = "Đã ẩn";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}
