import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/khoi.dart';

class KhoiKienThucScreen extends StatefulWidget {
  const KhoiKienThucScreen({super.key});

  @override
  State<KhoiKienThucScreen> createState() => _KhoiKienThucScreenState();
}

class _KhoiKienThucScreenState extends State<KhoiKienThucScreen> {
  final ApiService _apiService = ApiService();

  final TextEditingController _searchController = TextEditingController();
  List<KhoiKienThuc> _allKhoiList = [];
  List<KhoiKienThuc> _filteredKhoiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
    _searchController.addListener(_filterList);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    try {
      final rawData = await _apiService.getAllKhoiKienThuc();
      final cleanData = rawData.whereType<KhoiKienThuc>().toList();

      if (mounted) {
        setState(() {
          _allKhoiList = cleanData;
          _filteredKhoiList = cleanData;
          _isLoading = false;
        });
        _filterList();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải dữ liệu: $e')),
        );
      }
    }
  }

  void _filterList() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredKhoiList = _allKhoiList.where((khoi) {
        return (khoi.tenKhoi ?? '').toLowerCase().contains(query) ||
            (khoi.maKhoi ?? '').toLowerCase().contains(query); // Thêm tìm theo mã
      }).toList();
    });
  }

  // Hiển thị dialog để Thêm hoặc Sửa
  void _showAddEditDialog({KhoiKienThuc? khoi}) async {
    final bool isEdit = khoi != null;
    final maKhoiController = TextEditingController(text: khoi?.maKhoi ?? ''); // Controller cho Mã khối
    final tenKhoiController = TextEditingController(text: khoi?.tenKhoi ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Chỉnh sửa Khối kiến thức' : 'Thêm Khối kiến thức mới'),
          content: Form(
            key: formKey,
            child: Column( // Dùng Column để chứa 2 ô
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: maKhoiController,
                  decoration: const InputDecoration(labelText: 'Mã khối kiến thức'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập mã khối' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: tenKhoiController,
                  decoration: const InputDecoration(labelText: 'Tên khối kiến thức'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập tên khối' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final maKhoi = maKhoiController.text.trim();
                  final tenKhoi = tenKhoiController.text.trim();
                  bool success;
                  if (isEdit) {
                    success = await _apiService.updateKhoiKienThuc(khoi.id, maKhoi, tenKhoi);
                  } else {
                    success = await _apiService.addKhoiKienThuc(maKhoi, tenKhoi);
                  }
                  if (mounted) Navigator.pop(context, success);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      _refreshData();
    }
  }

  // Hiển thị dialog xác nhận Xóa
  void _deleteKhoi(KhoiKienThuc khoi) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
            'Bạn có chắc chắn muốn xóa khối "${khoi.tenKhoi}" không?\n\n'
                'CẢNH BÁO: Thao tác này sẽ tự động gỡ bỏ khối này khỏi TẤT CẢ các chương trình đào tạo và học phần đang liên kết với nó.'
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.deleteKhoiKienThuc(khoi.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Xóa thành công!' : 'Xóa thất bại.'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
      if (success) _refreshData();
    }
  }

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
            hintText: 'Tìm kiếm Tên hoặc Mã khối...', // Cập nhật hint text
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25.0),
              borderSide: BorderSide.none,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear, color: Colors.grey[700]),
              onPressed: () => _searchController.clear(),
            )
                : null,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredKhoiList.isEmpty
          ? Center( /* ... (Code không đổi) ... */ )
          : RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
          itemCount: _filteredKhoiList.length,
          itemBuilder: (context, index) {
            final khoi = _filteredKhoiList[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                leading: Icon(Icons.folder_copy_outlined, color: Colors.indigo.shade200),
                // Hiển thị Mã khối và Tên khối
                title: Text(khoi.tenKhoi, style: const TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text("Mã: ${khoi.maKhoi}"), // Thêm subtitle
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showAddEditDialog(khoi: khoi),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteKhoi(khoi),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_khoi_kienthuc', // Thêm heroTag
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.indigo,
        tooltip: 'Thêm khối kiến thức mới',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}