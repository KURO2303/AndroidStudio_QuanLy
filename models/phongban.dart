import 'nhanvien.dart';

class PhongBan {
  final int id;
  final String maPhongBan;
  final String tenphongban;
  final int khoaId;
  final List<NhanVien> nhanvien;
  final String? tenKhoa; // (Tùy chọn) Có thể bạn cũng muốn tên khoa
  final String? tenTruong;

  PhongBan({
    required this.id,
    required this.maPhongBan,
    required this.tenphongban,
    required this.khoaId,
    required this.nhanvien,
    this.tenKhoa,
    this.tenTruong,
  });

  factory PhongBan.fromJson(Map<String, dynamic> j) => PhongBan(
    id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
    maPhongBan: j['ma_phongban'] ?? '',
    tenphongban: j['tenphongban'] ?? '',

    khoaId: int.tryParse(j['khoa_id']?.toString() ?? '') ?? 0,

    // SỬA LỖI: Thêm 2 dòng này để đọc dữ liệu từ JSON
    tenKhoa: j['tenkhoa'] ?? '',
    tenTruong: j['tentruong'] ?? '',

    nhanvien: (j['nhanvien'] as List?)
        ?.whereType<Map<String,dynamic>>()
        .map((e) => NhanVien.fromJson(e))
        .toList() ??
        [],
  );

  Map<String, String> toMap() {
    return {
      'id': id.toString(),
      'tenphongban': tenphongban,
      'khoa_id': khoaId.toString(),
      'ma_phongban': maPhongBan,
      'tenKhoa': tenKhoa ?? '',
      'tenTruong': tenTruong ?? '',
    };
  }

  PhongBan copyWith({
    int? id,
    String? maPhongBan, // SỬA 3: Thêm tham số này
    String? tenphongban,
    int? khoaId,
    List<NhanVien>? nhanvien,
    String? tenKhoa,
    String? tenTruong,
  }) {
    return PhongBan(
      id: id ?? this.id,
      maPhongBan: maPhongBan ?? this.maPhongBan, // Giờ nó đã hoạt động
      tenphongban: tenphongban ?? this.tenphongban,
      khoaId: khoaId ?? this.khoaId,
      nhanvien: nhanvien ?? this.nhanvien,
      tenKhoa: tenKhoa ?? this.tenKhoa,
      tenTruong: tenTruong ?? this.tenTruong,
    );
  }
}
