import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/api_service.dart';
import '../models/hocphi_config.dart';
import 'hocphi_form.dart';

class HocPhiScreen extends StatefulWidget {
  final Key? key; // Thêm key
  const HocPhiScreen({this.key}) : super(key: key); // Sửa constructor

  @override
  // Đổi tên State thành public
  HocPhiScreenState createState() => HocPhiScreenState();
}

// Đổi tên State thành public
class HocPhiScreenState extends State<HocPhiScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<HocPhiConfig>> _futureHocPhi;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  // Hàm refreshData để tải lại danh sách học phí hiện hành
  Future<void> refreshData() async {
    setState(() {
      _futureHocPhi = _apiService.getActiveHocPhiConfigs();
    });
    await _futureHocPhi;
  }

  // Hàm xử lý khi nhấn nút xóa (logic hoàn tác)
  Future<void> _xoaHocPhi(HocPhiConfig hocPhi) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa/hoàn tác'),
        content: Text('Bạn có chắc chắn muốn xóa thiết lập cho "${hocPhi.tenChuongTrinh}" - "${hocPhi.tenKhoaHoc}" không?\n\nHệ thống sẽ tự động kích hoạt lại bản ghi cũ gần nhất (nếu có).'),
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
      final ok = await _apiService.deleteHocPhiConfig(hocPhi.id);
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xóa và hoàn tác thành công!'), backgroundColor: Colors.green),
        );
        refreshData();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xóa/hoàn tác thất bại!'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Hàm định dạng tiền tệ VNĐ
  String _formatCurrency(double amount) {
    return '${NumberFormat("#,##0", "vi_VN").format(amount)} VNĐ';
  }

  // Hàm điều hướng đến trang thêm mới học phí
  void _themHocPhi() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const HocPhiForm()),
    );
    if (result == true) {
      refreshData();
    }
  }

  // Hàm hiển thị dialog lịch sử học phí
  Future<void> _showHistoryDialog(HocPhiConfig currentConfig) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Gọi API với khoahocId
      final historyList = await _apiService.getHocPhiHistory(currentConfig.chuongtrinhId, currentConfig.khoahocId);
      Navigator.pop(context); // Đóng loading

      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 50)); // Đợi context ổn định

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('Lịch sử học phí\n${currentConfig.tenChuongTrinh ?? ''} - ${currentConfig.tenKhoaHoc ?? ''}'),
            content: SizedBox(
              width: double.maxFinite,
              child: historyList.isEmpty
                  ? const Text('Không có dữ liệu lịch sử.')
                  : ListView.builder(
                shrinkWrap: true,
                itemCount: historyList.length,
                itemBuilder: (context, index) {
                  final historyItem = historyList[index];
                  final tongHocPhi = (historyItem.tongTinChi ?? 0) * historyItem.giaMoiTinChi;

                  double? percentageChange;
                  if (index + 1 < historyList.length) {
                    final previousItem = historyList[index + 1];
                    if (previousItem.giaMoiTinChi > 0) {
                      percentageChange = ((historyItem.giaMoiTinChi - previousItem.giaMoiTinChi) / previousItem.giaMoiTinChi) * 100;
                    }
                  }

                  return ListTile(
                    dense: true,
                    leading: Icon(
                      historyItem.isActive ? Icons.check_circle : Icons.history_toggle_off_outlined,
                      color: historyItem.isActive ? Colors.green : Colors.grey,
                      size: 18,
                    ),
                    title: Text('Giá/tín chỉ: ${_formatCurrency(historyItem.giaMoiTinChi)}'),
                    subtitle: Text('Tổng TC: ${historyItem.tongTinChi ?? 'N/A'} • Tổng HP: ${_formatCurrency(tongHocPhi)}'),
                    trailing: percentageChange != null
                        ? Text(
                      '${percentageChange > 0 ? '+' : ''}${percentageChange.toStringAsFixed(2)}%',
                      style: TextStyle(color: percentageChange >= 0 ? Colors.green : Colors.red, fontSize: 12),
                    )
                        : const Text('-'),
                  );
                },
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Đóng')),
            ],
          );
        },
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Đóng loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải lịch sử: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Học phí đã thiết lập'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: refreshData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refreshData,
        child: FutureBuilder<List<HocPhiConfig>>(
          future: _futureHocPhi,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Lỗi tải dữ liệu: ${snapshot.error}'));
            }
            if (snapshot.data == null || snapshot.data!.isEmpty) {
              return const Center(child: Text('Chưa có thiết lập học phí nào.'));
            }

            final hocPhiList = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
              itemCount: hocPhiList.length,
              itemBuilder: (context, index) {
                final hocPhi = hocPhiList[index];
                final tongHocPhi = (hocPhi.tongTinChi ?? 0) * hocPhi.giaMoiTinChi;
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo.shade50,
                      child: const Icon(Icons.monetization_on_outlined, color: Colors.indigo),
                    ),
                    title: Text(hocPhi.tenChuongTrinh ?? 'Chương trình không tên', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Khóa học áp dụng: ${hocPhi.tenKhoaHoc ?? ''}'), // Hiển thị tên Khóa học
                        Text(
                          'Tổng học phí: ${_formatCurrency(tongHocPhi)}',
                          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                        ),
                        if (hocPhi.ghiChu != null && hocPhi.ghiChu!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text('Ghi chú: ${hocPhi.ghiChu}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
                          ),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.history_outlined, color: Colors.blueGrey),
                          tooltip: 'Xem lịch sử thay đổi',
                          onPressed: () => _showHistoryDialog(hocPhi),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          tooltip: 'Xóa (Hoàn tác)',
                          onPressed: () => _xoaHocPhi(hocPhi),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_hocphi', // Thêm heroTag duy nhất
        onPressed: _themHocPhi,
        backgroundColor: Colors.indigo,
        tooltip: 'Thiết lập học phí mới',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}