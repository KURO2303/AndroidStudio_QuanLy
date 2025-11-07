import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/nganh.dart';
import '../models/khoa.dart';

class NganhPage extends StatefulWidget {
  const NganhPage({super.key});

  @override
  State<NganhPage> createState() => _NganhPageState();
}

class _NganhPageState extends State<NganhPage> {
  final ApiService _apiService = ApiService();
  Future<List<Nganh>>? _futureNganh;

  final TextEditingController _searchController = TextEditingController();
  String _keyword = "";
  List<Khoa> _dsKhoa = [];

  @override
  void initState() {
    super.initState();
    _taiDuLieu();
  }

  void _taiDuLieu() {
    setState(() {
      _futureNganh = _apiService.getNganh();
    });
    _taiDanhSachKhoa();
  }

  Future<void> _taiDanhSachKhoa() async {
    if (_dsKhoa.isEmpty) {
      try {
        _dsKhoa = await _apiService.getKhoa();
      } catch (e) {
        print("LỖI KHI TẢI DANH SÁCH KHOA: $e");
      }
    }
  }

  Future<void> _refresh() async {
    _taiDuLieu();
    await _futureNganh;
  }

  void _xoaNganh(Nganh nganh) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa ngành "${nganh.tenNganh}" không?'),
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
      final ok = await _apiService.deleteNganh(nganh.id);
      if (ok) _refresh();
    }
  }

  void _hienForm({Nganh? nganh}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final formKey = GlobalKey<FormState>();
        final maNganhController = TextEditingController(text: nganh?.maNganh ?? '');
        final tenNganhController = TextEditingController(text: nganh?.tenNganh ?? '');
        int? selectedKhoaId = nganh?.khoaId;

        return AlertDialog(
          title: Text(nganh == null ? 'Thêm ngành mới' : 'Chỉnh sửa ngành'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Form(
                key: formKey,
                child: SingleChildScrollView( // Thêm để tránh lỗi overflow khi bàn phím hiện
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: maNganhController,
                        decoration: const InputDecoration(labelText: 'Mã ngành'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập mã ngành' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: tenNganhController,
                        decoration: const InputDecoration(labelText: 'Tên ngành'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập tên ngành' : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Chọn khoa'),
                        value: selectedKhoaId,
                        items: _dsKhoa.map((k) => DropdownMenuItem(value: k.id, child: Text(k.tenkhoa))).toList(),
                        onChanged: (val) {
                          setState(() { selectedKhoaId = val; });
                        },
                        validator: (v) => v == null ? 'Vui lòng chọn khoa' : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final ok = await _apiService.addOrUpdateNganh(
                    id: nganh?.id,
                    maNganh: maNganhController.text.trim(),
                    tenNganh: tenNganhController.text.trim(),
                    khoaId: selectedKhoaId!,
                  );
                  if (ok && mounted) Navigator.pop(context, true);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
    if (result == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        surfaceTintColor: Colors.white,
        elevation: 4.0,
        shadowColor: Colors.black.withOpacity(0.1),
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Tìm kiếm Tên hoặc Mã ngành...",
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25.0),
              borderSide: BorderSide.none,
            ),
            hintStyle: const TextStyle(color: Colors.grey),
            suffixIcon: _keyword.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() { _keyword = ""; });
              },
            )
                : null,
          ),
          onChanged: (value) {
            setState(() { _keyword = value; });
          },
        ),
      ),
      body: FutureBuilder<List<Nganh>>(
        future: _futureNganh,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final allNganh = snapshot.data ?? [];

          final filteredList = _keyword.isEmpty
              ? allNganh
              : allNganh.where((nganh) {
            return nganh.tenNganh.toLowerCase().contains(_keyword.toLowerCase()) ||
                nganh.maNganh.toLowerCase().contains(_keyword.toLowerCase());
          }).toList();

          if (filteredList.isEmpty) {
            return const Center(child: Text('Không tìm thấy ngành nào'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8.0, bottom: 80.0),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final n = filteredList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text(n.tenNganh, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Mã: ${n.maNganh} • Khoa: ${n.tenKhoa}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _hienForm(nganh: n)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _xoaNganh(n)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () => _hienForm(),
        tooltip: 'Thêm ngành mới',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}