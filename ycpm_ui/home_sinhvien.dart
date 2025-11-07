import 'package:flutter/material.dart';

class HomeSinhVien extends StatelessWidget {
  const HomeSinhVien({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trang chính Sinh viên")),
      body: const Center(
        child: Text(
          "Chào mừng Sinh viên!",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
