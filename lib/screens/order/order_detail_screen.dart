import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  // BURGER KING COLOR PALETTE
  static const Color bkOrange = Color(0xFFF17B00);
  static const Color bkCream = Color(0xFFFDF8F2);
  static const Color bkDark = Color(0xFF502314);

  String priceFormat(int price) {
    final f = NumberFormat("#,###", "vi_VN");
    return "${f.format(price).replaceAll(",", ".")} ₫";
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'đang xử lý':
        return Colors.blue;
      case 'đang giao':
        return Colors.orange;
      case 'thành công':
        return Colors.green;
      case 'đã hủy':
        return Colors.red;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkCream,
      appBar: AppBar(
        title: const Text(
          "Chi tiết đơn hàng",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: bkOrange,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: bkOrange),
            );
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Không tìm thấy đơn hàng"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          List items = data["items"] ?? [];
          final status = data["status"] ?? "Chưa xác định";
          final paymentMethod = data["paymentMethod"] ?? "COD";
          final createdAt = data["createdAt"];

          String orderTime = createdAt != null
              ? DateFormat("dd/MM/yyyy HH:mm").format(createdAt.toDate())
              : "--:--";

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SECTION 1: TRẠNG THÁI
                      _buildInfoCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Mã đơn: #${orderId.substring(0, 6).toUpperCase()}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                    color: bkDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  orderTime,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            _buildStatusBadge(status),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // SECTION 2: THÔNG TIN KHÁCH HÀNG
                      _buildInfoCard(
                        child: Column(
                          children: [
                            _buildInfoRow(
                              Icons.person_outline,
                              data["name"] ?? "Khách hàng",
                            ),
                            const Divider(height: 20),
                            _buildInfoRow(
                              Icons.phone_android_outlined,
                              data["phone"] ?? "Chưa có SĐT",
                            ),
                            const Divider(height: 20),
                            _buildInfoRow(
                              Icons.location_on_outlined,
                              data["address"] ?? "Chưa có địa chỉ",
                              isExpand: true,
                            ),
                            const Divider(height: 20),
                            _buildInfoRow(
                              Icons.payment_outlined,
                              "Thanh toán: $paymentMethod",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Text(
                          "MÓN ĂN ĐÃ ĐẶT",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: bkDark,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // LIST SẢN PHẨM
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return _buildProductItem(items[index]);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // NÚT HỦY ĐƠN
              if (status == "pending" || status == "đang xử lý")
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () =>
                          _handleCancelConfirm(context, paymentMethod),
                      child: const Text(
                        "HỦY ĐƠN HÀNG",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

              // BOTTOM SUMMARY
              _buildBottomSummary(data["total"] ?? 0),
            ],
          );
        },
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildInfoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {bool isExpand = false}) {
    return Row(
      crossAxisAlignment: isExpand
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 20, color: bkOrange),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: bkDark,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: bkOrange.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item["image"] != null
                ? Image.network(
                    item["image"],
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(),
                  )
                : _buildPlaceholder(),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["name"] ?? "",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: bkDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "Số lượng: ${item["quantity"]}",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Text(
                  priceFormat((item["price"] as num).toInt()),
                  style: const TextStyle(
                    color: bkOrange,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: const Color(0xFFF5EBDC),
      child: const Icon(Icons.fastfood, color: bkOrange),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildBottomSummary(int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Tổng cộng",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: bkDark,
              ),
            ),
            Text(
              priceFormat(total),
              style: const TextStyle(
                color: bkOrange,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIC HANDLERS ---

  void _handleCancelConfirm(BuildContext context, String paymentMethod) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Xác nhận",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text("Bạn có chắc muốn hủy đơn hàng này không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("KHÔNG", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: StadiumBorder(),
            ),
            onPressed: () {
              Navigator.pop(context);
              if (paymentMethod == "QR") {
                showRefundDialog(context);
              } else {
                cancelOrder(context);
              }
            },
            child: const Text("HỦY ĐƠN", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void cancelOrder(BuildContext context) async {
    await FirebaseFirestore.instance.collection("orders").doc(orderId).update({
      "status": "Đã hủy",
    });
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đơn hàng đã được hủy thành công")),
      );
      Navigator.pop(context);
    }
  }

  void showRefundDialog(BuildContext context) {
    TextEditingController bankController = TextEditingController();
    TextEditingController accountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          bool isValid =
              bankController.text.isNotEmpty &&
              accountController.text.isNotEmpty;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Thông tin hoàn tiền",
              style: TextStyle(fontWeight: FontWeight.w900, color: bkDark),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: bankController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Ngân hàng nhận",
                    suffixIcon: Icon(Icons.arrow_drop_down, color: bkOrange),
                  ),
                  onTap: () => showBankPicker(
                    context,
                    (bank) => setState(() => bankController.text = bank),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Số tài khoản",
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: bkOrange),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Đóng", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isValid ? bkOrange : Colors.grey,
                  shape: StadiumBorder(),
                ),
                onPressed: isValid
                    ? () async {
                        await FirebaseFirestore.instance
                            .collection("orders")
                            .doc(orderId)
                            .update({
                              "status": "cancelled",
                              "refundBank": bankController.text,
                              "refundAccount": accountController.text,
                              "refundStatus": "pending",
                              "refundRequestTime": FieldValue.serverTimestamp(),
                            });
                        Navigator.pop(context);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Yêu cầu hoàn tiền đã được gửi (14 ngày)",
                            ),
                          ),
                        );
                      }
                    : null,
                child: const Text(
                  "Xác nhận",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void showBankPicker(BuildContext context, Function(String) onSelected) {
    List<String> banks = [
      "Vietcombank",
      "Techcombank",
      "MB Bank",
      "TPBank",
      "ACB",
      "VPBank",
      "BIDV",
      "VietinBank",
      "Agribank",
      "Sacombank",
      "VIB",
    ];
    List<String> filteredBanks = List.from(banks);
    TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Chọn ngân hàng",
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: "Tìm kiếm...",
                  prefixIcon: Icon(Icons.search, color: bkOrange),
                ),
                onChanged: (v) => setState(
                  () => filteredBanks = banks
                      .where((b) => b.toLowerCase().contains(v.toLowerCase()))
                      .toList(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 250,
                width: double.maxFinite,
                child: ListView.separated(
                  itemCount: filteredBanks.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) => ListTile(
                    title: Text(
                      filteredBanks[index],
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      onSelected(filteredBanks[index]);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
