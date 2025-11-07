import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/khoahoc.dart'; // Import model KhoaHoc

class KhoaHocScreen extends StatefulWidget {
  const KhoaHocScreen({super.key});

  @override
  State<KhoaHocScreen> createState() => _KhoaHocScreenState();
}

class _KhoaHocScreenState extends State<KhoaHocScreen> {
  final ApiService _apiService = ApiService();

  final TextEditingController _searchController = TextEditingController();
  List<KhoaHoc> _allKhoaHocList = [];
  List<KhoaHoc> _filteredKhoaHocList = [];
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
      // Lấy dữ liệu thô và lọc bỏ null (nếu có)
      final rawData = await _apiService.getAllKhoaHoc();
      final cleanData = rawData.whereType<KhoaHoc>().toList();

      if (mounted) {
        setState(() {
          _allKhoaHocList = cleanData;
          _filteredKhoaHocList = cleanData;
          _isLoading = false;
        });
        _filterList(); // Lọc lại danh sách sau khi tải
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu: $e')));
      }
    }
  }

  void _filterList() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredKhoaHocList = _allKhoaHocList.where((khoa) {
        return (khoa.tenKhoaHoc ?? '').toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showAddEditDialog({KhoaHoc? khoahoc}) async {
    final bool isEdit = khoahoc != null;
    final tenKhoaController = TextEditingController(text: khoahoc?.tenKhoaHoc ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Chỉnh sửa Khóa học' : 'Thêm Khóa học mới'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: tenKhoaController,
              decoration: const InputDecoration(labelText: 'Tên khóa học (VD: K17, Khóa 2023-2027)'),
              validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập tên khóa' : null,
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final tenKhoaHoc = tenKhoaController.text.trim();
                  bool success;
                  if (isEdit) {
                    success = await _apiService.updateKhoaHoc(khoahoc.id, tenKhoaHoc);
                  } else {
                    success = await _apiService.addKhoaHoc(tenKhoaHoc);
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

  void _deleteKhoaHoc(KhoaHoc khoahoc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa khóa học "${khoahoc.tenKhoaHoc}" không?'),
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
      final success = await _apiService.deleteKhoaHoc(khoahoc.id);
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
            hintText: 'Tìm kiếm khóa học...',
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
          : _filteredKhoaHocList.isEmpty
          ? Center(
        child: Text(_allKhoaHocList.isEmpty ? 'Chưa có khóa học nào.' : 'Không tìm thấy kết quả.'),
      )
          : RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
          itemCount: _filteredKhoaHocList.length,
          itemBuilder: (context, index) {
            final khoa = _filteredKhoaHocList[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                leading: Icon(Icons.calendar_today_outlined, color: Colors.indigo.shade200),
                title: Text(khoa.tenKhoaHoc, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showAddEditDialog(khoahoc: khoa),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteKhoaHoc(khoa),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.indigo,
        tooltip: 'Thêm khóa học mới',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}