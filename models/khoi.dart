// File: models/khoi.dart

class KhoiKienThuc {
  final int id;
  final String maKhoi; // Thêm
  final String tenKhoi;

  KhoiKienThuc({
    required this.id,
    required this.maKhoi, // Thêm
    required this.tenKhoi,
  });

  factory KhoiKienThuc.fromJson(Map<String, dynamic> json) {
    return KhoiKienThuc(
      id: int.tryParse(json['id'].toString()) ?? 0,
      maKhoi: json['ma_khoi']?.toString() ?? '', // Thêm (xử lý null an toàn)
      tenKhoi: json['tenkhoi']?.toString() ?? '', // Xử lý null an toàn
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id.toString(),
    'ma_khoi': maKhoi, // Thêm
    'tenkhoi': tenKhoi,
  };
}