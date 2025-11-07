class KhoaHoc {
  final int id;
  final String tenKhoaHoc;

  KhoaHoc({
    required this.id,
    required this.tenKhoaHoc,
  });

  factory KhoaHoc.fromJson(Map<String, dynamic> json) {
    return KhoaHoc(
      id: int.tryParse(json['id'].toString()) ?? 0,
      tenKhoaHoc: json['ten_khoa_hoc']?.toString() ?? '',
    );
  }
}