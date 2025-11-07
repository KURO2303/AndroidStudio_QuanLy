import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/api_service.dart';
import '../models/chuongtrinh.dart';
import '../models/khoahoc.dart'; // Import model KhoaHoc

class HocPhiForm extends StatefulWidget {
  const HocPhiForm({super.key});

  @override
  State<HocPhiForm> createState() => _HocPhiFormState();
}

class _HocPhiFormState extends State<HocPhiForm> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Controller cho các ô nhập liệu
  final TextEditingController _giaTinChiController = TextEditingController();
  final TextEditingController _ghiChuController = TextEditingController();

  // Biến cho các dropdown
  List<ChuongTrinh> _dsChuongTrinh = [];
  List<KhoaHoc> _dsKhoaHoc = [];
  ChuongTrinh? _selectedChuongTrinh;
  KhoaHoc? _selectedKhoaHoc; // Biến lưu khóa học

  bool _isLoading = true; // Loading chung

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // Tải dữ liệu cho cả 2 dropdown cùng lúc
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _apiService.getAllChuongTrinhHoc(),
        _apiService.getAllKhoaHoc(),
      ]);
      if (mounted) {
        setState(() {
          _dsChuongTrinh = results[0] as List<ChuongTrinh>;
          _dsKhoaHoc = results[1] as List<KhoaHoc>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Lỗi tải dữ liệu: $e', isError: true);
      }
    }
  }

  // Xử lý khi nhấn nút "Lưu thiết lập"
  Future<void> _luuThietLap() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      // Gọi API với khoahocId
      final success = await _apiService.addHocPhiConfig(
        chuongtrinhId: _selectedChuongTrinh!.id,
        khoahocId: _selectedKhoaHoc!.id,
        giaMoiTinChi: _giaTinChiController.text.replaceAll(',', ''),
        ghiChu: _ghiChuController.text.trim(),
      );

      if (mounted) {
        _showSnackBar(success ? 'Lưu thiết lập thành công!' : 'Lưu thiết lập thất bại.', isError: !success);
        if (success) {
          Navigator.pop(context, true); // Quay về và báo hiệu đã thành công
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thiết lập đơn vị học phí'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white), // Để nút back màu trắng
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // Dropdown Chọn chương trình đào tạo
            DropdownButtonFormField<ChuongTrinh>(
              value: _selectedChuongTrinh,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Chọn chương trình đào tạo',
                border: OutlineInputBorder(),
              ),
              items: _dsChuongTrinh.map((ChuongTrinh ct) {
                return DropdownMenuItem<ChuongTrinh>(
                  value: ct,
                  child: Text(ct.tenCt),
                );
              }).toList(),
              onChanged: (ChuongTrinh? newValue) {
                setState(() {
                  _selectedChuongTrinh = newValue;
                });
              },
              validator: (value) => value == null ? 'Vui lòng chọn một chương trình' : null,
            ),
            const SizedBox(height: 20),

            // Dropdown Chọn Khóa học (thay cho Năm học)
            DropdownButtonFormField<KhoaHoc>(
              value: _selectedKhoaHoc,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Áp dụng cho Khóa học',
                border: OutlineInputBorder(),
              ),
              items: _dsKhoaHoc.map((KhoaHoc khoa) {
                return DropdownMenuItem<KhoaHoc>(
                  value: khoa,
                  child: Text(khoa.tenKhoaHoc),
                );
              }).toList(),
              onChanged: (KhoaHoc? newValue) {
                setState(() {
                  _selectedKhoaHoc = newValue;
                });
              },
              validator: (value) => value == null ? 'Vui lòng chọn khóa học' : null,
            ),
            const SizedBox(height: 20),

            // Ô nhập Giá tiền 1 tín chỉ
            TextFormField(
              controller: _giaTinChiController,
              decoration: const InputDecoration(
                labelText: 'Giá tiền 1 tín chỉ (VNĐ)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Chỉ cho phép nhập số
              validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập giá tiền' : null,
            ),
            const SizedBox(height: 20),

            // Ô nhập Ghi chú
            TextFormField(
              controller: _ghiChuController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 30),

            // Nút Lưu thiết lập
            ElevatedButton(
              onPressed: _luuThietLap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              child: const Text('Lưu thiết lập'),
            ),
          ],
        ),
      ),
    );
  }
}