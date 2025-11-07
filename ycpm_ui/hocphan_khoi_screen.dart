import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/khoa.dart';
import '../models/nganh.dart';
import '../models/khoi.dart';
import '../models/hocphan.dart';
import '../models/chuongtrinh.dart'; // Cần import ChuongTrinh

class HocPhanKhoiScreen extends StatefulWidget {
  const HocPhanKhoiScreen({super.key});

  @override
  State<HocPhanKhoiScreen> createState() => _HocPhanKhoiScreenState();
}

class _HocPhanKhoiScreenState extends State<HocPhanKhoiScreen> {
  final ApiService api = ApiService();

  // Dữ liệu từ API
  List<Khoa> dsKhoa = [];
  List<Nganh> dsNganh = [];
  List<KhoiKienThuc> dsKhoi = [];
  List<HocPhan> dsHocPhanGoc = [];

  // Dữ liệu người dùng chọn
  int? selectedKhoaId;
  int? selectedNganhId;
  final TextEditingController _tenCTController = TextEditingController();

  // Trạng thái của màn hình
  bool isLoading = false;
  bool _showEditor = false;

  // State mới để lưu trạng thái checkbox và học phần đã thêm
  Map<int, bool> _khoiBatBuocStatus = {};
  Map<int, List<HocPhan>> hocPhanDaThemVaoKhoi = {};

  @override
  void initState() {
    super.initState();
    _loadDsKhoa();
  }

  // ===================== CÁC HÀM TẢI DỮ LIỆU =====================
  Future<void> _loadDsKhoa() async {
    setState(() => isLoading = true);
    try {
      dsKhoa = await api.getKhoa();
    } catch (e) {
      _showErrorSnackBar('Lỗi tải danh sách khoa: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _loadDsNganhTheoKhoa(int khoaId) async {
    setState(() => isLoading = true);
    dsNganh = [];
    selectedNganhId = null;
    try {
      dsNganh = await api.getNganhTheoKhoa(khoaId);
    } catch (e) {
      _showErrorSnackBar('Lỗi tải danh sách ngành: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ===================== CÁC HÀM XỬ LÝ SỰ KIỆN =====================
  void _onKhoaChanged(int? khoaId) {
    setState(() {
      selectedKhoaId = khoaId;
      selectedNganhId = null;
      dsNganh = [];
      _showEditor = false;
    });
    if (khoaId != null) {
      _loadDsNganhTheoKhoa(khoaId);
    }
  }

  void _onNganhChanged(int? nganhId) {
    setState(() {
      selectedNganhId = nganhId;
      _showEditor = false;
    });
  }

  Future<void> _handleTaoVaBatDauPhanKhoi() async {
    final tenCT = _tenCTController.text.trim();
    if (selectedKhoaId == null || selectedNganhId == null || tenCT.isEmpty) {
      _showErrorSnackBar('Vui lòng chọn khoa, ngành và nhập tên chương trình!');
      return;
    }

    setState(() => isLoading = true);
    try {
      final khoiList = await api.getKhoiTheoKhoa(selectedKhoaId!);
      final hocPhanList = await api.getHocPhanByKhoa(selectedKhoaId!);

      setState(() {
        dsKhoi = khoiList;
        dsHocPhanGoc = hocPhanList;
        _khoiBatBuocStatus = { for (var k in dsKhoi) k.id : false };
        hocPhanDaThemVaoKhoi = { for (var k in dsKhoi) k.id : [] };
        _showEditor = true;
      });
    } catch (e) {
      _showErrorSnackBar('Đã xảy ra lỗi khi tải dữ liệu: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleLuuToanBoChuongTrinh() async {
    final tenCT = _tenCTController.text.trim();
    if (selectedNganhId == null || tenCT.isEmpty) return;

    setState(() => isLoading = true);

    try {
      final newCtId = await api.createChuongTrinh(tenCT, selectedNganhId!);

      if (newCtId != null) {
        List<Future<bool>> tasks = [];

        _khoiBatBuocStatus.forEach((khoiId, isBatBuoc) {
          tasks.add(api.addChuongTrinhKhoi(newCtId, khoiId, isBatBuoc));
        });

        hocPhanDaThemVaoKhoi.forEach((khoiId, listHocPhan) {
          for (var hocPhan in listHocPhan) {
            tasks.add(api.addHocPhanToKhoiCT(hocPhan.id!, khoiId, newCtId));
          }
        });

        final results = await Future.wait(tasks);

        if (results.every((success) => success)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lưu chương trình thành công!'), backgroundColor: Colors.green),
          );
          setState(() {
            selectedKhoaId = null;
            selectedNganhId = null;
            dsNganh = [];
            _tenCTController.clear();
            _showEditor = false;
          });
        } else {
          _showErrorSnackBar('Có lỗi xảy ra trong quá trình lưu chi tiết chương trình.');
        }
      } else {
        _showErrorSnackBar('Tạo chương trình thất bại.');
      }
    } catch (e) {
      _showErrorSnackBar('Lỗi nghiêm trọng khi lưu: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ===================== CHỨC NĂNG SAO CHÉP =====================
  Future<void> _showCopyProgramDialog() async {
    final ChuongTrinh? programToCopy = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn chương trình để sao chép'),
        content: SizedBox(
          width: double.maxFinite,
          child: FutureBuilder<List<ChuongTrinh>>(
            future: api.getAllChuongTrinhHoc(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Không có chương trình nào.'));
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final program = snapshot.data![index];
                  return ListTile(
                    title: Text(program.tenCt),
                    subtitle: Text('Ngành: ${program.tenNganh ?? ''}'),
                    onTap: () => Navigator.of(context).pop(program),
                  );
                },
              );
            },
          ),
        ),
      ),
    );

    if (programToCopy != null) {
      _handleCopyProgram(programToCopy);
    }
  }

  Future<void> _handleCopyProgram(ChuongTrinh programToCopy) async {
    setState(() => isLoading = true);
    try {
      final hocPhanCanCopy = await api.getHocPhanByCT(programToCopy.id);

      hocPhanDaThemVaoKhoi.clear();
      for (var khoi in dsKhoi) {
        hocPhanDaThemVaoKhoi[khoi.id] = [];
      }

      for (var hp in hocPhanCanCopy) {
        if (hp.khoi_id != null && hocPhanDaThemVaoKhoi.containsKey(hp.khoi_id)) {
          final hocPhanGoc = dsHocPhanGoc.firstWhere((hpg) => hpg.id == hp.id, orElse: () => hp);
          hocPhanDaThemVaoKhoi[hp.khoi_id]!.add(hocPhanGoc);
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã sao chép cấu trúc thành công!'), backgroundColor: Colors.blue),
      );
    } catch (e) {
      _showErrorSnackBar('Lỗi khi sao chép chương trình: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
  // ===================== KẾT THÚC SAO CHÉP =====================

  void _showAddHocPhanDialog(KhoiKienThuc khoi) async {
    final tatCaHocPhanDaThem = hocPhanDaThemVaoKhoi.values.expand((list) => list).map((hp) => hp.id).toSet();
    final hocPhanChuaGan = dsHocPhanGoc.where((hp) => !tatCaHocPhanDaThem.contains(hp.id)).toList();

    if (hocPhanChuaGan.isEmpty) {
      _showErrorSnackBar('Tất cả học phần của khoa đã được phân vào các khối.');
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
      setState(() {
        hocPhanDaThemVaoKhoi[khoi.id]?.add(selectedHocPhan);
      });
    }
  }

  void _removeHocPhanFromKhoi(HocPhan hocPhan, KhoiKienThuc khoi) {
    setState(() {
      hocPhanDaThemVaoKhoi[khoi.id]?.removeWhere((hp) => hp.id == hocPhan.id);
    });
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  // ===================== CÁC WIDGETS CON =====================
  Widget _buildFormChon() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          value: selectedKhoaId,
          decoration: const InputDecoration(labelText: '1. Chọn Khoa', border: OutlineInputBorder()),
          items: dsKhoa.map((k) => DropdownMenuItem(value: k.id, child: Text(k.tenkhoa))).toList(),
          onChanged: _onKhoaChanged,
        ),
        if (selectedKhoaId != null) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: selectedNganhId,
            decoration: const InputDecoration(labelText: '2. Chọn Ngành', border: OutlineInputBorder()),
            items: dsNganh.map((n) => DropdownMenuItem(value: n.id, child: Text(n.tenNganh))).toList(),
            onChanged: _onNganhChanged,
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _tenCTController,
          decoration: const InputDecoration(labelText: '3. Nhập tên chương trình', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          icon: const Icon(Icons.arrow_downward),
          label: const Text('Tiếp tục phân khối & học phần'),
          onPressed: (selectedNganhId != null) ? _handleTaoVaBatDauPhanKhoi : null,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ],
    );
  }

  Widget _buildChuongTrinhEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Theme.of(context).primaryColorLight,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _tenCTController.text.trim(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                // NÚT SAO CHÉP
                IconButton(
                  icon: const Icon(Icons.copy_all_outlined),
                  tooltip: 'Sao chép từ chương trình có sẵn',
                  onPressed: _showCopyProgramDialog, // Luôn bật
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _handleLuuToanBoChuongTrinh,
                  icon: const Icon(Icons.save),
                  label: const Text('Lưu Chương Trình'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: dsKhoi.length,
            itemBuilder: (context, index) {
              final khoi = dsKhoi[index];
              return _buildKhoiItem(khoi);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildKhoiItem(KhoiKienThuc khoi) {
    final dsHocPhanTrongKhoi = hocPhanDaThemVaoKhoi[khoi.id] ?? [];
    final int totalHP = dsHocPhanTrongKhoi.length;
    final int totalTC = dsHocPhanTrongKhoi.fold(0, (sum, hp) => sum + (hp.soTc ?? 0));
    final bool isBatBuoc = _khoiBatBuocStatus[khoi.id] ?? true;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Checkbox(
          value: isBatBuoc,
          onChanged: (bool? newValue) {
            if (newValue != null) {
              setState(() {
                _khoiBatBuocStatus[khoi.id] = newValue;
              });
            }
          },
        ),
        title: Text(khoi.tenKhoi, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Tổng số HP: $totalHP; Tổng số TC: $totalTC'),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        children: [
          if (dsHocPhanTrongKhoi.isNotEmpty)
            ...dsHocPhanTrongKhoi.map((hp) => ListTile(
              dense: true,
              leading: const Icon(Icons.circle, size: 8),
              title: Text(hp.tenHp),
              subtitle: Text("Số TC: ${hp.soTc}"),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                onPressed: () => _removeHocPhanFromKhoi(hp, khoi),
                tooltip: 'Xóa học phần khỏi khối',
              ),
            )),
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

  // ===================== HÀM BUILD CHÍNH =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Tạo Chương trình đào tạo'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            _buildFormChon(),
            if (_showEditor) const Divider(height: 32, thickness: 1),
            if (_showEditor) Expanded(child: _buildChuongTrinhEditor()),
          ],
        ),
      ),
    );
  }
}