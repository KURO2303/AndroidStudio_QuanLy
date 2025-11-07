import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/khoa.dart';
import 'login_sinhvien.dart';

class RegisterSinhVien extends StatefulWidget {
  const RegisterSinhVien({super.key});

  @override
  State<RegisterSinhVien> createState() => _RegisterSinhVienState();
}

class _RegisterSinhVienState extends State<RegisterSinhVien> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final TextEditingController masvController = TextEditingController();
  String gioiTinh = "Nam";

  final ApiService api = ApiService();

  List<Khoa> dsKhoa = [];
  Khoa? selectedKhoa;

  @override
  void initState() {
    super.initState();
    loadKhoa();
  }

  Future<void> loadKhoa() async {
    final list = await api.getKhoa();
    setState(() {
      dsKhoa = list;
      if (dsKhoa.isNotEmpty) {
        selectedKhoa = dsKhoa.first;
      }
    });
  }

  Future<void> register() async {
    if (selectedKhoa == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn khoa")),
      );
      return;
    }

    bool ok = await api.registerSinhVien(
      nameController.text.trim(),
      emailController.text.trim(),
      passController.text.trim(),
      gioiTinh,
      masvController.text.trim(),
      selectedKhoa!.id,
    );

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đăng ký thành công!")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginSinhVien()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đăng ký thất bại!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng ký Sinh viên")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Họ tên",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: masvController,
                decoration: const InputDecoration(
                  labelText: "Mã SV",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passController,
                decoration: const InputDecoration(
                  labelText: "Mật khẩu",
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: gioiTinh,
                items: ["Nam", "Nữ"]
                    .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    gioiTinh = val!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Giới tính",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<Khoa>(
                initialValue: selectedKhoa,
                items: dsKhoa
                    .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e.tenkhoa),
                ))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedKhoa = val;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Khoa",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: register,
                child: const Text("Đăng ký"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
