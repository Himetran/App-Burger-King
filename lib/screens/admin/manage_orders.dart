import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/money_format.dart';

class ManageOrders extends StatefulWidget {
  const ManageOrders({super.key});

  @override
  State<ManageOrders> createState() => _ManageOrdersState();
}

class _ManageOrdersState extends State<ManageOrders>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  // BK Color Palette
  static const Color bkRed = Color(0xFFD62300);
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkWhite = Color(0xFFF5EBD7);
  static const Color bkBrown = Color(0xFF502314);

  final tabs = [
    "all",
    "pending",
    "confirmed",
    "delivering",
    "completed",
    "cancelled",
  ];
  String searchText = "";
  int lastOrderCount = 0;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: tabs.length, vsync: this);
  }

  String statusText(String s) {
    switch (s) {
      case "pending":
        return "Chờ xác nhận";
      case "confirmed":
        return "Đã xác nhận";
      case "delivering":
        return "Đang giao";
      case "completed":
        return "Hoàn thành";
      case "cancelled":
        return "Đã hủy";
      default:
        return s;
    }
  }

  Color statusColor(String s) {
    switch (s) {
      case "pending":
        return bkRed;
      case "confirmed":
        return bkOrange;
      case "delivering":
        return Colors.blue;
      case "completed":
        return Colors.green;
      case "cancelled":
        return Colors.grey;
      default:
        return bkBrown;
    }
  }

  String paymentText(String p) {
    switch (p) {
      case "cod":
        return "Thanh toán khi nhận hàng";
      case "momo":
        return "Ví MoMo";
      case "bank":
        return "Chuyển khoản ngân hàng";
      default:
        return p;
    }
  }

  IconData paymentIcon(String p) {
    switch (p) {
      case "cod":
        return Icons.money;
      case "momo":
        return Icons.account_balance_wallet;
      case "bank":
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  List<String> allowedStatus(String s) {
    if (s == "pending") return ["pending", "confirmed", "cancelled"];
    if (s == "confirmed") return ["confirmed", "delivering", "cancelled"];
    if (s == "delivering") return ["delivering", "completed"];
    if (s == "completed") return ["completed"];
    if (s == "cancelled") return ["cancelled"];
    return ["pending"];
  }

  String safeStatus(String s) {
    const valid = [
      "pending",
      "confirmed",
      "delivering",
      "completed",
      "cancelled",
    ];
    return valid.contains(s) ? s : "pending";
  }

  void updateStatus(String id, String status) {
    FirebaseFirestore.instance.collection("orders").doc(id).update({
      "status": status,
    });
  }

  Stream<QuerySnapshot> orderStream(String status) {
    if (status == "all") {
      return FirebaseFirestore.instance
          .collection("orders")
          .orderBy("createdAt", descending: true)
          .snapshots();
    }
    return FirebaseFirestore.instance
        .collection("orders")
        .where("status", isEqualTo: status)
        .snapshots();
  }

  Stream<int> pendingOrderCount() {
    return FirebaseFirestore.instance
        .collection("orders")
        .where("status", isEqualTo: "pending")
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  // --- UI COMPONENTS ---

  Widget _buildTimeline(String s) {
    List steps = ["pending", "confirmed", "delivering", "completed"];
    if (s == "cancelled")
      return const Center(
        child: Text(
          "ĐƠN HÀNG ĐÃ HỦY",
          style: TextStyle(
            color: bkRed,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: steps.map((step) {
          int index = steps.indexOf(step);
          int currentIndex = steps.indexOf(s);
          bool isCompleted = index < currentIndex;
          bool isActive = index == currentIndex;

          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: index == 0
                            ? Colors.transparent
                            : (isCompleted || isActive
                                  ? bkOrange
                                  : Colors.grey[300]),
                        thickness: 2,
                      ),
                    ),
                    Icon(
                      isCompleted
                          ? Icons.check_circle
                          : (isActive
                                ? Icons.radio_button_checked
                                : Icons.circle),
                      size: 20,
                      color: isCompleted || isActive
                          ? bkOrange
                          : Colors.grey[300],
                    ),
                    Expanded(
                      child: Divider(
                        color: index == steps.length - 1
                            ? Colors.transparent
                            : (isCompleted ? bkOrange : Colors.grey[300]),
                        thickness: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  statusText(step),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? bkBrown : Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void showDetail(String id, Map order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: bkWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text(
          "CHI TIẾT ĐƠN #$id",
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: bkBrown,
            fontSize: 18,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow(Icons.person, "Khách hàng", order["name"]),
                _infoRow(Icons.phone, "Số điện thoại", order["phone"]),
                _infoRow(Icons.location_on, "Địa chỉ", order["address"]),
                _infoRow(
                  paymentIcon(order["paymentMethod"] ?? ""),
                  "Thanh toán",
                  paymentText(order["paymentMethod"] ?? ""),
                ),
                const Divider(height: 30),
                ...((order["items"] as List).map(
                  (i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        i["image"],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      "${i["name"]} x${i["quantity"]}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    trailing: Text(
                      "${formatMoney(i["price"])}đ",
                      style: const TextStyle(
                        color: bkRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )),
                const Divider(),

                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Tiền món: ${formatMoney(order["total"] - 20000)}đ",
                        style: const TextStyle(color: bkBrown, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Phí giao hàng: 20.000đ",
                        style: TextStyle(color: bkBrown, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "TỔNG CỘNG: ${formatMoney(order["total"])}đ",
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: bkBrown,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "ĐÓNG",
              style: TextStyle(color: bkBrown, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: bkOrange),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Expanded(
            child: Text(value ?? "N/A", style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bkWhite,
      appBar: AppBar(
        title: const Text(
          "QUẢN LÝ ĐƠN HÀNG",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: bkWhite,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: bkBrown,
        elevation: 0,
        bottom: TabBar(
          controller: tabController,
          isScrollable: true,
          indicatorColor: bkOrange,
          indicatorWeight: 4,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          tabs: tabs
              .map(
                (t) => Tab(
                  text: t == "all" ? "TẤT CẢ" : statusText(t).toUpperCase(),
                ),
              )
              .toList(),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            color: bkBrown,
            child: TextField(
              onChanged: (v) => setState(() => searchText = v.toLowerCase()),
              style: const TextStyle(color: bkBrown),
              decoration: InputDecoration(
                hintText: "Tìm mã đơn hoặc số điện thoại...",
                hintStyle: TextStyle(color: bkBrown.withOpacity(0.5)),
                prefixIcon: const Icon(Icons.search, color: bkOrange),
                filled: true,
                fillColor: bkWhite,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: tabs.map((tab) => _buildOrderList(tab)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderList(String tab) {
    return StreamBuilder<QuerySnapshot>(
      stream: orderStream(tab),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(
            child: CircularProgressIndicator(color: bkOrange),
          );
        final orders = snapshot.data!.docs;

        // Logic Alert đơn mới giữ nguyên
        if (orders.length > lastOrderCount) {
          lastOrderCount = orders.length;
          Future.delayed(Duration.zero, () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("🍔 Có đơn hàng mới nè!"),
                backgroundColor: bkOrange,
              ),
            );
          });
        }

        final filtered = orders.where((o) {
          final id = o.id.toLowerCase();
          final phone = (o["phone"] ?? "").toLowerCase();
          return id.contains(searchText) || phone.contains(searchText);
        }).toList();

        if (filtered.isEmpty)
          return const Center(
            child: Text(
              "Chưa có đơn hàng nào",
              style: TextStyle(color: bkBrown, fontWeight: FontWeight.bold),
            ),
          );

        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: filtered.length,
          itemBuilder: (context, i) {
            final doc = filtered[i];
            final order = doc.data() as Map<String, dynamic>;
            final status = safeStatus(order["status"]);

            return Card(
              margin: const EdgeInsets.only(bottom: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              shadowColor: bkBrown.withOpacity(0.2),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  onExpansionChanged: (exp) {
                    if (exp) showDetail(doc.id, order);
                  },
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor(status).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.receipt_long, color: statusColor(status)),
                  ),
                  title: Text(
                    "Đơn #${doc.id.substring(0, 8).toUpperCase()}...",
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: bkBrown,
                    ),
                  ),
                  subtitle: Text(
                    order["phone"] ?? "Không có SĐT",
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${formatMoney(order["total"])}đ",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: bkRed,
                          fontSize: 15,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down, size: 20),
                    ],
                  ),
                  // Tìm đến phần children của ExpansionTile trong ListView.builder và thay bằng đoạn này:
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Column(
                        children: [
                          const Divider(),
                          _buildTimeline(status),

                          // --- ĐOẠN HIỂN THỊ HOÀN TIỀN ĐÃ QUAY TRỞ LẠI ---
                          if (status == "cancelled") ...[
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: bkRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: bkRed.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.account_balance_wallet,
                                        color: bkRed,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "THÔNG TIN HOÀN TIỀN",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: bkRed,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Ngân hàng: ${order["refundBank"] ?? "Không có"}",
                                    style: const TextStyle(
                                      color: bkBrown,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "Số tài khoản: ${order["refundAccount"] ?? "Không có"}",
                                    style: const TextStyle(
                                      color: bkBrown,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // ----------------------------------------------
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                const Text(
                                  "THAY ĐỔI TRẠNG THÁI: ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                    color: bkBrown,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bkWhite,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: bkOrange.withOpacity(0.5),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: status,
                                      style: const TextStyle(
                                        color: bkBrown,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      items: allowedStatus(status)
                                          .map(
                                            (s) => DropdownMenuItem(
                                              value: s,
                                              child: Text(
                                                statusText(s).toUpperCase(),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) updateStatus(doc.id, v);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
