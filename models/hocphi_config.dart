class HocPhiConfig {
  final int id;
  final int chuongtrinhId;
  final int khoahocId; // Sửa 1: Đổi namHoc thành khoahocId
  final double giaMoiTinChi;
  final String? ghiChu;
  final bool isActive;

  final String? tenChuongTrinh;
  final String? tenKhoaHoc; // Sửa 2: Thêm tenKhoaHoc
  final int? tongTinChi;

  HocPhiConfig({
    required this.id,
    required this.chuongtrinhId,
    required this.khoahocId, // Sửa 3
    required this.giaMoiTinChi,
    this.ghiChu,
    required this.isActive,
    this.tenChuongTrinh,
    this.tenKhoaHoc, // Sửa 4
    this.tongTinChi,
  });

  factory HocPhiConfig.fromJson(Map<String, dynamic> json) {
    return HocPhiConfig(
      id: int.tryParse(json['id'].toString()) ?? 0,
      chuongtrinhId: int.tryParse(json['chuongtrinh_id'].toString()) ?? 0,
      khoahocId: int.tryParse(json['khoahoc_id'].toString()) ?? 0, // Sửa 5
      giaMoiTinChi: double.tryParse(json['gia_moi_tin_chi'].toString()) ?? 0.0,
      ghiChu: json['ghi_chu'],
      isActive: (int.tryParse(json['is_active']?.toString() ?? '1') ?? 1) == 1,
      tenChuongTrinh: json['ten_ct'],
      tenKhoaHoc: json['ten_khoa_hoc'], // Sửa 6
      tongTinChi: int.tryParse(json['tong_tin_chi']?.toString() ?? '0'),
    );
  }
}