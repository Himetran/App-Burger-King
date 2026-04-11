import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddressDropdown extends StatefulWidget {
  final Function(String province, String district, String ward)? onChanged;

  const AddressDropdown({super.key, this.onChanged});

  @override
  State<AddressDropdown> createState() => _AddressDropdownState();
}

class _AddressDropdownState extends State<AddressDropdown> {
  List provinces = [];
  List districts = [];
  List wards = [];

  String? provinceCode;
  String? districtCode;
  String? wardCode;

  String provinceName = "";
  String districtName = "";
  String wardName = "";

  @override
  void initState() {
    super.initState();
    loadProvinces();
  }

  Future loadProvinces() async {
    final res = await http.get(
      Uri.parse("https://provinces.open-api.vn/api/p/"),
    );

    setState(() {
      provinces = json.decode(res.body);
    });
  }

  Future loadDistricts(String code) async {
    final res = await http.get(
      Uri.parse("https://provinces.open-api.vn/api/p/$code?depth=2"),
    );

    setState(() {
      districts = json.decode(res.body)["districts"];
      wards = [];
    });
  }

  Future loadWards(String code) async {
    final res = await http.get(
      Uri.parse("https://provinces.open-api.vn/api/d/$code?depth=2"),
    );

    setState(() {
      wards = json.decode(res.body)["wards"];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// PROVINCE
        DropdownButtonFormField(
          hint: const Text("Chọn Tỉnh / Thành"),
          value: provinceCode,
          items: provinces.map<DropdownMenuItem>((p) {
            return DropdownMenuItem(
              value: p["code"].toString(),
              child: Text(p["name"]),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              provinceCode = value;
              districtCode = null;
              wardCode = null;
            });

            provinceName = provinces.firstWhere(
              (e) => e["code"].toString() == value,
            )["name"];

            loadDistricts(value!);
          },
        ),

        const SizedBox(height: 10),

        /// DISTRICT
        DropdownButtonFormField(
          hint: const Text("Chọn Quận / Huyện"),
          value: districtCode,
          items: districts.map<DropdownMenuItem>((d) {
            return DropdownMenuItem(
              value: d["code"].toString(),
              child: Text(d["name"]),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              districtCode = value;
              wardCode = null;
            });

            districtName = districts.firstWhere(
              (e) => e["code"].toString() == value,
            )["name"];

            loadWards(value!);
          },
        ),

        const SizedBox(height: 10),

        /// WARD
        DropdownButtonFormField(
          hint: const Text("Chọn Phường / Xã"),
          value: wardCode,
          items: wards.map<DropdownMenuItem>((w) {
            return DropdownMenuItem(
              value: w["code"].toString(),
              child: Text(w["name"]),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              wardCode = value;
            });

            wardName = wards.firstWhere(
              (e) => e["code"].toString() == value,
            )["name"];

            if (widget.onChanged != null) {
              widget.onChanged!(provinceName, districtName, wardName);
            }
          },
        ),
      ],
    );
  }
}
