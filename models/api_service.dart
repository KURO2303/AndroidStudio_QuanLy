import 'dart:convert';
import 'package:http/http.dart' as http;
import 'nhanvien.dart';
import 'phongban.dart';
import 'truong.dart';
import 'khoa.dart';
import 'hocphan.dart';
import 'khoi.dart';
import 'nganh.dart';
import 'chuongtrinh.dart';
import 'hocphi_config.dart';
import 'khoi_trong_chuong_trinh.dart';
import 'kctdt_details.dart';
import 'khoahoc.dart';

const String baseUrl = "http://192.168.1.40/quanly/";

class ApiService {
  // ================= NHÂN VIÊN =================
  Future<List<NhanVien>> getNhanVien() async {
    final res = await http.get(Uri.parse("${baseUrl}get_nhanvien.php"));
    if (res.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(res.body);
      if (json['success'] == true && json['data'] is List) {
        return (json['data'] as List).map((e) => NhanVien.fromJson(e)).toList();
      } else {
        return [];
      }
    } else {
      throw Exception('API lỗi: ${res.statusCode}');
    }
  }

  Future<bool> addNhanVien(NhanVien nv) async {
    final res = await http.post(
      Uri.parse("${baseUrl}add_nhanvien.php"),
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: nv.toMap(),
    );

    if (res.statusCode == 200) {
      try {
        final Map<String, dynamic> json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        return false;
      }
    }
    return false;
  }

  Future<bool> updateNhanVien(NhanVien nv) async {
    final body = nv.toMap();
    body['id'] = nv.id?.toString() ?? '';
    final res = await http.post(Uri.parse("${baseUrl}update_nhanvien.php"), body: body);
    if (res.statusCode == 200) {
      try {
        final Map<String, dynamic> json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        return false;
      }
    }
    return false;
  }

  Future<bool> deleteNhanVien(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_nhanvien.php"), body: {'id': id.toString()});
    if (res.statusCode == 200) {
      try {
        final Map<String, dynamic> json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        return false;
      }
    }
    return false;
  }


  // ================= PHÒNG BAN =================
  Future<List<PhongBan>> getPhongBan() async {
    final res = await http.get(Uri.parse("${baseUrl}get_phongban.php"));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => PhongBan.fromJson(e)).toList();
    } else {
      throw Exception('API lỗi khi lấy phòng ban: ${res.statusCode}');
    }
  }

  Future<bool> addPhongBan(Map<String, String> pb) async {
    final res = await http.post(Uri.parse("${baseUrl}add_phongban.php"), body: {
      'tenphongban': pb['tenphongban']!,
      'khoa_id': pb['khoa_id']!,
      'ma_phongban': pb['ma_phongban']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> updatePhongBan(Map<String, String> pb) async {
    final res = await http.post(Uri.parse("${baseUrl}update_phongban.php"), body: {
      'id': pb['id']!,
      'tenphongban': pb['tenphongban']!,
      'khoa_id': pb['khoa_id']!,
      'ma_phongban': pb['ma_phongban']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> deletePhongBan(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_phongban.php"), body: {'id': id.toString()});
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  // ================= TRƯỜNG =================
  Future<List<Truong>> getTruong() async {
    final res = await http.get(Uri.parse("${baseUrl}get_truong.php"));
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        final data = decoded['data'];
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map((e) => Truong.fromJson(e))
              .toList();
        }
      }
      return [];
    } else {
      throw Exception('API lỗi khi lấy trường: ${res.statusCode}');
    }
  }

  Future<bool> addTruong(Map<String, String> truong) async {
    final res = await http.post(Uri.parse("${baseUrl}add_truong.php"), body: {
      'tentruong': truong['tentruong']!,
      'ma_truong': truong['ma_truong']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> updateTruong(Map<String, String> truong) async {
    final res = await http.post(Uri.parse("${baseUrl}update_truong.php"), body: {
      'id': truong['id']!,
      'tentruong': truong['tentruong']!,
      'ma_truong': truong['ma_truong']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> deleteTruong(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_truong.php"), body: {'id': id.toString()});
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  // ================= KHOA =================
  Future<List<Khoa>> getKhoa() async {
    final res = await http.get(Uri.parse("${baseUrl}get_khoa.php"));
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['success'] == true && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => Khoa.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } else {
      throw Exception('API lỗi khi lấy khoa: ${res.statusCode}');
    }
  }


  Future<bool> addKhoa(Map<String, String> khoa) async {
    final res = await http.post(Uri.parse("${baseUrl}add_khoa.php"), body: {
      'tenkhoa': khoa['tenkhoa']!,
      'truonghoc_id': khoa['truonghoc_id']!, // sửa key đúng với cột trong DB
      'ma_khoa': khoa['ma_khoa']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> updateKhoa(Map<String, String> khoa) async {
    final res = await http.post(Uri.parse("${baseUrl}update_khoa.php"), body: {
      'id': khoa['id']!,
      'tenkhoa': khoa['tenkhoa']!,
      'truonghoc_id': khoa['truonghoc_id']!, // sửa key đúng
      'ma_khoa': khoa['ma_khoa']!,
    });
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }

  Future<bool> deleteKhoa(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_khoa.php"), body: {'id': id.toString()});
    return res.statusCode == 200 && res.body.toLowerCase().contains('success');
  }


  Future<bool> loginNhanVien(String hoten, String email) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login_nhanvien.php"),
      body: {
        'hoten': hoten,
        'email': email,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

  Future<bool> loginSinhVien(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login_sinhvien.php"),
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

  Future<bool> registerSinhVien(
      String hoten,
      String email,
      String password,
      String gioitinh,
      String masv,
      int khoaId,
      ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register.php"),
      body: {
        'hoten': hoten,
        'email': email,
        'password': password,
        'gioitinh': gioitinh,
        'masv': masv,
        'khoa_id': khoaId.toString(),
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

// ================= HỌC PHẦN =================
  Future<List<HocPhan>> getHocPhan() async {
    final res = await http.get(Uri.parse("${baseUrl}get_hocphan.php"));
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['success'] == true && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => HocPhan.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } else {
      throw Exception('API lỗi khi lấy học phần: ${res.statusCode}');
    }
  }

  // ==== ADD HỌC PHẦN ====
  Future<bool> addHocPhan(Map<String, String> data) async {
    final res = await http.post(
      Uri.parse("${baseUrl}add_hocphan.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (res.statusCode == 200) {
      try {
        final json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        print("Lỗi decode JSON: $e");
        return false;
      }
    }
    print("HTTP lỗi: ${res.statusCode}");
    return false;
  }


// ==== UPDATE HỌC PHẦN ====
  Future<bool> updateHocPhan(Map<String, String> data) async {
    final res = await http.post(
      Uri.parse("${baseUrl}update_hocphan.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (res.statusCode == 200) {
      try {
        final json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        print("Lỗi decode JSON: $e");
        return false;
      }
    }
    print("HTTP lỗi: ${res.statusCode}");
    return false;
  }


// ==== DELETE HỌC PHẦN ====
  Future<bool> deleteHocPhan(int id) async {
    final response = await http.post(
      Uri.parse('${baseUrl}delete_hocphan.php'),
      body: {
        "id": id.toString(),
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return decoded["success"] == true;
    } else {
      return false;
    }
  }

// ==== KHOI KIEN THUC ====
  Future<List<KhoiKienThuc>> getKhoiTheoKhoa(int khoaId) async {
    final res = await http.get(Uri.parse("${baseUrl}get_khoi.php?khoa_id=$khoaId"));
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['success'] == true && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => KhoiKienThuc.fromJson(e))
            .toList();
      }
    }
    return [];
  }

// ==== ADD / UPDATE HỌC PHẦN THEO KHỐI ====
  Future<bool> addHocPhanToKhoi(int hocPhanId, int? khoiId) async {
    final body = {
      "hocphan_id": hocPhanId.toString(),
      "khoi_id": khoiId?.toString() ?? '', // null sẽ gửi rỗng để PHP set NULL
    };
    final res = await http.post(
      Uri.parse("${baseUrl}update_hocphan_khoi.php"),
      body: body,
    );
    if (res.statusCode == 200) {
      try {
        final json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        print("Lỗi decode JSON: $e");
        return false;
      }
    }
    return false;
  }

// ==== DELETE HỌC PHẦN KHỎI KHỐI ====
  Future<bool> deleteHocPhanFromKhoi(int hocPhanId) async {
    // gửi khoi_id rỗng để PHP set khoi_id = NULL
    final body = {
      "hocphan_id": hocPhanId.toString(),
      "khoi_id": '',
    };
    final res = await http.post(
      Uri.parse("${baseUrl}update_hocphan_khoi.php"),
      body: body,
    );
    if (res.statusCode == 200) {
      try {
        final json = jsonDecode(res.body);
        return json['success'] == true;
      } catch (e) {
        print("Lỗi decode JSON: $e");
        return false;
      }
    }
    return false;
  }

// ==== GET HỌC PHẦN THEO KHOA ====
  Future<List<HocPhan>> getHocPhanByKhoa(int khoaId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/getHocPhanByKhoa.php?khoa_id=$khoaId'),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData['success'] == true) {
        return (jsonData['data'] as List)
            .map((e) => HocPhan.fromJson(e))
            .toList();
      }
    }
    return [];
  }

//=============== NGANH ===============
  Future<List<Nganh>> getNganh() async {
    final response = await http.get(Uri.parse('$baseUrl/get_nganh.php'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Nganh.fromJson(e)).toList();
    }
    throw Exception('Lỗi tải danh sách ngành');
  }

  Future<bool> addOrUpdateNganh({int? id, required String maNganh, required String tenNganh, required int khoaId}) async {
    final url = id == null ? '$baseUrl/add_nganh.php' : '$baseUrl/update_nganh.php';
    final body = id == null
        ? {'ma_nganh': maNganh, 'ten_nganh': tenNganh, 'khoa_id': khoaId.toString()}
        : {'id': id.toString(), 'ma_nganh': maNganh, 'ten_nganh': tenNganh, 'khoa_id': khoaId.toString()};

    final response = await http.post(
      Uri.parse(url),
      body: body,
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteNganh(int id) async {
    final response = await http.post(Uri.parse('$baseUrl/delete_nganh.php'),
        body: {'id': id.toString()});
    return response.statusCode == 200;
  }


// ================= CHUONG TRINH ===============
  Future<List<Nganh>> getNganhTheoKhoa(int khoaId) async {
    final response = await http.get(Uri.parse('$baseUrl/get_nganh_theokhoa.php?khoa_id=$khoaId'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Nganh.fromJson(e)).toList();
    } else {
      throw Exception('Không tải được ngành');
    }
  }

  Future<List<ChuongTrinh>> getCTTheoNganh(int nganhId) async {
    final response = await http.get(Uri.parse('$baseUrl/get_CT_theo_nganh.php?nganh_id=$nganhId'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ChuongTrinh.fromJson(e)).toList();
    } else {
      throw Exception('Không tải được chương trình');
    }
  }

  Future<List<KhoiTrongChuongTrinh>> getKhoiTheoCT(int ctId) async {
    final response = await http.get(Uri.parse('$baseUrl/get_khoi_theoCT.php?ct_id=$ctId'));
    if (response.statusCode == 200) {
      try {
        final List data = jsonDecode(response.body);
        return data.map((e) => KhoiTrongChuongTrinh.fromJson(e)).toList();
      } catch(e) {
        print("Lỗi decode JSON getKhoiTheoCT: $e");
        return [];
      }
    } else {
      throw Exception('Không tải được khối');
    }
  }

//==============KHỐI CÓ/KO BẮT BUỘC==============
  Future<bool> addChuongTrinhKhoi(int chuongtrinhId, int khoiId, bool isBatBuoc) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add_chuongtrinh_khoi.php'), // Gọi file PHP mới
      body: {
        'chuongtrinh_id': chuongtrinhId.toString(),
        'khoi_id': khoiId.toString(),
        'is_bat_buoc': isBatBuoc.toString(), // Gửi 'true' hoặc 'false'
      },
    );
    if (response.statusCode == 200) {
      try {
        final result = jsonDecode(response.body);
        return result['success'] == true;
      } catch(e) {
        print("Lỗi decode JSON addChuongTrinhKhoi: $e");
        return false;
      }
    }
    return false;
  }

  Future<bool> updateChuongTrinhKhoiBatBuoc(int chuongTrinhKhoiId, bool isBatBuoc) async {
    final response = await http.post(
      Uri.parse('$baseUrl/update_chuongtrinh_khoi_batbuoc.php'), // Gọi file PHP tương ứng
      body: {
        // Gửi ID của dòng trong bảng chuongtrinh_khoi
        'chuongtrinh_khoi_id': chuongTrinhKhoiId.toString(),
        // Gửi trạng thái mới ('true' hoặc 'false')
        'is_bat_buoc': isBatBuoc.toString(),
      },
    );
    if (response.statusCode == 200) {
      try {
        final result = jsonDecode(response.body);
        return result['success'] == true;
      } catch(e) {
        print("Lỗi decode JSON updateChuongTrinhKhoiBatBuoc: $e");
        return false;
      }
    }
    return false;
  }

  Future<List<HocPhan>> getHocPhanByCT(int ctId) async {
    final response = await http.get(Uri.parse('$baseUrl/get_hocphan_theoCT.php?ct_id=$ctId'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => HocPhan.fromJson(e)).toList();
    } else {
      throw Exception('Không tải được học phần');
    }
  }

  Future<bool> addHocPhanToKhoiCT(int hocphanId, int? khoiId, int chuongtrinhId) async {
    final body = {
      'hocphan_id': hocphanId,
      'khoi_id': khoiId,
      'chuongtrinh_id': chuongtrinhId,
    };

    // In ra dữ liệu đang gửi đi để kiểm tra
    print('Đang gửi đến API: ${jsonEncode(body)}');

    final response = await http.post(Uri.parse('$baseUrl/add_hocphan_khoiCT.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    // In ra TOÀN BỘ phản hồi từ server
    print('Phản hồi từ API: ${response.body}');

    try {
      final data = jsonDecode(response.body);
      // Kiểm tra xem JSON có key 'success' và giá trị của nó là true không
      return data.containsKey('success') && data['success'] == true;
    } catch (e) {
      // Nếu parse JSON vẫn lỗi thì in ra lỗi và trả về false
      print('Lỗi parse JSON: $e');
      return false;
    }

  }

  Future<int?> createChuongTrinh(String tenCT, int nganhId) async {
    final url = Uri.parse('$baseUrl/add_CT.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'ten_ct': tenCT, 'nganh_id': nganhId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['id'] != null) {
        return int.tryParse(data['id'].toString()); // Trả về ID
      }
    }
    return null; // Trả về null nếu thất bại
  }

// ================= QUẢN LÝ CHƯƠNG TRÌNH HỌC =================
// LẤY TẤT CẢ CHƯƠNG TRÌNH HỌC
  Future<List<ChuongTrinh>> getAllChuongTrinhHoc() async {
    final response = await http.get(Uri.parse('$baseUrl/get_CT_all.php'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ChuongTrinh.fromJson(e)).toList();
    } else {
      throw Exception('Không tải được danh sách chương trình học');
    }
  }

// CẬP NHẬT TÊN CHƯƠNG TRÌNH HỌC
  Future<bool> updateChuongTrinhHoc(int id, String tenCt) async {
    final response = await http.post(
      Uri.parse('$baseUrl/update_CT.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'ten_ct': tenCt}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

// XÓA CHƯƠNG TRÌNH HỌC
  Future<bool> deleteChuongTrinhHoc(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_CT.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

// XÓA MỘT HỌC PHẦN KHỎI CHƯƠNG TRÌNH HỌC
  Future<bool> removeHocPhanFromChuongTrinh(int hocphanId, int chuongtrinhId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_hocphan_CT.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'hocphan_id': hocphanId,
        'chuongtrinh_id': chuongtrinhId,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }
    return false;
  }

//==========HOC PHI==========
  Future<List<HocPhiConfig>> getActiveHocPhiConfigs() async {
    final response = await http.get(Uri.parse('$baseUrl/get_hocphi_list.php'));
    if (response.statusCode == 200) {
      try {
        final List data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((e) => HocPhiConfig.fromJson(e)).toList();
      } catch (e) { print("Lỗi getActiveHocPhiConfigs: $e"); return []; }
    }
    return [];
  }

  // Sửa 1: Thay namHoc (String) bằng khoahocId (int)
  Future<List<HocPhiConfig>> getHocPhiHistory(int chuongtrinhId, int khoahocId) async {
    final response = await http.get(Uri.parse(
      // Sửa 2: Gửi khoahoc_id
        '$baseUrl/get_hocphi_history.php?chuongtrinh_id=$chuongtrinhId&khoahoc_id=$khoahocId'
    ));
    if (response.statusCode == 200) {
      try {
        final List data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((e) => HocPhiConfig.fromJson(e)).toList();
      } catch (e) { return []; }
    }
    return [];
  }

  // Sửa 1: Thay namHoc (String) bằng khoahocId (int)
  Future<bool> addHocPhiConfig({
    required int chuongtrinhId,
    required int khoahocId,
    required String giaMoiTinChi,
    String? ghiChu
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add_hocphi.php'),
      // Sửa 2: Gửi khoahoc_id
      body: {
        'chuongtrinh_id': chuongtrinhId.toString(),
        'khoahoc_id': khoahocId.toString(),
        'gia_moi_tin_chi': giaMoiTinChi,
        'ghi_chu': ghiChu ?? '',
      },
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['success'] == true;
    }
    return false;
  }

  // XÓA MỘT THIẾT LẬP HỌC PHÍ
  Future<bool> deleteHocPhiConfig(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_hocphi.php'),
      body: {'id': id.toString()},
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['success'] == true;
    }
    return false;
  }


//==================PDF=================
  Future<KctdtDetails> getKctdtDetails(int ctdtId) async {
    final response = await http.get(Uri.parse('$baseUrl/get_kctdt_details.php?ct_id=$ctdtId'));
    if (response.statusCode == 200) {
      try {
        final decodedBody = utf8.decode(response.bodyBytes);
        final Map<String, dynamic> data = jsonDecode(decodedBody);
        if (data['success'] == true) {
          return KctdtDetails.fromJson(data);
        } else {
          throw Exception(data['message'] ?? 'Lỗi không xác định từ API KCTDT');
        }
      } catch (e) {
        print("Lỗi decode JSON getKctdtDetails: $e");
        throw Exception('Lỗi xử lý dữ liệu KCTDT từ API: $e');
      }
    } else {
      throw Exception('Lỗi tải dữ liệu KCTDT từ API: ${response.statusCode}');
    }
  }

  Future<List<KhoiKienThuc>> getAllKhoiKienThuc() async {
    final res = await http.get(Uri.parse("${baseUrl}get_all_khoi_kienthuc.php"));
    if (res.statusCode == 200) {
      try {
        final List data = jsonDecode(utf8.decode(res.bodyBytes));
        return data.map((e) => KhoiKienThuc.fromJson(e)).toList();
      } catch (e) {
        print("Lỗi decode JSON getAllKhoiKienThuc: $e");
        return [];
      }
    }
    return [];
  }

//=================KHỐI KIẾN THỨC====================
  Future<bool> addKhoiKienThuc(String maKhoi, String tenKhoi) async {
    final res = await http.post(
        Uri.parse("${baseUrl}add_khoi_kienthuc.php"),
        body: {
          'ma_khoi': maKhoi, // Thêm
          'tenkhoi': tenKhoi
        }
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }

  Future<bool> updateKhoiKienThuc(int id, String maKhoi, String tenKhoi) async {
    final res = await http.post(
        Uri.parse("${baseUrl}update_khoi_kienthuc.php"),
        body: {
          'id': id.toString(),
          'ma_khoi': maKhoi, // Thêm
          'tenkhoi': tenKhoi
        }
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }

  Future<bool> deleteKhoiKienThuc(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_khoi_kienthuc.php"), body: {'id': id.toString()});
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }

  // ==============KHÓA HỌC===============
  Future<List<KhoaHoc>> getAllKhoaHoc() async {
    final res = await http.get(Uri.parse("${baseUrl}get_all_khoahoc.php"));
    if (res.statusCode == 200) {
      try {
        final List data = jsonDecode(utf8.decode(res.bodyBytes));
        return data.map((e) => KhoaHoc.fromJson(e)).toList();
      } catch (e) { return []; }
    }
    return [];
  }

  Future<bool> addKhoaHoc(String tenKhoaHoc) async {
    final res = await http.post(Uri.parse("${baseUrl}add_khoahoc.php"), body: {'ten_khoa_hoc': tenKhoaHoc});
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }

  Future<bool> updateKhoaHoc(int id, String tenKhoaHoc) async {
    final res = await http.post(Uri.parse("${baseUrl}update_khoahoc.php"), body: {
      'id': id.toString(),
      'ten_khoa_hoc': tenKhoaHoc
    });
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }

  Future<bool> deleteKhoaHoc(int id) async {
    final res = await http.post(Uri.parse("${baseUrl}delete_khoahoc.php"), body: {'id': id.toString()});
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['success'] == true;
    }
    return false;
  }
}