import 'package:flutter/material.dart';
import 'package:untitled1/YCPM/models/api_service.dart';
import 'package:untitled1/YCPM/models/nhanvien.dart';
import 'nhanvien_form.dart';

class NhanVienListPage extends StatefulWidget {
  const NhanVienListPage({super.key});
  @override
  State<NhanVienListPage> createState() => _NhanVienListPageState();
}

class _NhanVienListPageState extends State<NhanVienListPage> {
  final ApiService api = ApiService();
  late Future<List<NhanVien>> futureList;

  List<NhanVien> _allNV = [];
  List<NhanVien> _filteredNV = [];
  String _keyword = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    futureList = api.getNhanVien();
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      futureList = api.getNhanVien();
    });
    await futureList;
  }

  void _add() async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NhanVienFormPage()),
    );
    if (changed == true) _refresh();
  }

  void _edit(NhanVien nv) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NhanVienFormPage(editNV: nv)),
    );
    if (changed == true) _refresh();
  }

  void _delete(NhanVien nv) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Xóa "${nv.hoten}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa')),
        ],
      ),
    );
    if (ok == true && nv.id != null) {
      final res = await api.deleteNhanVien(nv.id!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res ? 'Đã xóa' : 'Xóa thất bại')),
      );
      _refresh();
    }
  }

  void _filter() {
    final key = _searchController.text;
    setState(() {
      _keyword = key.toLowerCase();
      _filteredNV = _allNV.where((nv) {
        return (nv.hoten ?? '').toLowerCase().contains(_keyword) ||
            (nv.maNv ?? '').toLowerCase().contains(_keyword) ||
            (nv.email ?? '').toLowerCase().contains(_keyword) ||
            (nv.sodienthoai ?? '').toLowerCase().contains(_keyword) ||
            (nv.phongban ?? '').toLowerCase().contains(_keyword) ||
            (nv.tenTruong ?? '').toLowerCase().contains(_keyword) || // Thêm tìm theo tên trường
            (nv.id?.toString().contains(_keyword) ?? false);
      }).toList();
    });
  }

  // === WIDGET HIỂN THỊ THÔNG TIN CHI TIẾT ===
  Widget _buildNhanVienCard(NhanVien nv) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dòng 1: Tên, Giới tính và Nút
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${nv.hoten ?? 'N/A'} (${nv.gioitinh ?? 'N/A'})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _edit(nv),
                      tooltip: 'Sửa',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _delete(nv),
                      tooltip: 'Xóa',
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),

            _buildInfoRow(Icons.badge_outlined, 'Mã NV:', nv.maNv ?? 'Chưa cập nhật'),
            const SizedBox(height: 8),

            _buildInfoRow(Icons.cake_outlined, 'Ngày sinh:', nv.ngaysinh ?? 'Chưa cập nhật'),
            const SizedBox(height: 8),

            _buildInfoRow(Icons.email_outlined, 'Email:', nv.email ?? 'Chưa cập nhật'),
            const SizedBox(height: 8),

            _buildInfoRow(Icons.phone_outlined, 'SĐT:', nv.sodienthoai ?? 'Chưa cập nhật'),
            const SizedBox(height: 8),

            // SỬA ĐỔI: Hiển thị Phòng ban và Trường
            _buildInfoRow(
                Icons.business_outlined,
                'Phòng ban:',
                '${nv.phongban ?? 'Chưa cập nhật'} (${nv.tenTruong ?? 'N/A'})'
            ),
          ],
        ),
      ),
    );
  }

  // Widget phụ trợ để tạo các dòng thông tin
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 18),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }
  // ===============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 4.0,
        shadowColor: Colors.black.withOpacity(0.1),
        title: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: "Tìm kiếm (tên, mã nv, email...)",
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25.0),
              borderSide: BorderSide.none,
            ),
            hintStyle: const TextStyle(color: Colors.grey),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear, color: Colors.grey[700]),
              onPressed: () => _searchController.clear(),
            )
                : null,
          ),
        ),
      ),
      body: FutureBuilder<List<NhanVien>>(
        future: futureList,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Lỗi: ${snap.error}'));

          _allNV = (snap.data ?? []).whereType<NhanVien>().toList();
          final list = _keyword.isEmpty ? _allNV : _filteredNV;

          if (list.isEmpty) {
            return Center(
                child: Text(
                  _allNV.isEmpty
                      ? 'Không có nhân viên nào.'
                      : 'Không tìm thấy nhân viên.',
                ));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8.0, bottom: 80.0),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final nv = list[i];
                return _buildNhanVienCard(nv);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_nhanvien',
        backgroundColor: Colors.indigo,
        onPressed: _add,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}