import 'phongban.dart';

class Khoa {
  final int id;
  final String maKhoa;
  final String tenkhoa;
  final int truonghocId;
  final List<PhongBan> phongban;

  Khoa({
    required this.id,
    required this.maKhoa,
    required this.tenkhoa,
    required this.truonghocId,
    required this.phongban,
  });

  factory Khoa.fromJson(Map<String, dynamic> j) => Khoa(
    id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
    maKhoa: j['ma_khoa'] ?? '',
    tenkhoa: j['tenkhoa'] ?? '',
    truonghocId: int.tryParse(j['truonghoc_id']?.toString() ?? '') ?? 0,
    phongban: (j['phongban'] as List?)
        ?.whereType<Map<String, dynamic>>()
        .map((e) => PhongBan.fromJson(e))
        .toList() ??
        [],
  );

  Khoa copyWith({
    int? id,
    String? tenkhoa,
    int? truonghocId,
    List<PhongBan>? phongban,
  }) {
    return Khoa(
      id: id ?? this.id,
      maKhoa: maKhoa ?? this.maKhoa,
      tenkhoa: tenkhoa ?? this.tenkhoa,
      truonghocId: truonghocId ?? this.truonghocId,
      phongban: phongban ?? this.phongban,
    );
  }
}
