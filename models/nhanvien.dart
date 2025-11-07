class NhanVien {
  int? id;
  String hoten;
  String ngaysinh;
  String gioitinh;
  String sodienthoai;
  String email;
  String phongban;
  int? phongbanId;
  String maNv;
  String? tenTruong;

  NhanVien({
    this.id,
    required this.hoten,
    this.ngaysinh = '',
    this.gioitinh = '',
    this.sodienthoai = '',
    this.email = '',
    this.phongban = '',
    this.phongbanId,
    this.maNv = '',
    this.tenTruong,
  });

  factory NhanVien.fromJson(Map<String, dynamic> json) {
    return NhanVien(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,

      maNv: json['ma_nv']?.toString() ?? '',

      hoten: json['hoten'] ?? json['ten'] ?? '',
      ngaysinh: json['ngaysinh'] ?? '',
      gioitinh: json['gioitinh'] ?? '',
      sodienthoai: json['sodienthoai'] ?? json['sdt'] ?? '',
      email: json['email'] ?? '',
      phongban: json['phongban']?.toString() ?? '',
      phongbanId: json['phongban_id'] != null
          ? int.tryParse(json['phongban_id'].toString())
          : null,
      tenTruong: json['tentruong']?.toString() ?? '',
    );
  }

  Map<String, String> toMap() {
    return {
      'ma_nv': maNv,
      'hoten': hoten,
      'ngaysinh': ngaysinh,
      'gioitinh': gioitinh,
      'sodienthoai': sodienthoai,
      'email': email,
      'phongban_id': phongbanId?.toString() ?? '',
    };
  }
}