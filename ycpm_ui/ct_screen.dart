import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/chuongtrinh.dart';
import '../ycpm_ui/ct_form.dart';

class QuanLyChuongTrinhScreen extends StatefulWidget {
  const QuanLyChuongTrinhScreen({super.key});

  @override
  State<QuanLyChuongTrinhScreen> createState() =>
      _QuanLyChuongTrinhScreenState();
}

class _QuanLyChuongTrinhScreenState extends State<QuanLyChuongTrinhScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<ChuongTrinh>> _futureChuongTrinh;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _futureChuongTrinh = _apiService.getAllChuongTrinhHoc();
    });
  }

  void _navigateToEditScreen(ChuongTrinh chuongTrinh) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SuaChuongTrinhScreen(chuongTrinh: chuongTrinh),
      ),
    ).then((_) => _refreshData()); // Tự động làm mới danh sách khi quay lại
  }

  Future<void> _showDeleteConfirmDialog(ChuongTrinh chuongTrinh) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa chương trình "${chuongTrinh.tenCt}" không? Mọi dữ liệu liên quan cũng sẽ bị xóa.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Có, Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.deleteChuongTrinhHoc(chuongTrinh.id);
      if (success) {
        _showSnackBar('Xóa thành công!', Colors.green);
        _refreshData();
      } else {
        _showSnackBar('Xóa thất bại.', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Quản lý Chương trình học'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: FutureBuilder<List<ChuongTrinh>>(
        future: _futureChuongTrinh,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Không có chương trình học nào.'));
          }

          final chuongTrinhList = snapshot.data!;
          return ListView.builder(
            itemCount: chuongTrinhList.length,
            itemBuilder: (context, index) {
              final chuongTrinh = chuongTrinhList[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(chuongTrinh.tenCt, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Ngành: ${chuongTrinh.tenNganh ?? "Chưa xác định"}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _navigateToEditScreen(chuongTrinh),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteConfirmDialog(chuongTrinh),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}