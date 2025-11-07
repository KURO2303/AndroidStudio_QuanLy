import 'package:flutter/material.dart';
import 'login_nhanvien.dart';
import 'login_sinhvien.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  String role = 'Nhân viên';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Tôi là: ", style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: role,
                  items: ['Nhân viên', 'Sinh viên']
                      .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      role = val!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                if (role == "Nhân viên") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginNhanVien()),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginSinhVien()),
                  );
                }
              },
              child: const Text("Tiếp tục"),
            )
          ],
        ),
      ),
    );
  }
}
