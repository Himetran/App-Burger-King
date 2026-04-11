import 'package:intl/intl.dart';

String formatMoney(int money) {
  final formatter = NumberFormat("#,###", "vi_VN");
  return "${formatter.format(money)} VND";
}
