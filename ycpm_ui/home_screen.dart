import 'package:flutter/material.dart';
import 'nhanvien_list.dart';
import 'truong_page.dart';
import 'hocphan_screen.dart';
import 'hocphan_khoi_screen.dart';
import 'RoleScreen.dart';
import 'nganh_page.dart';
import 'ct_screen.dart';
import 'hocphi_screen.dart';
import 'pdf.dart';
import 'khoi_kienthuc_screen.dart';
import 'khoahoc_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool isMenuVisible = true;
  int? _expandedIndex;

  final List<Widget> pages = const [
    NhanVienListPage(),
    TruongPage(),
    HocPhanScreen(),
    HocPhanKhoiScreen(),
    NganhPage(),
    QuanLyChuongTrinhScreen(),
    HocPhiScreen(),
    TaoKctdtPdfScreen(),
    KhoiKienThucScreen(),
    KhoaHocScreen(),
  ];

  Widget _buildExpansionTile({
    required IconData icon,
    required String title,
    required int index,
    required List<Widget> children,
  }) {
    final bool isExpanded = _expandedIndex == index;
    return ExpansionTile(
      key: PageStorageKey('$index'),
      initiallyExpanded: isExpanded,
      onExpansionChanged: (bool expanded) {
        setState(() {
          _expandedIndex = expanded ? index : null;
        });
      },
      leading: Icon(icon, color: Colors.white, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontWeight: isExpanded ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: Icon(
        isExpanded ? Icons.expand_less : Icons.expand_more,
        color: Colors.white,
      ),
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isMenuVisible ? 200 : 0,
            color: const Color(0xFF0A1D56),
            child: isMenuVisible
                ? Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top + 20),
                buildMenuItem(Icons.people_alt_outlined, "Nhân viên", 0),
                buildMenuItem(Icons.apartment, "Trường", 1),
                buildMenuItem(Icons.book, "Học phần", 2),
                buildMenuItem(Icons.school_outlined, "Ngành", 4),
                buildMenuItem(Icons.book_online_outlined, "Khối kiến thức", 8),
                buildMenuItem(Icons.book_online, "Khóa học", 9),

                _buildExpansionTile(
                  icon: Icons.school_rounded,
                  title: "CTĐT",
                  index: 2,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: buildMenuItem(Icons.my_library_books_rounded, "Tạo CTĐT", 3),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: buildMenuItem(Icons.edit_document, "Quản lý CTĐT", 5),
                    ),
                  ],
                ),
                buildMenuItem(Icons.money, "Học phí", 6),
                buildMenuItem(Icons.picture_as_pdf, "PDF", 7),

                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: Colors.white),
                    title: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const RoleScreen()),
                      );
                    },
                  ),
                ),
              ],
            )
                : null,
          ),

          Expanded(
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(
                      isMenuVisible ? Icons.menu_open : Icons.menu,
                      color: const Color(0xFF0A1D56),
                    ),
                    onPressed: () {
                      setState(() => isMenuVisible = !isMenuVisible);
                    },
                  ),
                ),
                Expanded(
                  child: Container(
                    color: const Color(0xFFF4F6FA),
                    child: IndexedStack(
                      index: selectedIndex,
                      children: pages,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuItem(IconData icon, String title, int index) {
    final isSelected = selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        color: isSelected ? const Color(0xFF162C73) : Colors.transparent,
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? Colors.orange : Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.orange : Colors.white,
                  fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}