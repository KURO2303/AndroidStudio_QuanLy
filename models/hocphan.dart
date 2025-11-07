class HocPhan {
  final int id;
  final String maHp;
  final String tenHp;
  final int soTc;
  final int soTcLt;
  final int soTcTh;
  final String? hpTienQuyet; // có thể null
  final String? hpSongHanh; // có thể null
  final String? hpHocTruoc; // có thể null
  final String tenkhoa;
  final int? khoi_id; // mới thêm, default null

  HocPhan({
    required this.id,
    required this.maHp,
    required this.tenHp,
    required this.soTc,
    required this.soTcLt,
    required this.soTcTh,
    this.hpTienQuyet,
    this.hpSongHanh,
    this.hpHocTruoc,
    required this.tenkhoa,
    this.khoi_id, // default null
  });

  factory HocPhan.fromJson(Map<String, dynamic> json) {
    return HocPhan(
      id: int.parse(json['id'].toString()),
      maHp: json['ma_hp'] ?? '',
      tenHp: json['ten_hp'] ?? '',
      soTc: int.parse(json['so_tc'].toString()),
      soTcLt: int.parse(json['so_tc_lt'].toString()),
      soTcTh: int.parse(json['so_tc_th'].toString()),
      hpTienQuyet: json['ten_tienquyet']?.toString(),
      hpSongHanh: json['ten_songhanh']?.toString(),
      hpHocTruoc: json['ten_hoctruoc']?.toString(),
      tenkhoa: json['tenkhoa'] ?? '',
      khoi_id: json['khoi_id'] != null ? int.tryParse(json['khoi_id'].toString()) : null,
    );
  }
}