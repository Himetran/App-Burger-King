import 'package:flutter/material.dart';

class NewFoodScreen extends StatelessWidget {
  const NewFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Món mới"),
        backgroundColor: Colors.orange,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(10),
        children: [
          foodItem("Burger mới", "95.000 VND"),
          foodItem("Shrimp patty", "35.000 VND"),
          foodItem("Combo burger", "125.000 VND"),
          foodItem("Ocean burger", "259.000 VND"),
        ],
      ),
    );
  }

  Widget foodItem(String name, String price) {
    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.fastfood, size: 60, color: Colors.orange),
          Text(name),
          Text(price, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
