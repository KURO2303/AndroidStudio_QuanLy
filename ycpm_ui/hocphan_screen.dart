import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/hocphan.dart';
import 'hocphan_form.dart';

class HocPhanScreen extends StatefulWidget {
  const HocPhanScreen({super.key});

  @override
  State<HocPhanScreen> createState() => _HocPhanScreenState();
}

class _HocPhanScreenState extends State<HocPhanScreen> {
  final ApiService api = ApiService();
  late Future<List<HocPhan>> futureHocPhan;

  List<HocPhan> _allHP = [];
  List<HocPhan> _filteredHP = [];
  String _keyword = "";

  @override
  void initState() {
    super.initState();
    futureHocPhan = api.getHocPhan();
  }

  Future<void> _refresh() async {
    setState(() {
      futureHocPhan = api.getHocPhan();
    });
    await futureHocPhan;
  }

  void _filter(String key) {
    setState(() {
      _keyword = key.toLowerCase();
      _filteredHP = _allHP.where((hp) {
        return hp.tenHp.toLowerCase().contains(_keyword);
      }).toList();
    });
  }

  void _add() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HocPhanFormPage()),
    );
    if (result == true) {
      _refresh();
    }
  }

  void _edit(HocPhan hp) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HocPhanFormPage(editHP: hp)),
    );
    if (result == true) {
      _refresh();
    }
  }

  void _delete(HocPhan hp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa học phần "${hp.tenHp}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await api.deleteHocPhan(hp.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Xóa thành công!' : 'Xóa thất bại.'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
      _refresh();
    }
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
          decoration: InputDecoration(
            hintText: "Tìm kiếm theo tên học phần...",
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25.0),
              borderSide: BorderSide.none,
            ),
            hintStyle: const TextStyle(color: Colors.grey),
          ),
          onChanged: _filter,
        ),
      ),
      body: FutureBuilder<List<HocPhan>>(
        future: futureHocPhan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          _allHP = snapshot.data ?? [];
          final list = _keyword.isEmpty ? _allHP : _filteredHP;

          if (list.isEmpty) {
            return const Center(child: Text("Không có học phần nào"));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8.0, bottom: 80.0),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final hp = list[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text("${hp.tenHp} (${hp.maHp})", style: const TextStyle(fontWeight: FontWeight.bold)),

                    // SỬA ĐỔI: Thêm lại đầy đủ thông tin vào subtitle
                    subtitle: Text(
                      "Số TC: ${hp.soTc} (LT: ${hp.soTcLt}, TH: ${hp.soTcTh})\n"
                          "Tiên quyết: ${hp.hpTienQuyet ?? '-'}\n"
                          "Song hành: ${hp.hpSongHanh ?? '-'}\n"
                          "Học trước: ${hp.hpHocTruoc ?? '-'}\n"
                          "Khoa quản lý: ${hp.tenkhoa}",
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _edit(hp),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _delete(hp),
                        ),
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
        onPressed: _add,
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}