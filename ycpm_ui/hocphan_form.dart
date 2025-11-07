import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/khoa.dart';
import '../models/hocphan.dart';

class HocPhanFormPage extends StatefulWidget {
  final HocPhan? editHP;
  const HocPhanFormPage({super.key, this.editHP});

  @override
  State<HocPhanFormPage> createState() => _HocPhanFormPageState();
}

class _HocPhanFormPageState extends State<HocPhanFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService api = ApiService();

  late TextEditingController cMaHp, cTenHp, cSoTc, cSoTcLt, cSoTcTh;

  List<Khoa> _khoas = [];
  int? _selectedKhoaId;
  List<HocPhan> _hocPhans = [];
  String? _selectedTienQuyet, _selectedSongHanh, _selectedHocTruoc;

  @override
  void initState() {
    super.initState();
    final e = widget.editHP;
    cMaHp = TextEditingController(text: e?.maHp ?? '');
    cTenHp = TextEditingController(text: e?.tenHp ?? '');
    cSoTc = TextEditingController(text: e?.soTc.toString() ?? '');
    cSoTcLt = TextEditingController(text: e?.soTcLt.toString() ?? '');
    cSoTcTh = TextEditingController(text: e?.soTcTh.toString() ?? '');

    _loadKhoas();
    _loadHocPhan();

    if (e != null) {
      _selectedTienQuyet = e.hpTienQuyet;
      _selectedSongHanh = e.hpSongHanh;
      _selectedHocTruoc = e.hpHocTruoc;
    }
  }

  Future<void> _loadKhoas() async {
    final data = await api.getKhoa();
    setState(() {
      _khoas = data;
      if (widget.editHP == null) {
        if (_khoas.isNotEmpty) _selectedKhoaId = _khoas.first.id;
      } else {
        // tìm khoa theo tên
        final e = widget.editHP!;
        final k = _khoas.firstWhere((k) => k.tenkhoa == e.tenkhoa,
            orElse: () => _khoas.first);
        _selectedKhoaId = k.id;
      }
    });
  }

  Future<void> _loadHocPhan() async {
    final data = await api.getHocPhan();
    setState(() {
      _hocPhans = data;
    });
  }

  Future<void> _submit() async {
    // 1. Kiểm tra validation cơ bản của Form (ví dụ: không để trống)
    if (!_formKey.currentState!.validate() || _selectedKhoaId == null) return;

    // 2. Lấy giá trị số và chuyển đổi an toàn
    final int soTc = int.tryParse(cSoTc.text.isEmpty ? "0" : cSoTc.text) ?? 0;
    final int soTcLt = int.tryParse(cSoTcLt.text.isEmpty ? "0" : cSoTcLt.text) ?? 0;
    final int soTcTh = int.tryParse(cSoTcTh.text.isEmpty ? "0" : cSoTcTh.text) ?? 0;

    // 3. THÊM LOGIC KIỂM TRA MỚI
    if (soTcLt + soTcTh > soTc) {
      // Nếu tổng TC thành phần lớn hơn Tổng TC, hiển thị lỗi và dừng lại
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lỗi: Tổng TC Lý thuyết và Thực hành không được lớn hơn Tổng số Tín chỉ."),
          backgroundColor: Colors.red,
        ),
      );
      return; // Dừng hàm, không gọi API
    }

    // 4. Nếu kiểm tra thành công, chuẩn bị dữ liệu để gửi đi
    final data = {
      "id": widget.editHP?.id.toString() ?? "",
      "ma_hp": cMaHp.text,
      "ten_hp": cTenHp.text,
      "so_tc": soTc.toString(), // Gửi giá trị đã parse
      "so_tc_lt": soTcLt.toString(),
      "so_tc_th": soTcTh.toString(),
      "hocphan_tienquyet": _selectedTienQuyet ?? "",
      "hocphan_songhanh": _selectedSongHanh ?? "",
      "hocphan_hoctruoc": _selectedHocTruoc ?? "",
      "khoa_id": _selectedKhoaId.toString(),
    };

    // 5. Gọi API
    bool success;
    if (widget.editHP == null) {
      success = await api.addHocPhan(data);
    } else {
      success = await api.updateHocPhan(data);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? "Lưu thành công" : "Lưu thất bại")),
    );

    if (success && mounted) Navigator.pop(context, true);
  }

  Widget _buildHocPhanDropdown(String label, String? selectedValue,
      Function(String?) onChanged) {
    return DropdownButtonFormField<String?>(
      value: selectedValue,
      items: [
        const DropdownMenuItem(value: null, child: Text("Không có")),
        ..._hocPhans.map((hp) =>
            DropdownMenuItem(value: hp.tenHp, child: Text(hp.tenHp))),
      ],
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editHP != null;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
          title: Text(isEdit ? "Chỉnh sửa học phần" : "Thêm học phần"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: cMaHp,
                decoration: const InputDecoration(labelText: "Mã học phần"),
                validator: (v) => v!.isEmpty ? "Không để trống" : null,
              ),
              TextFormField(
                controller: cTenHp,
                decoration: const InputDecoration(labelText: "Tên học phần"),
                validator: (v) => v!.isEmpty ? "Không để trống" : null,
              ),
              TextFormField(
                controller: cSoTc,
                decoration: const InputDecoration(labelText: "Số tín chỉ"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: cSoTcLt,
                decoration: const InputDecoration(labelText: "Số TC lý thuyết"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: cSoTcTh,
                decoration: const InputDecoration(labelText: "Số TC thực hành"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildHocPhanDropdown(
                  "Học phần tiên quyết",
                  _selectedTienQuyet,
                      (v) => setState(() => _selectedTienQuyet = v)),
              const SizedBox(height: 12),
              _buildHocPhanDropdown(
                  "Học phần song hành",
                  _selectedSongHanh,
                      (v) => setState(() => _selectedSongHanh = v)),
              const SizedBox(height: 12),
              _buildHocPhanDropdown(
                  "Học phần học trước",
                  _selectedHocTruoc,
                      (v) => setState(() => _selectedHocTruoc = v)),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _selectedKhoaId,
                items: _khoas
                    .map((k) =>
                    DropdownMenuItem(value: k.id, child: Text(k.tenkhoa)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedKhoaId = v),
                decoration: const InputDecoration(labelText: "Khoa quản lý"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isEdit ? "Cập nhật" : "Thêm"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Hủy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
