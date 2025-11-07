class Nganh {
  final int id;
  final String maNganh;
  final String tenNganh;
  final int khoaId;
  final String tenKhoa;

  Nganh({
    required this.id,
    required this.maNganh,
    required this.tenNganh,
    required this.khoaId,
    required this.tenKhoa,
  });

  factory Nganh.fromJson(Map<String, dynamic> json) {
    return Nganh(
      id: int.tryParse(json['id'].toString()) ?? 0,
      maNganh: json['ma_nganh']?.toString() ?? '',
      tenNganh: json['ten_nganh']?.toString() ?? '',
      khoaId: int.tryParse(json['khoa_id'].toString()) ?? 0,
      tenKhoa: json['tenkhoa']?.toString() ?? '',
    );
  }
}