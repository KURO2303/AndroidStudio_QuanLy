import 'dart:convert';

ChuongTrinh chuongTrinhFromJson(String str) => ChuongTrinh.fromJson(json.decode(str));

String chuongTrinhToJson(ChuongTrinh data) => json.encode(data.toJson());

class ChuongTrinh {
  final int id;
  final String tenCt;
  final int nganhId;
  final String? tenNganh; // Thêm thuộc tính này

  ChuongTrinh({
    required this.id,
    required this.tenCt,
    required this.nganhId,
    this.tenNganh, // Thêm vào constructor
  });

  factory ChuongTrinh.fromJson(Map<String, dynamic> json) => ChuongTrinh(
    id: int.tryParse(json["id"].toString()) ?? 0,
    tenCt: json["ten_ct"] ?? '',
    nganhId: int.tryParse(json["nganh_id"].toString()) ?? 0,
    tenNganh: json["ten_nganh"], // Thêm dòng này
  );
  Map<String, dynamic> toJson() => {
    "id": id,
    // Chuyển đổi từ camelCase sang snake_case để gửi lên API
    "ten_ct": tenCt,
    "nganh_id": nganhId,
  };
}