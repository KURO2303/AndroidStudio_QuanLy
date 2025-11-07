// File: models/kctdt_details.dart

class KctdtDetails {
  final ChuongTrinhInfo chuongTrinh;
  final List<KhoiKienThucPdf> khoiKienThuc;
  final int tongSoTinChi;

  KctdtDetails({
    required this.chuongTrinh,
    required this.khoiKienThuc,
    required this.tongSoTinChi,
  });

  factory KctdtDetails.fromJson(Map<String, dynamic> json) {
    return KctdtDetails(
      chuongTrinh: ChuongTrinhInfo.fromJson(json['chuongTrinh'] ?? {}),
      khoiKienThuc: (json['khoiKienThuc'] as List<dynamic>? ?? [])
          .map((khoi) => KhoiKienThucPdf.fromJson(khoi))
          .toList(),
      tongSoTinChi: int.tryParse(json['tongSoTinChi']?.toString() ?? '0') ?? 0,
    );
  }
}

class ChuongTrinhInfo {
  final String tenCt;
  final String tenNganh;
  final String hinhThuc;
  final String trinhDo;
  final String maNganh;
  final String khoaApDung;

  ChuongTrinhInfo({
    required this.tenCt,
    required this.tenNganh,
    required this.hinhThuc,
    required this.trinhDo,
    required this.maNganh,
    required this.khoaApDung,
  });

  factory ChuongTrinhInfo.fromJson(Map<String, dynamic> json) {
    return ChuongTrinhInfo(
      tenCt: json['tenCt'] ?? '',
      tenNganh: json['tenNganh'] ?? '',
      hinhThuc: json['hinhThuc'] ?? 'Chính quy',
      trinhDo: json['trinhDo'] ?? 'Đại học',
      maNganh: json['maNganh'] ?? '', // Sẽ được điền từ Flutter
      khoaApDung: json['khoaApDung'] ?? '', // Sẽ được điền từ Flutter
    );
  }
}

class KhoiKienThucPdf {
  final int id;
  final String tenKhoi;
  final bool isBatBuoc;
  final int tongTCBB;
  final int tongTCTC;
  final List<HocPhanPdf> hocPhan;

  KhoiKienThucPdf({
    required this.id,
    required this.tenKhoi,
    required this.isBatBuoc,
    required this.tongTCBB,
    required this.tongTCTC,
    required this.hocPhan,
  });

  factory KhoiKienThucPdf.fromJson(Map<String, dynamic> json) {
    return KhoiKienThucPdf(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      tenKhoi: json['tenKhoi'] ?? 'Khối không tên',
      isBatBuoc: json['isBatBuoc'] ?? true,
      tongTCBB: int.tryParse(json['tongTCBB']?.toString() ?? '0') ?? 0,
      tongTCTC: int.tryParse(json['tongTCTC']?.toString() ?? '0') ?? 0,
      hocPhan: (json['hocPhan'] as List<dynamic>? ?? [])
          .map((hp) => HocPhanPdf.fromJson(hp))
          .toList(),
    );
  }
}

class HocPhanPdf {
  final int id;
  final String maHp;
  final String tenHp;
  final int soTc;
  final int tcLt;
  final int tcTh;
  final String? hpTienQuyet;
  final String? hpHocTruoc;

  HocPhanPdf({
    required this.id,
    required this.maHp,
    required this.tenHp,
    required this.soTc,
    required this.tcLt,
    required this.tcTh,
    this.hpTienQuyet,
    this.hpHocTruoc,
  });

  factory HocPhanPdf.fromJson(Map<String, dynamic> json) {
    return HocPhanPdf(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      maHp: json['maHp'] ?? '',
      tenHp: json['tenHp'] ?? '',
      soTc: int.tryParse(json['soTc']?.toString() ?? '0') ?? 0,
      tcLt: int.tryParse(json['tcLt']?.toString() ?? '0') ?? 0,
      tcTh: int.tryParse(json['tcTh']?.toString() ?? '0') ?? 0,
      hpTienQuyet: json['hpTienQuyet'],
      hpHocTruoc: json['hpHocTruoc'],
    );
  }
}