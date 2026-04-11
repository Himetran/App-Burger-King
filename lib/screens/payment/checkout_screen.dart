import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../address/address_screen.dart';
import '../order/order_success_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class CheckoutScreen extends StatefulWidget {
  final int totalPrice;
  final List cartItems;

  const CheckoutScreen({
    super.key,
    required this.totalPrice,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  String userName = "";
  String paymentMethod = "QR";
  int shippingFee = 20000;

  // Màu sắc chủ đạo từ yêu cầu của bạn
  final Color primaryColor = const Color.fromRGBO(241, 123, 0, 1);

  String priceFormat(int price) {
    final f = NumberFormat("#,###", "vi_VN");
    return "${f.format(price).replaceAll(",", ".")} VND";
  }

  @override
  void initState() {
    super.initState();
    loadUser();
    loadDefaultAddress();
  }

  void loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();
    final data = doc.data();
    setState(() {
      userName = "${data?["ho"] ?? ""} ${data?["ten"] ?? ""}";
      nameController.text = userName;
    });
  }

  void loadDefaultAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    final snapshot = await FirebaseFirestore.instance
        .collection("addresses")
        .where("userId", isEqualTo: user!.uid)
        .where("isDefault", isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first;
      setState(() {
        nameController.text = data["name"];
        phoneController.text = data["phone"];
        addressController.text = data["address"];
      });
    }
  }

  // Widget Helper cho tiêu đề mục
  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    int finalPrice = widget.totalPrice + shippingFee;
    String bank = "VIB";
    String account = "973989137";
    String qrUrl =
        "https://img.vietqr.io/image/$bank-$account-compact2.png?amount=$finalPrice&addInfo=ThanhToanDonHang";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text(
          "Thanh toán",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// SECTION: THÔNG TIN NGƯỜI NHẬN
            _sectionHeader(
              "Thông tin nhận hàng",
              Icons.local_shipping_outlined,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "Họ và tên",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Số điện thoại",
                      prefixIcon: const Icon(Icons.phone_android),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const Divider(height: 30),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddressScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            addressController.text.isEmpty
                                ? "Chọn địa chỉ giao hàng"
                                : addressController.text,
                            style: TextStyle(
                              color: addressController.text.isEmpty
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// SECTION: PHƯƠNG THỨC THANH TOÁN
            _sectionHeader("Phương thức thanh toán", Icons.payment),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  RadioListTile(
                    activeColor: primaryColor,
                    value: "QR",
                    groupValue: paymentMethod,
                    title: const Text("Chuyển khoản QR ngân hàng"),
                    secondary: const Icon(Icons.qr_code_scanner),
                    onChanged: (value) =>
                        setState(() => paymentMethod = value!),
                  ),
                  RadioListTile(
                    activeColor: primaryColor,
                    value: "COD",
                    groupValue: paymentMethod,
                    title: const Text("Thanh toán khi nhận hàng (COD)"),
                    secondary: const Icon(Icons.handshake_outlined),
                    onChanged: (value) =>
                        setState(() => paymentMethod = value!),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// QR CODE VIEW
            if (paymentMethod == "QR")
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryColor.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Quét mã QR để hoàn tất thanh toán",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(qrUrl, height: 220),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            /// PRICE SUMMARY
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _priceRow("Tiền hàng", priceFormat(widget.totalPrice), false),
                  const SizedBox(height: 10),
                  _priceRow("Phí vận chuyển", priceFormat(shippingFee), false),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  _priceRow("Tổng thanh toán", priceFormat(finalPrice), true),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// BUTTON PLACE ORDER
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      phoneController.text.isEmpty ||
                      addressController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Vui lòng nhập đầy đủ thông tin"),
                      ),
                    );
                    return;
                  }

                  final user = FirebaseAuth.instance.currentUser;

                  try {
                    await FirebaseFirestore.instance.collection("orders").add({
                      "userId": FirebaseAuth.instance.currentUser!.uid,
                      "name": nameController.text,
                      "phone": phoneController.text,
                      "address": addressController.text,
                      "total": finalPrice,
                      "paymentMethod": paymentMethod,
                      "status": "pending",
                      "createdAt": FieldValue.serverTimestamp(),
                      "items": widget.cartItems
                          .map((item) => item.toMap())
                          .toList(),
                    });

                    Provider.of<CartProvider>(
                      context,
                      listen: false,
                    ).clearCart();

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderSuccessScreen(total: finalPrice),
                      ),
                      (route) => route.isFirst,
                    );
                  } catch (e) {
                    print(e);
                  }
                },
                child: const Text(
                  "XÁC NHẬN ĐẶT HÀNG",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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

  Widget _priceRow(String label, String value, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? primaryColor : Colors.black87,
          ),
        ),
      ],
    );
  }
}
