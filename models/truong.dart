import 'khoa.dart';

class Truong {
  final int id;
  final String tentruong;
  final String maTruong;
  final List<Khoa> khoa;

  Truong({
    required this.id,
    required this.tentruong,
    required this.maTruong,
    required this.khoa,
  });

  factory Truong.fromJson(Map<String, dynamic> j) => Truong(
    id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
    maTruong: j['ma_truong'] ?? '',
    tentruong: j['tentruong'] ?? '',
    khoa: (j['khoa'] as List?)
        ?.whereType<Map<String, dynamic>>()
        .map((e) => Khoa.fromJson(e))
        .toList() ??
        [],
  );

  Truong copyWith({
    int? id,
    String? tentruong,
    List<Khoa>? khoa,
  }) {
    return Truong(
      id: id ?? this.id,
      maTruong: maTruong ?? this.maTruong,
      tentruong: tentruong ?? this.tentruong,
      khoa: khoa ?? this.khoa,
    );
  }
}
