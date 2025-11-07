-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 01, 2025 at 10:26 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `quanly`
--

-- --------------------------------------------------------

--
-- Table structure for table `chuongtrinh_khoi`
--

CREATE TABLE `chuongtrinh_khoi` (
  `id` int(11) NOT NULL,
  `chuongtrinh_id` int(11) NOT NULL,
  `khoi_id` int(11) NOT NULL,
  `is_bat_buoc` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1 = Bắt buộc, 0 = Lựa chọn (cho chương trình này)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `chuongtrinh_khoi`
--

INSERT INTO `chuongtrinh_khoi` (`id`, `chuongtrinh_id`, `khoi_id`, `is_bat_buoc`) VALUES
(104, 43, 2, 0),
(105, 43, 3, 0),
(106, 43, 1, 1),
(107, 43, 5, 0),
(108, 43, 6, 0),
(109, 43, 4, 0),
(110, 43, 8, 0),
(111, 43, 7, 0),
(112, 43, 9, 0),
(113, 43, 11, 0),
(114, 43, 10, 0),
(115, 43, 12, 0),
(116, 43, 13, 0),
(117, 43, 14, 0),
(118, 48, 1, 1),
(119, 48, 2, 0),
(120, 48, 7, 0),
(121, 48, 8, 0),
(122, 48, 6, 0),
(123, 48, 4, 0),
(124, 48, 3, 0),
(125, 48, 5, 0),
(126, 48, 9, 0),
(127, 48, 10, 0),
(128, 48, 11, 0),
(129, 48, 12, 0),
(130, 48, 13, 0),
(131, 48, 14, 0);

-- --------------------------------------------------------

--
-- Table structure for table `chuong_trinh_hoc`
--

CREATE TABLE `chuong_trinh_hoc` (
  `id` int(11) NOT NULL,
  `ten_ct` varchar(255) NOT NULL,
  `nganh_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `chuong_trinh_hoc`
--

INSERT INTO `chuong_trinh_hoc` (`id`, `ten_ct`, `nganh_id`, `created_at`) VALUES
(43, 'CT36', 2, '2025-10-30 13:26:59'),
(48, 'CT56', 4, '2025-10-30 14:04:20');

-- --------------------------------------------------------

--
-- Table structure for table `hocphan`
--

CREATE TABLE `hocphan` (
  `id` int(11) NOT NULL,
  `ma_hp` varchar(20) NOT NULL,
  `ten_hp` varchar(200) NOT NULL,
  `so_tc` int(11) NOT NULL,
  `so_tc_lt` int(11) DEFAULT 0,
  `so_tc_th` int(11) DEFAULT 0,
  `hocphan_tienquyet` varchar(255) DEFAULT NULL,
  `hocphan_songhanh` varchar(255) DEFAULT NULL,
  `hocphan_hoctruoc` varchar(255) DEFAULT NULL,
  `khoa_id` int(11) NOT NULL,
  `khoi_id` int(11) DEFAULT NULL,
  `hoc_phi` decimal(10,2) GENERATED ALWAYS AS (`so_tc` * 400000) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `hocphan`
--

INSERT INTO `hocphan` (`id`, `ma_hp`, `ten_hp`, `so_tc`, `so_tc_lt`, `so_tc_th`, `hocphan_tienquyet`, `hocphan_songhanh`, `hocphan_hoctruoc`, `khoa_id`, `khoi_id`) VALUES
(57, 'HP001', 'Khoa học máy tính', 9, 3, 6, '', '', '', 1, 1),
(78, 'HP002', 'Trí tuệ nhân tạo', 9, 3, 6, '', 'Khoa học máy tính', '', 1, NULL),
(81, 'HP003', 'Cơ sở dữ liệu', 3, 3, 0, '', '', '', 1, 2),
(82, 'HP004', 'Lập trình song song', 3, 2, 1, '', '', '', 1, NULL),
(83, 'HP005', 'Tiếng Anh', 3, 3, 0, '', '', '', 2, 1),
(84, 'HP006', 'Tiếng Anh nâng cao', 3, 3, 0, 'Tiếng Anh', '', '', 2, NULL),
(85, 'HP007', 'Tiếng Anh cơ bản 1', 3, 2, 1, '', '', '', 1, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `hocphan_khoi`
--

CREATE TABLE `hocphan_khoi` (
  `id` int(11) NOT NULL,
  `hocphan_id` int(11) NOT NULL,
  `khoi_id` int(11) DEFAULT NULL,
  `chuongtrinh_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `hocphan_khoi`
--

INSERT INTO `hocphan_khoi` (`id`, `hocphan_id`, `khoi_id`, `chuongtrinh_id`) VALUES
(44, 57, 1, 43),
(45, 78, 1, 43),
(46, 78, 1, 48),
(47, 85, 7, 48),
(48, 81, 4, 48);

-- --------------------------------------------------------

--
-- Table structure for table `hocphi`
--

CREATE TABLE `hocphi` (
  `id` int(11) NOT NULL,
  `chuongtrinh_id` int(11) NOT NULL,
  `khoahoc_id` int(11) NOT NULL,
  `gia_moi_tin_chi` decimal(12,2) NOT NULL COMMENT 'Chỉ lưu giá VNĐ',
  `ghi_chu` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `khoa`
--

CREATE TABLE `khoa` (
  `id` int(11) NOT NULL,
  `ma_khoa` varchar(20) NOT NULL,
  `tenkhoa` varchar(200) NOT NULL,
  `truonghoc_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `khoa`
--

INSERT INTO `khoa` (`id`, `ma_khoa`, `tenkhoa`, `truonghoc_id`) VALUES
(1, 'KH01', 'Khoa công nghệ thông tin', 1),
(2, 'KH02', 'Khoa ngôn ngữ', 2),
(3, 'KH03', 'Khoa hệ thống thông tin', 3),
(8, 'KH04', 'Khoa Y', 14);

-- --------------------------------------------------------

--
-- Table structure for table `khoahoc`
--

CREATE TABLE `khoahoc` (
  `id` int(11) NOT NULL,
  `ten_khoa_hoc` varchar(100) NOT NULL COMMENT 'Ví dụ: K17, Khóa 2023-2027'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `khoahoc`
--

INSERT INTO `khoahoc` (`id`, `ten_khoa_hoc`) VALUES
(1, 'K17, Khóa 2025-2026'),
(2, 'K17, Khóa 2026-2027'),
(3, 'K17, Khóa 2027-2028'),
(4, 'K17, Khóa 2028-2029'),
(5, 'K17, Khóa 2029-2030');

-- --------------------------------------------------------

--
-- Table structure for table `khoi_kienthuc`
--

CREATE TABLE `khoi_kienthuc` (
  `id` int(11) NOT NULL,
  `ma_khoi` varchar(20) NOT NULL,
  `tenkhoi` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `khoi_kienthuc`
--

INSERT INTO `khoi_kienthuc` (`id`, `ma_khoi`, `tenkhoi`) VALUES
(1, 'KHOI1', 'Khối kiến thức giáo dục đại cương'),
(2, 'KHOI2', 'Khối kiến thức cơ sở ngành'),
(3, 'KHOI3', 'Khối kiến thức bổ trợ'),
(4, 'KHOI4', 'Khối kiến thức chuyên ngành bắt buộc'),
(5, 'KHOI5', 'thực tập'),
(6, 'KHOI6', 'Khối kiến thức chuyên ngành tự chọn'),
(7, 'KHOI7', 'Khối kiến thức kỹ năng mềm'),
(8, 'KHOI8', 'Khối kiến thức giáo dục thể chất'),
(9, 'KHOI9', 'Khối kiến thức giáo dục quốc phòng - an ninh'),
(10, 'KHOI10', 'Khối kiến thức ngoại ngữ'),
(11, 'KHOI11', 'Khối kiến thức tự chọn chung'),
(12, 'KHOI12', 'khối kiến thức điều kiện'),
(13, 'KHOI13', 'Khối kiến thức đồ án - khóa luận'),
(14, 'KHOI14', 'Khối kiến thức bổ trợ');

-- --------------------------------------------------------

--
-- Table structure for table `nganh`
--

CREATE TABLE `nganh` (
  `id` int(11) NOT NULL,
  `ma_nganh` varchar(20) NOT NULL,
  `ten_nganh` varchar(255) NOT NULL,
  `khoa_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `nganh`
--

INSERT INTO `nganh` (`id`, `ma_nganh`, `ten_nganh`, `khoa_id`) VALUES
(2, 'CNTT01', 'Kỹ thuật phần mềm', 1),
(4, 'CNTT02', 'Công nghệ thông tin', 3);

-- --------------------------------------------------------

--
-- Table structure for table `nhanvien`
--

CREATE TABLE `nhanvien` (
  `id` int(11) NOT NULL,
  `ma_nv` varchar(20) NOT NULL,
  `hoten` varchar(100) NOT NULL,
  `ngaysinh` date DEFAULT NULL,
  `gioitinh` enum('Nam','Nữ') NOT NULL,
  `sodienthoai` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phongban_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `nhanvien`
--

INSERT INTO `nhanvien` (`id`, `ma_nv`, `hoten`, `ngaysinh`, `gioitinh`, `sodienthoai`, `email`, `phongban_id`) VALUES
(1, 'NV01', 'Nguyễn Gia Bảo', '2005-03-23', 'Nam', '0395239163', '23010383@st.phenikaa-uni.edu.vn', 2),
(2, 'NV02', 'Hoàng Như Quỳnh', '2005-03-01', 'Nữ', '0123456789', '23010027@st.phenikaa-uni.edu.vn', 2),
(3, 'NV03', 'Bùi Minh Đức', '2005-05-20', 'Nam', '0989091763', '23010513@st.phenikaa-uni.edu.vn', 2),
(4, 'NV04', 'Trần Ngọc An', '2005-04-25', 'Nam', '0325358874', '23010283@st.phenikaa-uni.edu.vn', 3),
(5, 'NV05', 'Nguyễn Duy Khánh', '2005-04-15', 'Nam', '0948016317', '23010335@st.phenikaa-uni.edu.vn', 3),
(6, 'NV06', 'Phạm Xuân Bách ', '2005-03-06', 'Nam', '123456789', 'email', 1);

-- --------------------------------------------------------

--
-- Table structure for table `phongban`
--

CREATE TABLE `phongban` (
  `id` int(11) NOT NULL,
  `ma_phongban` varchar(20) NOT NULL,
  `tenphongban` varchar(200) NOT NULL,
  `mota` text DEFAULT NULL,
  `khoa_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `phongban`
--

INSERT INTO `phongban` (`id`, `ma_phongban`, `tenphongban`, `mota`, `khoa_id`) VALUES
(1, 'PB01', 'Phòng đào tạo', 'Chịu trách nhiệm quản lý, tổ chức và phát triển các hoạt động đào tạo như đào tạo chính quy, sau đại học, ngắn hạn.', 1),
(2, 'PB02', 'Phòng Tuyển sinh', 'Thực hiện công tác tuyển sinh, tư vấn tuyển sinh, thu hút thí sinh.', 2),
(3, 'PB03', 'Phòng Công tác Sinh viên', 'Hỗ trợ, chăm sóc sinh viên, tổ chức các hoạt động ngoại khóa, tư vấn hướng nghiệp', 1),
(23, 'PB04', 'Phòng đào tạo', NULL, 8);

-- --------------------------------------------------------

--
-- Table structure for table `sinhvien`
--

CREATE TABLE `sinhvien` (
  `id` int(11) NOT NULL,
  `hoten` varchar(100) NOT NULL,
  `ngaysinh` date DEFAULT NULL,
  `gioitinh` enum('Nam','Nữ') NOT NULL,
  `masv` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `khoa_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sinhvien`
--

INSERT INTO `sinhvien` (`id`, `hoten`, `ngaysinh`, `gioitinh`, `masv`, `email`, `khoa_id`) VALUES
(1, 'Vũ Đức Hiếu', NULL, 'Nam', '23010336', 'nigga@gmail.com', 1),
(2, 'Nguyễn Gia Phát', NULL, 'Nam', '23011234', 'mu@gmail.com', 1);

-- --------------------------------------------------------

--
-- Table structure for table `truonghoc`
--

CREATE TABLE `truonghoc` (
  `id` int(11) NOT NULL,
  `ma_truong` varchar(20) NOT NULL,
  `tentruong` varchar(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `truonghoc`
--

INSERT INTO `truonghoc` (`id`, `ma_truong`, `tentruong`) VALUES
(1, 'KCNTT', 'Trường công nghệ thông tin'),
(2, 'KNN', 'Trường ngôn ngữ'),
(3, 'KHTTT', 'Trường hệ thống thông tin'),
(14, 'KY', 'Trường Y');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `chuongtrinh_khoi`
--
ALTER TABLE `chuongtrinh_khoi`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `chuongtrinh_khoi_unique` (`chuongtrinh_id`,`khoi_id`),
  ADD KEY `khoi_id` (`khoi_id`);

--
-- Indexes for table `chuong_trinh_hoc`
--
ALTER TABLE `chuong_trinh_hoc`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ten_ct` (`ten_ct`),
  ADD KEY `nganh_id` (`nganh_id`);

--
-- Indexes for table `hocphan`
--
ALTER TABLE `hocphan`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_hp` (`ma_hp`),
  ADD KEY `fk_tienquyet` (`hocphan_tienquyet`),
  ADD KEY `fk_songhanh` (`hocphan_songhanh`),
  ADD KEY `fk_hoctruoc` (`hocphan_hoctruoc`),
  ADD KEY `fk_hocphan_khoa` (`khoa_id`),
  ADD KEY `fk_hocphan_khoi` (`khoi_id`);

--
-- Indexes for table `hocphan_khoi`
--
ALTER TABLE `hocphan_khoi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `hocphan_id` (`hocphan_id`),
  ADD KEY `khoi_id` (`khoi_id`),
  ADD KEY `fk_hocphan_khoi_ct_hoc` (`chuongtrinh_id`);

--
-- Indexes for table `hocphi`
--
ALTER TABLE `hocphi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_active_program_year` (`chuongtrinh_id`,`is_active`);

--
-- Indexes for table `khoa`
--
ALTER TABLE `khoa`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_khoa` (`ma_khoa`),
  ADD UNIQUE KEY `ma_khoa_2` (`ma_khoa`),
  ADD KEY `fk_khoa_truong` (`truonghoc_id`);

--
-- Indexes for table `khoahoc`
--
ALTER TABLE `khoahoc`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ten_khoa_hoc` (`ten_khoa_hoc`);

--
-- Indexes for table `khoi_kienthuc`
--
ALTER TABLE `khoi_kienthuc`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_khoi` (`ma_khoi`),
  ADD UNIQUE KEY `ma_khoi_2` (`ma_khoi`);

--
-- Indexes for table `nganh`
--
ALTER TABLE `nganh`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_nganh` (`ma_nganh`),
  ADD KEY `khoa_id` (`khoa_id`);

--
-- Indexes for table `nhanvien`
--
ALTER TABLE `nhanvien`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `sodienthoai` (`sodienthoai`),
  ADD KEY `phongban_id` (`phongban_id`);

--
-- Indexes for table `phongban`
--
ALTER TABLE `phongban`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_phongban` (`ma_phongban`),
  ADD UNIQUE KEY `ma_phongban_2` (`ma_phongban`),
  ADD KEY `fk_phongban_khoa` (`khoa_id`);

--
-- Indexes for table `sinhvien`
--
ALTER TABLE `sinhvien`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `masv` (`masv`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `khoa_id` (`khoa_id`);

--
-- Indexes for table `truonghoc`
--
ALTER TABLE `truonghoc`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ma_truong` (`ma_truong`),
  ADD UNIQUE KEY `ma_truong_2` (`ma_truong`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `chuongtrinh_khoi`
--
ALTER TABLE `chuongtrinh_khoi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=147;

--
-- AUTO_INCREMENT for table `chuong_trinh_hoc`
--
ALTER TABLE `chuong_trinh_hoc`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT for table `hocphan`
--
ALTER TABLE `hocphan`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=88;

--
-- AUTO_INCREMENT for table `hocphan_khoi`
--
ALTER TABLE `hocphan_khoi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT for table `hocphi`
--
ALTER TABLE `hocphi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=64;

--
-- AUTO_INCREMENT for table `khoa`
--
ALTER TABLE `khoa`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `khoahoc`
--
ALTER TABLE `khoahoc`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `khoi_kienthuc`
--
ALTER TABLE `khoi_kienthuc`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `nganh`
--
ALTER TABLE `nganh`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `nhanvien`
--
ALTER TABLE `nhanvien`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT for table `phongban`
--
ALTER TABLE `phongban`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `sinhvien`
--
ALTER TABLE `sinhvien`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `truonghoc`
--
ALTER TABLE `truonghoc`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `chuongtrinh_khoi`
--
ALTER TABLE `chuongtrinh_khoi`
  ADD CONSTRAINT `chuongtrinh_khoi_ibfk_1` FOREIGN KEY (`chuongtrinh_id`) REFERENCES `chuong_trinh_hoc` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `chuongtrinh_khoi_ibfk_2` FOREIGN KEY (`khoi_id`) REFERENCES `khoi_kienthuc` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `chuong_trinh_hoc`
--
ALTER TABLE `chuong_trinh_hoc`
  ADD CONSTRAINT `chuong_trinh_hoc_ibfk_1` FOREIGN KEY (`nganh_id`) REFERENCES `nganh` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `hocphan`
--
ALTER TABLE `hocphan`
  ADD CONSTRAINT `fk_hocphan_khoa` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_khoa` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `hocphan_ibfk_1` FOREIGN KEY (`khoi_id`) REFERENCES `khoi_kienthuc` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `hocphan_khoi`
--
ALTER TABLE `hocphan_khoi`
  ADD CONSTRAINT `fk_hocphan_khoi_ct_hoc` FOREIGN KEY (`chuongtrinh_id`) REFERENCES `chuong_trinh_hoc` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `hocphan_khoi_ibfk_1` FOREIGN KEY (`hocphan_id`) REFERENCES `hocphan` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `hocphan_khoi_ibfk_2` FOREIGN KEY (`khoi_id`) REFERENCES `khoi_kienthuc` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `hocphi`
--
ALTER TABLE `hocphi`
  ADD CONSTRAINT `hocphi_ibfk_1` FOREIGN KEY (`chuongtrinh_id`) REFERENCES `chuong_trinh_hoc` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `khoa`
--
ALTER TABLE `khoa`
  ADD CONSTRAINT `fk_khoa_truong` FOREIGN KEY (`truonghoc_id`) REFERENCES `truonghoc` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `khoa_ibfk_1` FOREIGN KEY (`truonghoc_id`) REFERENCES `truonghoc` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `nganh`
--
ALTER TABLE `nganh`
  ADD CONSTRAINT `nganh_ibfk_1` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `nhanvien`
--
ALTER TABLE `nhanvien`
  ADD CONSTRAINT `nhanvien_ibfk_1` FOREIGN KEY (`phongban_id`) REFERENCES `phongban` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `phongban`
--
ALTER TABLE `phongban`
  ADD CONSTRAINT `fk_phongban_khoa` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_phongban_khoa_correct` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `sinhvien`
--
ALTER TABLE `sinhvien`
  ADD CONSTRAINT `sinhvien_ibfk_1` FOREIGN KEY (`khoa_id`) REFERENCES `khoa` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
