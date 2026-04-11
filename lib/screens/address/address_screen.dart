import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_address_screen.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Màu nền xám nhạt hiện đại
      appBar: AppBar(
        title: const Text(
          "Địa chỉ của tôi",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.orange.shade700,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("addresses")
            .where("userId", isEqualTo: user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = docs[index];
              final bool isDefault = data["isDefault"] ?? false;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: isDefault
                      ? Border.all(color: Colors.orange.shade300, width: 1.5)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Name & Default Tag
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 20,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            data["name"],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const Spacer(),
                          if (isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "Mặc định",
                                style: TextStyle(
                                  color: Colors.orange.shade800,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Phone Row
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 18,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            data["phone"],
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 24, thickness: 0.8),

                      // Address Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              data["address"],
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                height: 1.4,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Nút thiết lập mặc định (chỉ hiện nếu không phải mặc định)
                          if (!isDefault)
                            TextButton.icon(
                              onPressed: () => _setAsDefault(user.uid, data.id),
                              icon: const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                              ),
                              label: const Text("Thiết lập mặc định"),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.blue,
                              ),
                            ),

                          const Spacer(),

                          // Nút sửa
                          IconButton(
                            onPressed: () => _navigateToEdit(context, data),
                            icon: const Icon(
                              Icons.edit_note,
                              color: Colors.blueGrey,
                            ),
                            tooltip: "Chỉnh sửa",
                          ),

                          // Nút xóa
                          IconButton(
                            onPressed: () => _deleteAddress(data.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            tooltip: "Xóa địa chỉ",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddAddressScreen()),
          );
        },
        backgroundColor: Colors.orange.shade700,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Thêm địa chỉ mới",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // --- Logic Functions (Giữ nguyên logic của bạn) ---

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            "Bạn chưa có địa chỉ nào",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text("Hãy thêm địa chỉ để nhận hàng nhanh hơn"),
        ],
      ),
    );
  }

  Future<void> _setAsDefault(String userId, String docId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("addresses")
        .where("userId", isEqualTo: userId)
        .get();

    for (var doc in snapshot.docs) {
      await FirebaseFirestore.instance
          .collection("addresses")
          .doc(doc.id)
          .update({"isDefault": false});
    }

    await FirebaseFirestore.instance.collection("addresses").doc(docId).update({
      "isDefault": true,
    });
  }

  void _deleteAddress(String docId) {
    FirebaseFirestore.instance.collection("addresses").doc(docId).delete();
  }

  void _navigateToEdit(BuildContext context, DocumentSnapshot data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddAddressScreen(
          docId: data.id,
          name: data["name"],
          phone: data["phone"],
          address: data["address"],
        ),
      ),
    );
  }
}
