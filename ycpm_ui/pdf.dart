import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:convert';

import '../models/api_service.dart';
import '../models/nganh.dart';
import '../models/chuongtrinh.dart';
import '../models/kctdt_details.dart';
import '../models/khoahoc.dart';

class TaoKctdtPdfScreen extends StatefulWidget {
  const TaoKctdtPdfScreen({super.key});

  @override
  State<TaoKctdtPdfScreen> createState() => _TaoKctdtPdfScreenState();
}

class _TaoKctdtPdfScreenState extends State<TaoKctdtPdfScreen> {
  final ApiService _apiService = ApiService();
  List<Nganh> _dsNganh = [];
  List<ChuongTrinh> _dsChuongTrinh = [];
  List<KhoaHoc> _dsKhoaHoc = [];
  Nganh? _selectedNganh;
  ChuongTrinh? _selectedChuongTrinh;
  KhoaHoc? _selectedKhoaHoc;

  // SỬA ĐỔI 1: Đổi tên biến loading cho rõ ràng
  bool _isLoadingData = true; // Dùng cờ này cho các dropdown ban đầu
  bool _isLoadingCt = false;
  bool _isGeneratingPdf = false;

  final TextEditingController _maSoController = TextEditingController();

  pw.Font? _regularFont;
  pw.Font? _boldFont;
  bool _fontLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    // SỬA ĐỔI 2: Dùng đúng biến _isLoadingData
    setState(() => _isLoadingData = true);
    try {
      await Future.wait([
        _loadFonts(),
        _loadNganh(),
        _loadKhoaHoc(),
      ]);
    } catch (e) {
      _showErrorSnackBar('Lỗi khi tải dữ liệu ban đầu: $e');
    } finally {
      // SỬA ĐỔI 3: Dùng đúng biến _isLoadingData
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _loadFonts() async {
    try {
      print("Bắt đầu tải font...");
      final fontDataRegular = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
      final fontDataBold = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");
      _regularFont = pw.Font.ttf(fontDataRegular.buffer.asByteData());
      _boldFont = pw.Font.ttf(fontDataBold.buffer.asByteData());
      _fontLoaded = true;
      print("Đã tải font thành công!");
      if (mounted) setState(() {});
    } catch(e) {
      print("LỖI TẢI FONT: $e");
      _showErrorSnackBar("Không thể tải font chữ, tiếng Việt có thể bị lỗi.");
      _fontLoaded = false;
    }
  }

  pw.TextStyle _getPdfTextStyle({bool bold = false, double size = 10}) {
    if (_fontLoaded && _regularFont != null && _boldFont != null) {
      final fontToUse = bold ? _boldFont! : _regularFont!;
      return pw.TextStyle(font: fontToUse, fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    } else {
      if (!_fontLoaded) print("CẢNH BÁO: Font chưa được tải, dùng font mặc định.");
      return pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    }
  }

  Future<void> _loadNganh() async {
    try {
      final data = await _apiService.getNganh();
      if (mounted) setState(() => _dsNganh = data);
    } catch (e) { print("Lỗi tải ngành: $e"); }
  }

  Future<void> _loadKhoaHoc() async {
    try {
      final data = await _apiService.getAllKhoaHoc();
      if (mounted) setState(() => _dsKhoaHoc = data);
    } catch (e) { print("Lỗi tải khóa học: $e"); }
  }

  Future<void> _loadChuongTrinh(int nganhId) async {
    setState(() {
      _isLoadingCt = true;
      _selectedChuongTrinh = null;
      _dsChuongTrinh = [];
    });
    try {
      final data = await _apiService.getCTTheoNganh(nganhId);
      if (mounted) {
        setState(() {
          _dsChuongTrinh = data;
          _isLoadingCt = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCt = false);
        _showErrorSnackBar('Lỗi tải danh sách CTĐT: $e');
      }
    }
  }

  Future<void> _generateAndDownloadPdf() async {
    if (_selectedChuongTrinh == null || _selectedKhoaHoc == null) {
      _showErrorSnackBar('Vui lòng chọn CTĐT và Khóa học áp dụng');
      return;
    }
    if (!_fontLoaded) {
      _showErrorSnackBar("Font chữ chưa sẵn sàng, vui lòng thử lại sau giây lát.");
      if (_regularFont == null || _boldFont == null) _loadFonts();
      return;
    }

    setState(() => _isGeneratingPdf = true);

    try {
      final KctdtDetails ctdtDetails = await _apiService.getKctdtDetails(_selectedChuongTrinh!.id);
      final ChuongTrinhInfo updatedChuongTrinhInfo = ChuongTrinhInfo(
        tenCt: ctdtDetails.chuongTrinh.tenCt,
        tenNganh: ctdtDetails.chuongTrinh.tenNganh,
        hinhThuc: ctdtDetails.chuongTrinh.hinhThuc,
        trinhDo: ctdtDetails.chuongTrinh.trinhDo,
        maNganh: _maSoController.text,
        khoaApDung: _selectedKhoaHoc!.tenKhoaHoc,
      );

      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          header: (context) => _buildPdfHeader(context, updatedChuongTrinhInfo),
          build: (context) => _buildPdfContent(context, ctdtDetails),
        ),
      );

      final Uint8List pdfBytes = await pdf.save();
      _triggerDownload(pdfBytes, "KCTDT_${_selectedChuongTrinh!.tenCt.replaceAll(' ', '_')}.pdf");

      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã tạo PDF và bắt đầu tải xuống...'), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      print("Lỗi tạo PDF: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi tạo PDF: $e'), backgroundColor: Colors.red)
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  // --- HÀM TẠO HEADER PDF ---
  pw.Widget _buildPdfHeader(pw.Context context, ChuongTrinhInfo chuongTrinhInfo) {
    if (context.pageNumber == 1) {
      return pw.Column(children: [
        pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.SizedBox(
                width: 200,
                child: pw.Text('BỘ GIÁO DỤC VÀ ĐÀO TẠO\nTRƯỜNG ĐẠI HỌC PHENIKAA',
                    textAlign: pw.TextAlign.center,
                    style: _getPdfTextStyle(size: 10, bold: true)),
              ),
              pw.SizedBox(
                  width: 200,
                  child: pw.Column(
                      children: [
                        pw.Text('CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM', style: _getPdfTextStyle(size: 10, bold: true)),
                        pw.Text('Độc lập - Tự do - Hạnh phúc', style: _getPdfTextStyle(size: 10, bold: true)),
                        pw.Container(height: 1, width: 80, color: PdfColors.black, margin: const pw.EdgeInsets.only(top: 2)),
                      ]
                  )
              ),
            ]
        ),
        pw.SizedBox(height: 25),
        pw.Center(child: pw.Text('KHUNG CHƯƠNG TRÌNH ĐÀO TẠO', style: _getPdfTextStyle(bold: true, size: 16))),
        pw.SizedBox(height: 5),
        pw.Center(child: pw.Text('(Ban hành kèm theo Quyết định số: ....../QĐ-ĐHP-ĐT ngày ...... tháng ...... năm ......)', style: _getPdfTextStyle(size: 9))),
        pw.SizedBox(height: 15),
        pw.Table(
            columnWidths: const {
              0: pw.FixedColumnWidth(160),
              1: pw.FlexColumnWidth(),
            },
            children: [
              _buildInfoRow('Tên chương trình đào tạo:', chuongTrinhInfo.tenCt),
              _buildInfoRow('Ngành đào tạo:', chuongTrinhInfo.tenNganh),
              _buildInfoRow('Hình thức đào tạo:', chuongTrinhInfo.hinhThuc),
              _buildInfoRow('Trình độ đào tạo:', chuongTrinhInfo.trinhDo),
              _buildInfoRow('Mã số:', chuongTrinhInfo.maNganh),
              _buildInfoRow('Áp dụng:', chuongTrinhInfo.khoaApDung),
            ]
        ),
        pw.SizedBox(height: 25),
      ]);
    }
    // Header cho các trang sau
    return pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(bottom: 5.0 * PdfPageFormat.mm),
        padding: const pw.EdgeInsets.only(bottom: 2.0 * PdfPageFormat.mm),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey, width: 0.5))),
        child: pw.Text('Khung CTĐT: ${chuongTrinhInfo.tenCt}',
            style: _getPdfTextStyle(size: 9).copyWith(color: PdfColors.grey))
    );
  }
  pw.TableRow _buildInfoRow(String label, String value) {
    return pw.TableRow(children: [
      pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(label, style: _getPdfTextStyle(bold: true))),
      pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(value, style: _getPdfTextStyle())),
    ]);
  }

  // --- HÀM TẠO NỘI DUNG PDF ---
  List<pw.Widget> _buildPdfContent(pw.Context context, KctdtDetails data) {
    final khoiList = data.khoiKienThuc;

    return [
      ...khoiList.map((khoi) {
        final List<HocPhanPdf> hocPhanList = khoi.hocPhan;
        final String title = khoi.tenKhoi;
        final int tcBB = khoi.tongTCBB;
        final int tcTC = khoi.tongTCTC;
        final int tongTCKhoi = hocPhanList.fold<int>(0, (sum, hp) => sum + hp.soTc);

        return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('$title (Tổng số: $tongTCKhoi tín chỉ, trong đó bắt buộc: $tcBB tín chỉ, tự chọn: $tcTC tín chỉ)',
                  style: _getPdfTextStyle(bold: true, size: 11)),
              pw.SizedBox(height: 5),
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
                headerStyle: _getPdfTextStyle(bold: true, size: 8),
                cellStyle: _getPdfTextStyle(size: 7),
                headerAlignment: pw.Alignment.center,
                cellAlignments: {
                  0: pw.Alignment.center, 3: pw.Alignment.center,
                  4: pw.Alignment.center, 5: pw.Alignment.center,
                },
                columnWidths: const {
                  0: pw.FixedColumnWidth(18), 1: pw.FixedColumnWidth(55),
                  2: pw.FlexColumnWidth(3.5), 3: pw.FixedColumnWidth(20),
                  4: pw.FixedColumnWidth(20), 5: pw.FixedColumnWidth(20),
                  6: pw.FlexColumnWidth(1.2), 7: pw.FlexColumnWidth(1.2),
                },
                headerPadding: const pw.EdgeInsets.all(3),
                cellPadding: const pw.EdgeInsets.all(3),
                headers: ['TT', 'Mã HP', 'Tên HP', 'TC', 'LT', 'TH', 'HP tiên\nquyết', 'HP Học\ntrước'],
                data: List<List<String>>.generate(
                  hocPhanList.length,
                      (index) => [
                    (index + 1).toString(),
                    hocPhanList[index].maHp,
                    hocPhanList[index].tenHp,
                    hocPhanList[index].soTc.toString(),
                    hocPhanList[index].tcLt.toString(),
                    hocPhanList[index].tcTh.toString(),
                    hocPhanList[index].hpTienQuyet ?? '',
                    hocPhanList[index].hpHocTruoc ?? '',
                  ],
                ),
              ),
              pw.SizedBox(height: 15),
            ]
        );
      }).toList(),
      pw.SizedBox(height: 20),
      pw.Text('Tổng số tín chỉ toàn chương trình: ${data.tongSoTinChi}', style: _getPdfTextStyle(bold: true))
    ];
  }

  // --- HÀM KÍCH HOẠT TẢI XUỐNG TRÊN WEB ---
  void _triggerDownload(Uint8List data, String fileName) {
    final base64 = base64Encode(data);
    final anchor = html.AnchorElement(href: 'data:application/octet-stream;base64,$base64')
      ..setAttribute("download", fileName)
      ..style.display = 'none'
      ..click();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo PDF Khung CTĐT'),
        backgroundColor: Colors.indigo,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoadingData // SỬA ĐỔI 4: Dùng cờ loading chung
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dropdown chọn Ngành
            DropdownButtonFormField<Nganh>(
              value: _selectedNganh,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Chọn Ngành', border: OutlineInputBorder()),
              items: _dsNganh.map((Nganh n) => DropdownMenuItem<Nganh>(value: n, child: Text(n.tenNganh))).toList(),
              // SỬA ĐỔI 5: Dùng đúng cờ loading
              onChanged: _isLoadingData ? null : (Nganh? newValue) {
                if (newValue != null) {
                  setState(() => _selectedNganh = newValue);
                  _loadChuongTrinh(newValue.id);
                }
              },
              validator: (v) => v == null ? 'Vui lòng chọn ngành' : null,
            ),
            const SizedBox(height: 20),

            // Dropdown chọn CTĐT
            DropdownButtonFormField<ChuongTrinh>(
              value: _selectedChuongTrinh,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Chọn Chương trình đào tạo',
                border: const OutlineInputBorder(),
                suffixIcon: _isLoadingCt ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
              ),
              items: _dsChuongTrinh.map((ChuongTrinh ct) => DropdownMenuItem<ChuongTrinh>(value: ct, child: Text(ct.tenCt))).toList(),
              onChanged: _isLoadingCt ? null : (ChuongTrinh? newValue) {
                setState(() => _selectedChuongTrinh = newValue);
              },
              validator: (v) => v == null ? 'Vui lòng chọn CTĐT' : null,
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _maSoController,
              decoration: const InputDecoration(labelText: 'Mã số', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),

            // Dropdown chọn Khóa học (Áp dụng)
            DropdownButtonFormField<KhoaHoc>(
              value: _selectedKhoaHoc,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Áp dụng cho Khóa học',
                border: OutlineInputBorder(),
              ),
              items: _dsKhoaHoc.map((KhoaHoc khoa) {
                return DropdownMenuItem<KhoaHoc>(value: khoa, child: Text(khoa.tenKhoaHoc));
              }).toList(),
              // SỬA ĐỔI 5: Dùng đúng cờ loading
              onChanged: _isLoadingData ? null : (KhoaHoc? newValue) {
                setState(() => _selectedKhoaHoc = newValue);
              },
              validator: (v) => v == null ? 'Vui lòng chọn khóa học' : null,
            ),
            const SizedBox(height: 30),

            // Nút tạo PDF
            ElevatedButton.icon(
              icon: _isGeneratingPdf
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.picture_as_pdf_outlined),
              label: Text(_isGeneratingPdf ? 'Đang tạo...' : 'Tạo và Tải PDF'),
              onPressed: _isGeneratingPdf || !_fontLoaded || _selectedChuongTrinh == null || _isLoadingData ? null : _generateAndDownloadPdf,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            if (!_fontLoaded && !_isLoadingData)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Đang tải font chữ...', style: TextStyle(color: Colors.orange.shade700, fontStyle: FontStyle.italic)),
              )
          ],
        ),
      ),
    );
  }
}