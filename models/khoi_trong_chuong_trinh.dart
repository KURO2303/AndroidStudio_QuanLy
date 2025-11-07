class KhoiTrongChuongTrinh {
  final int id;
  final int khoiId;
  final String tenKhoi;
  bool isBatBuoc;

  KhoiTrongChuongTrinh({
    required this.id,
    required this.khoiId,
    required this.tenKhoi,
    required this.isBatBuoc,
  });

  factory KhoiTrongChuongTrinh.fromJson(Map<String, dynamic> json) {
    return KhoiTrongChuongTrinh(
      id: int.tryParse(json['chuongtrinh_khoi_id'].toString()) ?? 0,
      khoiId: int.tryParse(json['id'].toString()) ?? 0, // Lấy id từ bảng khoi_kienthuc
      tenKhoi: json['tenkhoi'] ?? '',
      isBatBuoc: json['is_bat_buoc'] ?? true, // Mặc định là true nếu API không trả về
    );
  }
}