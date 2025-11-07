import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Thêm import http
import 'dart:convert'; // Thêm import convert
import '../models/api_service.dart';
import '../models/nhanvien.dart';
import '../models/phongban.dart';
import '../models/khoa.dart'; // Đảm bảo đã import Khoa
import '../models/truong.dart'; // Đảm bảo đã import Truong

class NhanVienFormPage extends StatefulWidget {
  final NhanVien? editNV;
  const NhanVienFormPage({super.key, this.editNV});

  @override
  State<NhanVienFormPage> createState() => _NhanVienFormPageState();
}

class _NhanVienFormPageState extends State<NhanVienFormPage> {
  final _form = GlobalKey<FormState>();
  final ApiService api = ApiService();

  late TextEditingController cMaNv, cName, cDob, cPhone, cEmail;

  List<PhongBan> _dsPhongBan = [];
  String? _selectedGender;
  int? _selectedPhongBanId;
  bool _isLoadingPhongBan = true;

  @override
  void initState() {
    super.initState();
    final e = widget.editNV;

    cMaNv = TextEditingController(text: e?.maNv ?? '');
    cName = TextEditingController(text: e?.hoten ?? '');
    cDob = TextEditingController(text: e?.ngaysinh ?? '');
    cPhone = TextEditingController(text: e?.sodienthoai ?? '');
    cEmail = TextEditingController(text: e?.email ?? '');

    _selectedGender = e?.gioitinh;
    _selectedPhongBanId = e?.phongbanId;

    _loadPhongBanData(); // Gọi hàm đã được sửa
  }

  // SỬA ĐỔI QUAN TRỌNG:
  // Hàm này bây giờ sẽ tự gọi API và xử lý đúng định dạng JSON Map
  Future<void> _loadPhongBanData() async {
    setState(() => _isLoadingPhongBan = true);
    try {
      // Tự gọi API thay vì dùng api.getPhongBan()
      final res = await http.get(Uri.parse("${baseUrl}get_phongban.php"));

      if (res.statusCode == 200) {
        // Xử lý JSON Map ({"success": true, "data": [...]})
        final Map<String, dynamic> json = jsonDecode(utf8.decode(res.bodyBytes));

        if (json['success'] == true && json['data'] is List) {
          final data = (json['data'] as List)
              .map((e) => PhongBan.fromJson(e))
              .toList();

          setState(() {
            _dsPhongBan = data;
            _isLoadingPhongBan = false;

            // Kiểm tra ID phòng ban cũ
            if (_selectedPhongBanId != null) {
              final ids = _dsPhongBan.map((pb) => pb.id).toList();
              if (!ids.contains(_selectedPhongBanId)) {
                _selectedPhongBanId = null;
              }
            }
          });
        } else {
          throw Exception('API get_phongban.php trả về success = false');
        }
      } else {
        throw Exception('API lỗi: ${res.statusCode}');
      }
    } catch (e) {
      setState(() => _isLoadingPhongBan = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải danh sách phòng ban: $e'))
      );
    }
  }

  void _save() async {
    if (!_form.currentState!.validate()) return;

    final nv = NhanVien(
      id: widget.editNV?.id,
      maNv: cMaNv.text.trim(),
      hoten: cName.text.trim(),
      ngaysinh: cDob.text.trim(),
      gioitinh: _selectedGender!,
      sodienthoai: cPhone.text.trim(),
      email: cEmail.text.trim(),
      phongbanId: _selectedPhongBanId,
    );

    bool ok;
    if (widget.editNV == null) {
      ok = await api.addNhanVien(nv);
    } else {
      ok = await api.updateNhanVien(nv);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ok ? 'Thành công' : 'Thất bại')));
      if (ok) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editNV != null;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(isEdit ? 'Chỉnh sửa nhân viên' : 'Thêm nhân viên'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _form,
          child: ListView(children: [
            TextFormField(
                controller: cMaNv,
                decoration: const InputDecoration(labelText: 'Mã nhân viên'),
                validator: (v) => v!.isEmpty ? 'Nhập mã nhân viên' : null),

            TextFormField(
                controller: cName,
                decoration: const InputDecoration(labelText: 'Họ tên'),
                validator: (v) => v!.isEmpty ? 'Nhập họ tên' : null),

            TextFormField(
              controller: cDob,
              decoration: const InputDecoration(labelText: 'Ngày sinh (YYYY-MM-DD)'),
              keyboardType: TextInputType.datetime,
            ),

            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(labelText: 'Giới tính'),
              items: const [
                DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
              ],
              onChanged: (value) {
                setState(() => _selectedGender = value);
              },
              validator: (v) => v == null ? 'Vui lòng chọn giới tính' : null,
            ),

            TextFormField(
                controller: cPhone,
                decoration: const InputDecoration(labelText: 'SĐT'),
                keyboardType: TextInputType.phone),

            TextFormField(
                controller: cEmail,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v!.isEmpty || !v.contains('@')) ? 'Email không hợp lệ' : null),

            DropdownButtonFormField<int>(
              value: _selectedPhongBanId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Phòng ban',
                suffixIcon: _isLoadingPhongBan ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
              ),
              onChanged: _isLoadingPhongBan ? null : (value) {
                setState(() => _selectedPhongBanId = value);
              },
              items: _dsPhongBan.map((PhongBan pb) {
                return DropdownMenuItem<int>(
                  value: pb.id,
                  child: Text(
                    '${pb.tenphongban} (${pb.tenTruong ?? 'N/A'})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'Cập nhật' : 'Thêm'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Hủy'),
                ),
              ],
            )
          ]),
        ),
      ),
    );
  }
}