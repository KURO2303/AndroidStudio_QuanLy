import 'package:flutter/material.dart';
import 'package:untitled1/YCPM/models/api_service.dart';
import 'package:untitled1/YCPM/models/truong.dart';
import 'package:untitled1/YCPM/models/khoa.dart';
import 'package:untitled1/YCPM/models/phongban.dart';
import 'package:untitled1/YCPM/ycpm_ui/nhanvien_form.dart';

class TruongPage extends StatefulWidget {
  const TruongPage({super.key});
  @override
  State<TruongPage> createState() => _TruongPageState();
}

class _TruongPageState extends State<TruongPage> {
  final ApiService api = ApiService();
  late Future<List<Truong>> futureTruong;

  List<Truong> _allTruong = [];
  List<Truong> _filteredTruong = [];
  String _keyword = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      futureTruong = api.getTruong();
    });
    // Lấy dữ liệu để lưu vào _allTruong cho việc tìm kiếm
    final data = await futureTruong;
    setState(() {
      _allTruong = data.whereType<Truong>().toList();
      _filteredTruong = _allTruong;
    });
    _filter();
  }

  void _filter() {
    final keyword = _searchController.text.toLowerCase();
    if (keyword.isEmpty) {
      setState(() {
        _filteredTruong = _allTruong;
      });
      return;
    }

    // Logic lọc nâng cao (Tìm kiếm sâu)
    List<Truong> results = [];
    for (final truong in _allTruong) {
      bool truongMatch = (truong.tentruong ?? '').toLowerCase().contains(keyword) ||
          (truong.maTruong ?? '').toLowerCase().contains(keyword);

      List<Khoa> matchingKhoas = [];
      for (final khoa in truong.khoa ?? []) {
        bool khoaMatch = (khoa.tenkhoa ?? '').toLowerCase().contains(keyword) ||
            (khoa.maKhoa ?? '').toLowerCase().contains(keyword);

        List<PhongBan> matchingPBs = [];
        for (final pb in khoa.phongban ?? []) {
          bool pbMatch = (pb.tenphongban ?? '').toLowerCase().contains(keyword) ||
              (pb.maPhongBan ?? '').toLowerCase().contains(keyword);
          if (pbMatch) {
            matchingPBs.add(pb);
          }
        }

        if (khoaMatch || matchingPBs.isNotEmpty) {
          matchingKhoas.add(khoa.copyWith(phongban: matchingPBs));
        }
      }

      if (truongMatch || matchingKhoas.isNotEmpty) {
        results.add(truong.copyWith(khoa: truongMatch ? truong.khoa : matchingKhoas));
      }
    }

    setState(() {
      _keyword = keyword;
      _filteredTruong = results;
    });
  }

  Future<bool> _showConfirmDialog(String action, String content) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Xác nhận $action'),
        content: Text('Bạn có chắc chắn muốn $action "$content" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }
  // ===== HÀM HIỂN THỊ DIALOG CHUNG CHO 3 CẤP =====
  Future<Map<String, String>?> _showAddEditDialog({
    String? title,
    String? maLabel,
    String? tenLabel,
    String? maValue,
    String? tenValue,
  }) async {
    final formKey = GlobalKey<FormState>();
    final maController = TextEditingController(text: maValue ?? '');
    final tenController = TextEditingController(text: tenValue ?? '');

    return await showDialog<Map<String, String>?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title ?? 'Nhập thông tin'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: maController,
                decoration: InputDecoration(labelText: maLabel ?? 'Mã'),
                validator: (v) => (v == null || v.isEmpty) ? 'Không được để trống' : null,
              ),
              TextFormField(
                controller: tenController,
                decoration: InputDecoration(labelText: tenLabel ?? 'Tên'),
                validator: (v) => (v == null || v.isEmpty) ? 'Không được để trống' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, {
                  'ma': maController.text.trim(),
                  'ten': tenController.text.trim(),
                });
              }
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  // ===== TRƯỜNG =====
  Future<void> _addTruong() async {
    final result = await _showAddEditDialog(
      title: "Thêm Trường mới",
      maLabel: "Mã trường",
      tenLabel: "Tên trường",
    );
    if (result != null) {
      await api.addTruong({"ma_truong": result['ma']!, "tentruong": result['ten']!});
      _loadData();
    }
  }

  Future<void> _editTruong(Truong t) async {
    final result = await _showAddEditDialog(
      title: "Sửa Trường",
      maLabel: "Mã trường",
      tenLabel: "Tên trường",
      maValue: t.maTruong,
      tenValue: t.tentruong,
    );
    if (result != null) {
      await api.updateTruong({"id": t.id.toString(), "ma_truong": result['ma']!, "tentruong": result['ten']!});
      _loadData();
    }
  }

  Future<void> _deleteTruong(Truong truong) async {
    // 1. Hiển thị hộp thoại xác nhận
    final confirmed = await _showConfirmDialog("Xóa", truong.tentruong ?? 'mục này');
    if (confirmed == false) return; // Người dùng đã hủy

    try {
      // 2. Gọi API để xóa
      await api.deleteTruong(truong.id);
      _loadData(); // 3. Tải lại dữ liệu nếu thành công

      // 4. Hiển thị thông báo thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Xóa trường thành công!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      // 5. Bắt lỗi (ví dụ: lỗi không thể xóa vì còn Khoa bên trong)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi xóa trường: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ===== KHOA =====
  Future<void> _addKhoa(int truongId) async {
    final result = await _showAddEditDialog(
      title: "Thêm Khoa mới",
      maLabel: "Mã khoa",
      tenLabel: "Tên khoa",
    );
    if (result != null) {
      await api.addKhoa({
        "ma_khoa": result['ma']!,
        "tenkhoa": result['ten']!,
        "truonghoc_id": truongId.toString()
      });
      _loadData();
    }
  }

  Future<void> _editKhoa(Khoa k) async {
    final result = await _showAddEditDialog(
      title: "Sửa Khoa",
      maLabel: "Mã khoa",
      tenLabel: "Tên khoa",
      maValue: k.maKhoa,
      tenValue: k.tenkhoa,
    );
    if (result != null) {
      await api.updateKhoa({
        "id": k.id.toString(),
        "ma_khoa": result['ma']!,
        "tenkhoa": result['ten']!,
        "truonghoc_id": k.truonghocId.toString()
      });
      _loadData();
    }
  }

  Future<void> _deleteKhoa(Khoa khoa) async {
    final confirmed = await _showConfirmDialog("Xóa", khoa.tenkhoa ?? 'mục này');
    if (confirmed == false) return;

    try {
      await api.deleteKhoa(khoa.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Xóa khoa thành công!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi xóa khoa: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ===== PHÒNG BAN =====
  Future<void> _addPhongBan(int khoaId) async {
    final result = await _showAddEditDialog(
      title: "Thêm Phòng ban",
      maLabel: "Mã phòng ban",
      tenLabel: "Tên phòng ban",
    );
    if (result != null) {
      await api.addPhongBan({
        "ma_phongban": result['ma']!,
        "tenphongban": result['ten']!,
        "khoa_id": khoaId.toString()
      });
      _loadData();
    }
  }

  Future<void> _editPhongBan(PhongBan pb) async {
    final result = await _showAddEditDialog(
      title: "Sửa Phòng ban",
      maLabel: "Mã phòng ban",
      tenLabel: "Tên phòng ban",
      maValue: pb.maPhongBan,
      tenValue: pb.tenphongban,
    );
    if (result != null) {
      await api.updatePhongBan({
        "id": pb.id.toString(),
        "ma_phongban": result['ma']!,
        "tenphongban": result['ten']!,
        "khoa_id": pb.khoaId.toString()
      });
      _loadData();
    }
  }

  Future<void> _deletePhongBan(PhongBan pb) async {
    final confirmed = await _showConfirmDialog("Xóa", pb.tenphongban ?? 'mục này');
    if (confirmed == false) return;

    try {
      await api.deletePhongBan(pb.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Xóa phòng ban thành công!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi xóa phòng ban: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ===== BUILD UI =====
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
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: "Tìm kiếm Trường, Khoa, Phòng ban...",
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
      body: FutureBuilder<List<Truong>>(
        future: futureTruong,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && _allTruong.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError && _allTruong.isEmpty) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }

          final truongList = _filteredTruong;

          if (truongList.isEmpty) return const Center(child: Text('Không tìm thấy kết quả nào'));

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              itemCount: truongList.length,
              padding: const EdgeInsets.only(bottom: 80.0),
              itemBuilder: (context, index) {
                final truong = truongList[index];
                return ExpansionTile(
                  key: PageStorageKey('truong_${truong.id}'),
                  initiallyExpanded: _keyword.isNotEmpty,
                  title: Text("(${truong.maTruong}) ${truong.tentruong}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editTruong(truong)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteTruong(truong)),
                      IconButton(icon: const Icon(Icons.add), onPressed: () => _addKhoa(truong.id), tooltip: 'Thêm khoa'),
                    ],
                  ),
                  children: (truong.khoa ?? []).map((khoa) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: ExpansionTile(
                        key: PageStorageKey('khoa_${khoa.id}'),
                        initiallyExpanded: _keyword.isNotEmpty,
                        title: Text("(${khoa.maKhoa}) ${khoa.tenkhoa}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editKhoa(khoa)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteKhoa(khoa)),
                            IconButton(icon: const Icon(Icons.add), onPressed: () => _addPhongBan(khoa.id), tooltip: 'Thêm phòng ban'),
                          ],
                        ),
                        children: (khoa.phongban ?? []).map((pb) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: ExpansionTile(
                              key: PageStorageKey('pb_${pb.id}'),
                              initiallyExpanded: _keyword.isNotEmpty,
                              title: Text("(${pb.maPhongBan}) ${pb.tenphongban} (${(pb.nhanvien ?? []).length} NV)"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editPhongBan(pb)),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePhongBan(pb)),
                                ],
                              ),
                              children: (pb.nhanvien ?? []).map((nv) {
                                return Padding(
                                  padding: const EdgeInsets.only(left: 16.0),
                                  child: ListTile(
                                    leading: const Icon(Icons.person_outline),
                                    title: Text("(${nv.maNv}) ${nv.hoten}"),
                                    subtitle: Text(nv.email ?? ''),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                            icon: const Icon(Icons.edit_note, color: Colors.blueGrey),
                                            onPressed: () {
                                              Navigator.push(context, MaterialPageRoute(builder: (_) => NhanVienFormPage(editNV: nv)))
                                                  .then((_) => _loadData());
                                            }
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_truong', // Thêm Hero Tag
        onPressed: _addTruong,
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Thêm trường mới',
      ),
    );
  }
}