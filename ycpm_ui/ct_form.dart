import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/chuongtrinh.dart';
import '../models/hocphan.dart';
import '../models/khoi_trong_chuong_trinh.dart'; // Import the correct model
import '../models/nganh.dart';

class SuaChuongTrinhScreen extends StatefulWidget {
  final ChuongTrinh chuongTrinh;

  const SuaChuongTrinhScreen({super.key, required this.chuongTrinh});

  @override
  State<SuaChuongTrinhScreen> createState() => _SuaChuongTrinhScreenState();
}

class _SuaChuongTrinhScreenState extends State<SuaChuongTrinhScreen> {
  final ApiService _api = ApiService();

  bool _isLoading = true;
  List<KhoiTrongChuongTrinh> _dsKhoiTrongCT = []; // Use the correct model type
  List<HocPhan> _dsHocPhanToanKhoa = [];
  final Map<int, List<HocPhan>> _hocPhanDaGan = {}; // Key is khoiId

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    try {
      final allNganh = await _api.getNganh();
      final nganh = allNganh.firstWhere((n) => n.id == widget.chuongTrinh.nganhId);
      final int khoaId = nganh.khoaId;

      final results = await Future.wait([
        _api.getKhoiTheoCT(widget.chuongTrinh.id), // Fetch blocks in the program
        _api.getHocPhanByKhoa(khoaId),
        _api.getHocPhanByCT(widget.chuongTrinh.id),
      ]);

      _dsKhoiTrongCT = results[0] as List<KhoiTrongChuongTrinh>; // Assign to the correct list
      _dsHocPhanToanKhoa = results[1] as List<HocPhan>;
      final hocPhanTrongCT = results[2] as List<HocPhan>;

      _hocPhanDaGan.clear();
      for (var khoi in _dsKhoiTrongCT) {
        _hocPhanDaGan[khoi.khoiId] = []; // Use khoiId as key
      }
      for (var hp in hocPhanTrongCT) {
        if (hp.khoi_id != null && _hocPhanDaGan.containsKey(hp.khoi_id)) {
          _hocPhanDaGan[hp.khoi_id]!.add(hp);
        }
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải dữ liệu: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showAddHocPhanDialog(KhoiTrongChuongTrinh khoi) async {
    final tatCaHocPhanDaThem = _hocPhanDaGan.values.expand((list) => list).map((hp) => hp.id).toSet();
    final hocPhanChuaGan = _dsHocPhanToanKhoa.where((hp) => !tatCaHocPhanDaThem.contains(hp.id)).toList();

    if (hocPhanChuaGan.isEmpty) {
      _showSnackBar('Tất cả học phần của khoa đã được phân vào chương trình.', Colors.orange);
      return;
    }

    final selectedHocPhan = await showDialog<HocPhan>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chọn học phần cho: ${khoi.tenKhoi}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: hocPhanChuaGan.length,
            itemBuilder: (context, index) {
              final hp = hocPhanChuaGan[index];
              return ListTile(
                title: Text(hp.tenHp),
                subtitle: Text('Số tín chỉ: ${hp.soTc}'),
                onTap: () => Navigator.of(context).pop(hp),
              );
            },
          ),
        ),
      ),
    );

    if (selectedHocPhan != null) {
      // Use khoiId to call the API
      final success = await _api.addHocPhanToKhoiCT(selectedHocPhan.id!, khoi.khoiId, widget.chuongTrinh.id);
      if (success) {
        setState(() {
          _hocPhanDaGan[khoi.khoiId]?.add(selectedHocPhan);
        });
        _showSnackBar('Thêm học phần thành công!', Colors.green);
      } else {
        _showSnackBar('Thêm học phần thất bại.', Colors.red);
      }
    }
  }

  Future<void> _removeHocPhanFromKhoi(HocPhan hocPhan, KhoiTrongChuongTrinh khoi) async {
    final success = await _api.removeHocPhanFromChuongTrinh(hocPhan.id!, widget.chuongTrinh.id);
    if(success) {
      setState(() {
        _hocPhanDaGan[khoi.khoiId]?.removeWhere((hp) => hp.id == hocPhan.id);
      });
      _showSnackBar('Đã xóa học phần khỏi chương trình!', Colors.green);
    } else {
      _showSnackBar('Xóa học phần thất bại.', Colors.red);
    }
  }

  Future<void> _updateBatBuocStatus(KhoiTrongChuongTrinh khoi, bool newValue) async {
    // Use the ID from chuongtrinh_khoi table (khoi.id)
    final success = await _api.updateChuongTrinhKhoiBatBuoc(khoi.id, newValue);
    if (success) {
      setState(() {
        khoi.isBatBuoc = newValue; // Update status on UI
      });
      _showSnackBar('Cập nhật trạng thái thành công!', Colors.green);
    } else {
      _showSnackBar('Cập nhật trạng thái thất bại!', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color),
      );
    }
  }

  // --- BUILD METHOD UPDATED ---
  @override
  Widget build(BuildContext context) {
    // Filter blocks based on their isBatBuoc status
    final khoiBatBuoc = _dsKhoiTrongCT.where((k) => k.isBatBuoc).toList();
    final khoiLuaChon = _dsKhoiTrongCT.where((k) => !k.isBatBuoc).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Chỉnh sửa CT: ${widget.chuongTrinh.tenCt}'),
        backgroundColor: Colors.indigo,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView( // Use ListView to accommodate the two sections
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Mandatory Blocks Section ---
          if (khoiBatBuoc.isNotEmpty) ...[
            _buildSectionHeader("Khối học phần bắt buộc", Colors.blueGrey.shade700),
            // Display the list of mandatory blocks
            ...khoiBatBuoc.map((khoi) => _buildKhoiItem(khoi)),
            const SizedBox(height: 20), // Spacing between sections
          ],

          // --- Elective Blocks Section ---
          if (khoiLuaChon.isNotEmpty) ...[
            _buildSectionHeader("Khối học phần lựa chọn", Colors.orange.shade800),
            // Display the list of elective blocks
            ...khoiLuaChon.map((khoi) => _buildKhoiItem(khoi)),
          ],

          // Optional: Message if no blocks exist
          if (khoiBatBuoc.isEmpty && khoiLuaChon.isEmpty)
            const Center(child: Padding(
              padding: EdgeInsets.only(top: 50.0),
              child: Text('Chương trình này chưa có khối kiến thức nào.', style: TextStyle(fontSize: 16)),
            )),
        ],
      ),
    );
  }

  // Helper widget for section headers
  Widget _buildSectionHeader(String title, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  // Helper widget for each knowledge block item (with checkbox)
  Widget _buildKhoiItem(KhoiTrongChuongTrinh khoi) {
    final dsHocPhanTrongKhoi = _hocPhanDaGan[khoi.khoiId] ?? [];
    final int totalHP = dsHocPhanTrongKhoi.length;
    final int totalTC = dsHocPhanTrongKhoi.fold(0, (sum, hp) => sum + (hp.soTc ?? 0));

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Checkbox( // Checkbox to toggle mandatory status
          value: khoi.isBatBuoc,
          onChanged: (bool? newValue) {
            if (newValue != null) {
              _updateBatBuocStatus(khoi, newValue);
            }
          },
        ),
        title: Text(khoi.tenKhoi, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Tổng số HP: $totalHP; Tổng số TC: $totalTC'),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        children: [
          // Display list of courses in this block
          if (dsHocPhanTrongKhoi.isNotEmpty)
            ...dsHocPhanTrongKhoi.map((hp) => ListTile(
              dense: true,
              leading: const Icon(Icons.circle, size: 8, color: Colors.grey),
              title: Text(hp.tenHp),
              subtitle: Text("Số TC: ${hp.soTc}"),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                onPressed: () => _removeHocPhanFromKhoi(hp, khoi),
                tooltip: 'Xóa học phần khỏi khối',
              ),
            )),
          // "Add Course" button
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => _showAddHocPhanDialog(khoi),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm học phần'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}