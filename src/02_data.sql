-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/02_data.sql
-- Mục tiêu (CLO1 & DT15): Nạp dữ liệu mẫu đầy đủ, nhất quán và tái lập được:
--   - 6 chủ đề (chu_de)
--   - 30 sinh viên (sinh_vien)
--   - 4 ma trận đề (ma_tran_de) và 42 dòng chi_tiet_ma_tran
--     (Ma trận chính cho minh chứng sinh 5 đề: ma_tran_id = 1, mã 'MT_GK_2026')
--   - 186 câu hỏi (cau_hoi): 180 câu 'san_sang' (10 câu cho mỗi ô chủ đề x mức độ)
--     cùng 6 câu 'nhap'/'ngung_su_dung' phục vụ kiểm thử lọc trạng thái
--   - 3 đề thi khởi tạo (de_thi) với 55 dòng de_thi_cau_hoi khớp đúng ma trận
--   - 25 lượt thi (bai_lam) và 485 dòng trả lời chi tiết (chi_tiet_bai_lam)
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. DỮ LIỆU CHỦ ĐỀ (6 bản ghi)
-- ============================================================================
INSERT INTO chu_de (chu_de_id, ma_chu_de, ten_chu_de, mo_ta, thu_tu_hien_thi, trang_thai) VALUES
(1, 'CD01', 'Thiết kế CSDL và Mô hình ER', 'Thực thể, thuộc tính, quan hệ, bản số và ánh xạ ERD sang lược đồ quan hệ', 1, 'hoat_dong'),
(2, 'CD02', 'Chuẩn hóa dữ liệu và Phụ thuộc hàm', 'Bao đóng tập thuộc tính, khóa ứng viên, các dạng chuẩn 1NF, 2NF, 3NF, BCNF', 2, 'hoat_dong'),
(3, 'CD03', 'Ngôn ngữ truy vấn SQL nâng cao', 'JOIN, GROUP BY, HAVING, Subquery, CTE, Window Functions và View', 3, 'hoat_dong'),
(4, 'CD04', 'Lập trình PL/pgSQL, Hàm và Thủ tục', 'Khối lệnh PL/pgSQL, PROCEDURE, FUNCTION, đặc tả IMMUTABLE/STABLE/VOLATILE', 4, 'hoat_dong'),
(5, 'CD05', 'Trigger, Ràng buộc và Toàn vẹn dữ liệu', 'BEFORE/AFTER Trigger, biến NEW/OLD, Constraint và quy tắc nghiệp vụ', 5, 'hoat_dong'),
(6, 'CD06', 'Giao tác, Đồng thời và Sao lưu phục hồi', 'ACID, mức cô lập, khóa, deadlock, pg_dump và pg_restore', 6, 'hoat_dong');

-- ============================================================================
-- 2. DỮ LIỆU SINH VIÊN (30 bản ghi)
-- ============================================================================
INSERT INTO sinh_vien (sinh_vien_id, ma_sv, ho_ten, email, lop_hoc, khoa_hoc, trang_thai) VALUES
(1,  'SV2023001', 'Nguyễn Minh Anh',      'anh.nm23001@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(2,  'SV2023002', 'Trần Quốc Bảo',        'bao.tq23002@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(3,  'SV2023003', 'Lê Thị Thu Cúc',       'cuc.ltt23003@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(4,  'SV2023004', 'Phạm Hoàng Dũng',      'dung.ph23004@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(5,  'SV2023005', 'Hoàng Ngọc Diệp',      'diep.hn23005@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(6,  'SV2023006', 'Vũ Đức Đạt',           'dat.vd23006@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(7,  'SV2023007', 'Đặng Thị Hương Giang', 'giang.dth23007@sv.edu.vn','CNTT01', 2023, 'dang_hoc'),
(8,  'SV2023008', 'Bùi Gia Huy',          'huy.bg23008@sv.edu.vn',   'CNTT02', 2023, 'dang_hoc'),
(9,  'SV2023009', 'Đỗ Thị Khánh Hòa',     'hoa.dtk23009@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(10, 'SV2023010', 'Ngô Thanh Hùng',       'hung.nt23010@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(11, 'SV2023011', 'Dương Thảo Nguyên',    'nguyen.dt23011@sv.edu.vn','CNTT02', 2023, 'dang_hoc'),
(12, 'SV2023012', 'Lý Trung Kiên',        'kien.lt23012@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(13, 'SV2023013', 'Phan Mỹ Linh',         'linh.pm23013@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(14, 'SV2023014', 'Võ Tấn Lộc',           'loc.vt23014@sv.edu.vn',   'CNTT02', 2023, 'dang_hoc'),
(15, 'SV2023015', 'Trịnh Quang Minh',     'minh.tq23015@sv.edu.vn',  'KTPM01', 2023, 'dang_hoc'),
(16, 'SV2023016', 'Mai Thị Kim Ngân',     'ngan.mtk23016@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(17, 'SV2023017', 'Tô Văn Nghĩa',         'nghia.tv23017@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(18, 'SV2023018', 'Hồ Thị Phương Nhi',    'nhi.htp23018@sv.edu.vn',  'KTPM01', 2023, 'dang_hoc'),
(19, 'SV2023019', 'Chu Hải Phong',        'phong.ch23019@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(20, 'SV2023020', 'Lâm Bảo Quyên',        'quyen.lb23020@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(21, 'SV2023021', 'Cao Hữu Sơn',          'son.ch23021@sv.edu.vn',   'KTPM01', 2023, 'dang_hoc'),
(22, 'SV2023022', 'Thái Ngọc Tâm',        'tam.tn23022@sv.edu.vn',   'HTTT01', 2023, 'dang_hoc'),
(23, 'SV2023023', 'Đinh Công Thành',      'thanh.dc23023@sv.edu.vn', 'HTTT01', 2023, 'dang_hoc'),
(24, 'SV2023024', 'Lương Minh Thư',       'thu.lm23024@sv.edu.vn',   'HTTT01', 2023, 'dang_hoc'),
(25, 'SV2023025', 'Hà Văn Tiến',          'tien.hv23025@sv.edu.vn',  'HTTT01', 2023, 'dang_hoc'),
(26, 'SV2023026', 'Kiều Thị Bảo Trâm',    'tram.ktb23026@sv.edu.vn', 'HTTT01', 2023, 'dang_hoc'),
(27, 'SV2023027', 'Tạ Quốc Tuấn',         'tuan.tq23027@sv.edu.vn',  'HTTT01', 2023, 'dang_hoc'),
(28, 'SV2023028', 'Châu Thị Uyên',        'uyen.ct23028@sv.edu.vn',  'HTTT01', 2023, 'bao_luu'),
(29, 'SV2023029', 'Quách Minh Vương',     'vuong.qm23029@sv.edu.vn', 'CNTT01', 2022, 'bao_luu'),
(30, 'SV2022030', 'Huỳnh Nhật Vy',        'vy.hn22030@sv.edu.vn',    'CNTT02', 2022, 'da_tot_nghiep');

-- ============================================================================
-- 3. DỮ LIỆU MA TRẬN ĐỀ (4 bản ghi) VÀ CHI TIẾT MA TRẬN (42 bản ghi)
-- Lưu ý: ma_tran_id = 1 ('MT_GK_2026') là ma trận mẫu chính để sinh 5 đề thi
-- ============================================================================
INSERT INTO ma_tran_de (ma_tran_id, ma_ky_thi, ten_ma_tran, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, mo_ta, trang_thai) VALUES
(1, 'MT_GK_2026', 'Ma trận Đề thi Giữa kỳ HQT CSDL 2026', 20, 45, 10.00,
 'Ma trận chuẩn giữa kỳ gồm 20 câu (0.50đ/câu) phân bổ đều qua 5 chủ đề đầu và 3 mức độ', 'hoat_dong'),
(2, 'MT_CK_2026', 'Ma trận Đề thi Cuối kỳ HQT CSDL 2026', 25, 60, 10.00,
 'Ma trận chuẩn cuối kỳ gồm 25 câu (0.40đ/câu) bao phủ toàn bộ 6 chủ đề', 'hoat_dong'),
(3, 'MT_OT_2026', 'Ma trận Ôn tập SQL và PL/pgSQL 2026', 10, 20, 10.00,
 'Ma trận kiểm tra nhanh 10 câu (1.00đ/câu) tập trung vào chủ đề 3 và 4', 'hoat_dong'),
(4, 'MT_CU_2025', 'Ma trận Đề thi Cũ năm 2025 (Ngừng áp dụng)', 10, 15, 10.00,
 'Ma trận cũ giữ lại để kiểm thử ràng buộc không cho sinh đề từ ma trận ngừng áp dụng', 'ngung_ap_dung');

-- Chi tiết ma trận 1: MT_GK_2026 (15 ô = 20 câu * 0.50 = 10.00 điểm)
INSERT INTO chi_tiet_ma_tran (ma_tran_id, chu_de_id, muc_do, so_cau_hoi, diem_moi_cau) VALUES
(1, 1, 'de',         2, 0.50),
(1, 1, 'trung_binh', 1, 0.50),
(1, 1, 'kho',        1, 0.50),
(1, 2, 'de',         1, 0.50),
(1, 2, 'trung_binh', 2, 0.50),
(1, 2, 'kho',        1, 0.50),
(1, 3, 'de',         2, 0.50),
(1, 3, 'trung_binh', 1, 0.50),
(1, 3, 'kho',        1, 0.50),
(1, 4, 'de',         1, 0.50),
(1, 4, 'trung_binh', 2, 0.50),
(1, 4, 'kho',        1, 0.50),
(1, 5, 'de',         1, 0.50),
(1, 5, 'trung_binh', 2, 0.50),
(1, 5, 'kho',        1, 0.50),

-- Chi tiết ma trận 2: MT_CK_2026 (18 ô = 25 câu * 0.40 = 10.00 điểm)
(2, 1, 'de',         2, 0.40),
(2, 1, 'trung_binh', 1, 0.40),
(2, 1, 'kho',        1, 0.40),
(2, 2, 'de',         2, 0.40),
(2, 2, 'trung_binh', 1, 0.40),
(2, 2, 'kho',        1, 0.40),
(2, 3, 'de',         2, 0.40),
(2, 3, 'trung_binh', 1, 0.40),
(2, 3, 'kho',        1, 0.40),
(2, 4, 'de',         2, 0.40),
(2, 4, 'trung_binh', 1, 0.40),
(2, 4, 'kho',        1, 0.40),
(2, 5, 'de',         2, 0.40),
(2, 5, 'trung_binh', 1, 0.40),
(2, 5, 'kho',        1, 0.40),
(2, 6, 'de',         2, 0.40),
(2, 6, 'trung_binh', 2, 0.40),
(2, 6, 'kho',        1, 0.40),

-- Chi tiết ma trận 3: MT_OT_2026 (6 ô = 10 câu * 1.00 = 10.00 điểm)
(3, 3, 'de',         2, 1.00),
(3, 3, 'trung_binh', 2, 1.00),
(3, 3, 'kho',        1, 1.00),
(3, 4, 'de',         2, 1.00),
(3, 4, 'trung_binh', 2, 1.00),
(3, 4, 'kho',        1, 1.00),

-- Chi tiết ma trận 4: MT_CU_2025 (3 ô = 10 câu * 1.00 = 10.00 điểm)
(4, 1, 'de',         5, 1.00),
(4, 1, 'trung_binh', 3, 1.00),
(4, 1, 'kho',        2, 1.00);

-- ============================================================================
-- 4. NGÂN HÀNG CÂU HỎI (186 bản ghi)
-- Mỗi cặp (chu_de_id 1..6, muc_do de/trung_binh/kho) có 10 câu 'san_sang'
-- Cộng thêm 6 câu ở trạng thái 'nhap' và 'ngung_su_dung'
-- ============================================================================
INSERT INTO cau_hoi (chu_de_id, muc_do, noi_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, dap_an_dung, diem_mac_dinh, giai_thich, trang_thai) VALUES
-- ---------- CHỦ ĐỀ 1: Thiết kế CSDL và Mô hình ER (30 câu san_sang) ----------
-- CD01 - de (10 câu)
(1, 'de', '[CD01-D01] Trong mô hình thực thể kết hợp (ERD), hình chữ nhật dùng để biểu diễn thành phần nào?',
 'Tập thực thể', 'Thuộc tính', 'Mối quan hệ', 'Khóa ngoại', 'A', 0.50, 'Hình chữ nhật biểu diễn tập thực thể, hình oval cho thuộc tính và hình thoi cho quan hệ.', 'san_sang'),
(1, 'de', '[CD01-D02] Thuộc tính nào dùng để phân biệt duy nhất mỗi thực thể trong một tập thực thể?',
 'Thuộc tính đa trị', 'Thuộc tính khóa', 'Thuộc tính dẫn xuất', 'Thuộc tính suy diễn', 'B', 0.50, 'Thuộc tính khóa (Key attribute) xác định duy nhất từng thực thể.', 'san_sang'),
(1, 'de', '[CD01-D03] Trong lược đồ quan hệ, ràng buộc khóa ngoại (FOREIGN KEY) nhằm đảm bảo tính chất nào?',
 'Nén dữ liệu', 'Mã hóa cột', 'Toàn vẹn tham chiếu', 'Tốc độ truy vấn', 'C', 0.50, 'Khóa ngoại đảm bảo giá trị tham chiếu phải tồn tại ở bảng cha hoặc NULL.', 'san_sang'),
(1, 'de', '[CD01-D04] Trong mô hình ERD, hình thoi dùng để ký hiệu đối tượng nào?',
 'Thuộc tính phức hợp', 'Khóa chính', 'Tập thực thể yếu', 'Mối quan hệ', 'D', 0.50, 'Hình thoi biểu diễn mối quan hệ giữa các tập thực thể.', 'san_sang'),
(1, 'de', '[CD01-D05] Một thuộc tính có thể nhận nhiều giá trị cho cùng một thực thể (như số điện thoại) được gọi là gì?',
 'Thuộc tính đa trị', 'Thuộc tính khóa', 'Thuộc tính định danh', 'Thuộc tính đơn trị', 'A', 0.50, 'Thuộc tính đa trị chứa tập hợp nhiều giá trị cho một thực thể.', 'san_sang'),
(1, 'de', '[CD01-D06] Khi chuyển đổi quan hệ 1-N (một - nhiều) từ ERD sang mô hình quan hệ, khóa ngoại được đặt ở đâu?',
 'Không cần khóa ngoại', 'Ở bảng phía N (nhiều)', 'Ở bảng phía 1 (một)', 'Tạo thêm 2 bảng trung gian', 'B', 0.50, 'Khóa chính của phía 1 được đưa sang phía N làm khóa ngoại.', 'san_sang'),
(1, 'de', '[CD01-D07] Trong PostgreSQL, ràng buộc NOT NULL trên một cột có ý nghĩa gì?',
 'Cột tự động tăng giá trị', 'Cột không được chứa giá trị trùng', 'Cột không được phép chứa giá trị NULL', 'Cột phải là số nguyên dương', 'C', 0.50, 'NOT NULL bắt buộc mọi dòng phải có giá trị xác định cho cột đó.', 'san_sang'),
(1, 'de', '[CD01-D08] Khóa chính (PRIMARY KEY) của một bảng kết hợp hai ràng buộc cơ bản nào?',
 'FOREIGN KEY và INDEX', 'NOT NULL và DEFAULT', 'CHECK và DEFAULT', 'UNIQUE và NOT NULL', 'D', 0.50, 'Khóa chính yêu cầu giá trị vừa duy nhất (UNIQUE) vừa không rỗng (NOT NULL).', 'san_sang'),
(1, 'de', '[CD01-D09] Thuộc tính "Tuổi" được tính từ "Ngày sinh" thuộc loại thuộc tính nào trong ERD?',
 'Thuộc tính dẫn xuất', 'Thuộc tính khóa', 'Thuộc tính bắt buộc', 'Thuộc tính định danh', 'A', 0.50, 'Thuộc tính dẫn xuất (derived attribute) được tính toán từ thuộc tính khác.', 'san_sang'),
(1, 'de', '[CD01-D10] Quan hệ N-M (nhiều - nhiều) giữa hai tập thực thể khi ánh xạ sang CSDL quan hệ sẽ tạo ra thành phần nào?',
 'Xóa một trong hai thực thể', 'Một bảng liên kết mới chứa khóa ngoại của cả hai bảng', 'Gộp hai bảng thành một bảng duy nhất', 'Đặt mảng khóa chính vào một bảng', 'B', 0.50, 'Quan hệ N-M luôn cần một bảng trung gian (associative table).', 'san_sang'),

-- CD01 - trung_binh (10 câu)
(1, 'trung_binh', '[CD01-TB01] Thực thể yếu (Weak Entity) trong ERD được đặc trưng bởi điều gì?',
 'Không thể có thuộc tính riêng', 'Chỉ tham gia quan hệ 1-1', 'Không có khóa đầy đủ và phụ thuộc tồn tại vào thực thể chủ', 'Có ít nhất ba khóa ngoại', 'C', 0.50, 'Thực thể yếu cần khóa của thực thể chủ kết hợp với khóa riêng phần để định danh.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB02] Khi xóa bản ghi cha mà muốn tự động ngăn chặn nếu đang có bản ghi con tham chiếu, ta dùng tùy chọn khóa ngoại nào?',
 'ON DELETE SET DEFAULT', 'ON DELETE CASCADE', 'ON DELETE SET NULL', 'ON DELETE RESTRICT', 'D', 0.50, 'RESTRICT (hoặc NO ACTION) từ chối xóa nếu còn bản ghi con tham chiếu.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB03] Khi một thuộc tính đa trị trong ERD được ánh xạ sang mô hình quan hệ chuẩn 1NF, cách xử lý đúng là gì?',
 'Tách thành một bảng mới có khóa ngoại trỏ về bảng gốc', 'Lưu tất cả giá trị vào một chuỗi phân cách bởi dấu phẩy', 'Tạo thêm 3 cột cố định', 'Bỏ qua thuộc tính đa trị', 'A', 0.50, 'Thuộc tính đa trị được tách thành bảng riêng để đảm bảo tính nguyên tử 1NF.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB04] Bản số (Cardinality) (1, N) tại nhánh nối thực thể A với quan hệ R có nghĩa là gì?',
 'Bắt buộc có N thực thể A trong bảng', 'Mỗi thực thể A tham gia ít nhất 1 và tối đa N lần vào quan hệ R', 'Mỗi thực thể A tham gia tối đa 1 lần', 'Quan hệ R có đúng N thuộc tính', 'B', 0.50, 'Cặp (min, max) cho biết số lần tham gia tối thiểu và tối đa vào mối quan hệ.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB05] Quan hệ đệ quy (Recursive Relationship) xảy ra khi nào?',
 'Ba thực thể liên kết đồng thời', 'Khóa ngoại trỏ sang CSDL khác', 'Một tập thực thể có mối quan hệ với chính nó', 'Hai bảng không có khóa chung', 'C', 0.50, 'Ví dụ bảng nhan_vien có cột quan_ly_id tham chiếu chính nhan_vien_id.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB06] Trong PostgreSQL 18, cú pháp chuẩn SQL nào được khuyến nghị để khai báo cột khóa chính tự tăng hiện đại?',
 'AUTO_INCREMENT', 'COUNTER PRIMARY', 'UNIQUE ROWID', 'GENERATED ALWAYS AS IDENTITY', 'D', 0.50, 'IDENTITY column tuân chuẩn SQL ANSI và linh hoạt hơn SERIAL truyền thống.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB07] Trong thiết kế bảng de_thi_cau_hoi(de_thi_id, cau_hoi_id, thu_tu_cau), cặp ràng buộc UNIQUE nào vừa chống trùng câu hỏi vừa chống trùng thứ tự?',
 'UNIQUE(de_thi_id, cau_hoi_id) và UNIQUE(de_thi_id, thu_tu_cau)', 'UNIQUE(cau_hoi_id) và UNIQUE(thu_tu_cau)', 'Chỉ cần UNIQUE(de_thi_id)', 'Không cần ràng buộc UNIQUE', 'A', 0.50, 'Hai cặp UNIQUE đảm bảo trong cùng một đề không lặp câu hỏi và không trùng số thứ tự.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB08] Khi ánh xạ quan hệ 1-1 bắt buộc ở cả hai phía sang CSDL quan hệ, thiết kế tối ưu thường là gì?',
 'Dùng khóa ngoại ở cả hai phía không có UNIQUE', 'Gộp vào cùng một bảng hoặc đặt khóa ngoại UNIQUE ở một phía', 'Luôn tách thành ba bảng riêng', 'Không sử dụng khóa ngoại', 'B', 0.50, 'Đặt FK kèm UNIQUE hoặc gộp bảng nếu hai thực thể có vòng đời đồng nhất.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB09] Trong PostgreSQL, sự khác biệt chính giữa ON DELETE RESTRICT và ON DELETE NO ACTION là gì?',
 'NO ACTION chỉ dùng cho cột TEXT', 'Hai tùy chọn hoàn toàn không khác nhau trong mọi tình huống', 'NO ACTION cho phép hoãn kiểm tra đến cuối giao tác (DEFERRABLE), RESTRICT kiểm tra ngay lập tức', 'RESTRICT xóa luôn bản ghi con', 'C', 0.50, 'NO ACTION có thể kết hợp DEFERRABLE INITIALLY DEFERRED để kiểm tra lúc COMMIT.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB10] Thực thể kết hợp (Associative Entity) được sử dụng khi nào trong mô hình ERD?',
 'Khi bảng không có khóa chính', 'Khi thuộc tính là kiểu BOOLEAN', 'Khi xóa bỏ toàn bộ khóa ngoại', 'Khi mối quan hệ N-M có thuộc tính riêng hoặc cần liên kết với thực thể khác', 'D', 0.50, 'Ví dụ quan hệ sinh_vien - de_thi phát sinh thực thể bai_lam mang điểm và thời gian.', 'san_sang'),

-- CD01 - kho (10 câu)
(1, 'kho', '[CD01-K01] Khi thiết kế mô hình phân cấp cha-con (Supertype/Subtype) với tính chất rời nhau và đầy đủ (Disjoint, Total), phương án lưu 1 bảng chung dùng cột phân loại có nhược điểm gì?',
 'Phát sinh nhiều giá trị NULL ở các cột chuyên biệt và khó đặt NOT NULL trực tiếp', 'Không thể tạo khóa chính', 'Không hỗ trợ chỉ mục B-tree', 'Không thể dùng câu lệnh SELECT', 'A', 0.50, 'Single Table Inheritance dễ gây cột thưa NULL nếu các lớp con có nhiều thuộc tính riêng.', 'san_sang'),
(1, 'kho', '[CD01-K02] Với mối quan hệ tam phân (Ternary Relationship) R(A, B, C), việc tách thành 3 quan hệ nhị phân (A-B, B-C, A-C) có luôn tương đương ngữ nghĩa không?',
 'Tương đương nếu có chỉ mục', 'Không, vì 3 quan hệ nhị phân không lưu được ràng buộc đồng thời của bộ ba (a, b, c)', 'Luôn tương đương trong mọi trường hợp', 'Chỉ khác khi dùng kiểu DATE', 'B', 0.50, 'Quan hệ tam phân lưu sự kết hợp đồng thời của cả 3 thực thể tại cùng một sự kiện.', 'san_sang'),
(1, 'kho', '[CD01-K03] Tại sao trong hệ thống thi trực tuyến cần lưu cột diem_cau trong bảng de_thi_cau_hoi thay vì chỉ đọc diem_mac_dinh từ cau_hoi?',
 'Vì khóa ngoại không trỏ tới cau_hoi được', 'Để giảm số dòng bảng de_thi_cau_hoi', 'Để giữ lịch sử điểm của đề thi ổn định khi câu hỏi gốc thay đổi điểm mặc định sau này', 'Vì PostgreSQL không cho JOIN bảng cau_hoi', 'C', 0.50, 'Snapshot điểm số theo từng đề thi giúp bảo toàn dữ liệu lịch sử chấm bài.', 'san_sang'),
(1, 'kho', '[CD01-K04] Khóa ngoại tham chiếu tới một ràng buộc UNIQUE (không phải PRIMARY KEY) trong PostgreSQL có hợp lệ không và cần điều kiện gì?',
 'Không bao giờ hợp lệ', 'Chỉ hợp lệ với kiểu INT', 'Hợp lệ với mọi cột bất kỳ không cần UNIQUE', 'Hợp lệ, miễn là tập cột được tham chiếu có ràng buộc PRIMARY KEY hoặc UNIQUE (không thể tham chiếu chỉ mục bộ phận)', 'D', 0.50, 'PostgreSQL yêu cầu cột đích của FK phải có ràng buộc UNIQUE hoặc PRIMARY KEY.', 'san_sang'),
(1, 'kho', '[CD01-K05] Trong bảng bai_lam(sinh_vien_id, de_thi_id, lan_thi), nếu muốn tối đa một sinh viên chỉ có một bài đang làm (trang_thai = ''dang_lam'') tại một thời điểm cho mỗi đề, thiết kế DDL nào tối ưu nhất?',
 'Tạo Partial Unique Index: CREATE UNIQUE INDEX ... ON bai_lam(sinh_vien_id, de_thi_id) WHERE trang_thai = ''dang_lam''', 'Đặt UNIQUE(sinh_vien_id, trang_thai)', 'Tạo khóa chính trên trang_thai', 'Không thể thực hiện bằng chỉ mục', 'A', 0.50, 'Partial Unique Index kiểm soát tính duy nhất có điều kiện với hiệu năng cao.', 'san_sang'),
(1, 'kho', '[CD01-K06] Khóa thay thế (Surrogate Key) như bai_lam_id so với Khóa tự nhiên (Natural Key) (sinh_vien_id, de_thi_id, lan_thi) mang lại lợi ích kiến trúc gì khi nối bảng chi_tiet_bai_lam?',
 'Cho phép trùng lặp hoàn toàn các lần thi', 'Giảm kích thước khóa ngoại ở bảng con và giữ nguyên tham chiếu khi quy tắc nghiệp vụ khóa tự nhiên thay đổi', 'Loại bỏ nhu cầu đánh chỉ mục', 'Tự động chuẩn hóa lên 3NF', 'B', 0.50, 'Surrogate key gọn nhẹ cho FK nhưng vẫn giữ UNIQUE constraint trên natural key.', 'san_sang'),
(1, 'kho', '[CD01-K07] Khi chuyển đổi thực thể yếu chi_tiet_bai_lam nếu dùng khóa nhận diện (Identifying Relationship), khóa chính của bảng con sẽ có cấu trúc gì?',
 'Chỉ gồm đáp án chọn', 'Không có khóa chính', 'Khóa phức hợp gồm khóa chính của bảng cha cộng thêm thuộc tính phân biệt của bảng con', 'Chỉ gồm thuộc tính thời gian trả lời', 'C', 0.50, 'Quan hệ nhận diện đưa PK của bảng cha vào thành một phần PK của bảng con.', 'san_sang'),
(1, 'kho', '[CD01-K08] Trong mô hình CSDL quan hệ, ràng buộc CHECK trên một bảng chỉ kiểm tra được phạm vi dữ liệu nào một cách trực tiếp và an toàn?',
 'Tổng các dòng ở bảng khác', 'Dữ liệu từ truy vấn SELECT sang bảng cha', 'Trạng thái của phiên giao tác khác', 'Các cột thuộc cùng một dòng (row-level) trong bảng đó', 'D', 0.50, 'CHECK constraint chỉ cho phép tham chiếu các cột của chính dòng hiện tại.', 'san_sang'),
(1, 'kho', '[CD01-K09] Trong PostgreSQL, nếu dùng ON DELETE CASCADE trên chuỗi A -> B -> C mà bảng C lại có FK ON DELETE RESTRICT từ bảng D, điều gì xảy ra khi xóa dòng ở A?',
 'Toàn bộ lệnh DELETE ở A bị hủy và rollback nếu D đang tham chiếu tới bản ghi C sắp bị xóa', 'A và B bị xóa, riêng C giữ lại', 'Hệ thống tự bỏ qua ràng buộc ở D', 'Dữ liệu bảng D bị xóa theo', 'A', 0.50, 'Tính nguyên tử của giao tác và toàn vẹn tham chiếu buộc toàn bộ thao tác xóa phải bị từ chối.', 'san_sang'),
(1, 'kho', '[CD01-K10] Để đảm bảo ràng buộc loại trừ (không cho phép hai ca thi của cùng phòng thi giao nhau về khoảng thời gian tstzrange), PostgreSQL cung cấp loại ràng buộc đặc biệt nào?',
 'FOREIGN KEY USING GIN', 'EXCLUDE USING GIST (phong_id WITH =, khoang_tg WITH &&)', 'CHECK (khoang_tg <> khoang_tg)', 'UNIQUE (phong_id, khoang_tg)', 'B', 0.50, 'Exclusion constraint với GiST ngăn chặn hiệu quả sự chồng lấn khoảng thời gian.', 'san_sang'),

-- ---------- CHỦ ĐỀ 2: Chuẩn hóa dữ liệu và Phụ thuộc hàm (30 câu san_sang) ----------
-- CD02 - de (10 câu)
(2, 'de', '[CD02-D01] Mục tiêu chính của quá trình chuẩn hóa cơ sở dữ liệu là gì?',
 'Bỏ qua toàn bộ khóa chính', 'Giảm số lượng bảng xuống còn 1', 'Giảm dư thừa dữ liệu và tránh các bất thường khi thêm, sửa, xóa', 'Tăng số lượng cột trùng lặp', 'C', 0.50, 'Chuẩn hóa loại bỏ dư thừa và các bất thường cập nhật (anomalies).', 'san_sang'),
(2, 'de', '[CD02-D02] Điều kiện để một quan hệ đạt chuẩn 1NF (First Normal Form) là gì?',
 'Không có khóa ngoại', 'Mọi cột đều có kiểu INT', 'Phải có ít nhất 5 cột', 'Mọi thuộc tính đều chứa giá trị nguyên tử (atomic), không có nhóm lặp hay đa trị', 'D', 0.50, '1NF yêu cầu mỗi ô trong bảng chỉ chứa một giá trị đơn, không phân tách được nữa.', 'san_sang'),
(2, 'de', '[CD02-D03] Phụ thuộc hàm X -> Y có nghĩa là gì?',
 'Biết giá trị của X xác định duy nhất giá trị của Y', 'Y luôn lớn hơn X', 'X và Y bắt buộc cùng kiểu dữ liệu', 'X phụ thuộc vào khóa ngoại Y', 'A', 0.50, 'Hai bộ có cùng giá trị trên X thì phải có cùng giá trị trên Y.', 'san_sang'),
(2, 'de', '[CD02-D04] Một quan hệ đạt chuẩn 2NF khi nào?',
 'Không có khóa chính phức hợp', 'Đạt 1NF và không có thuộc tính không khóa nào phụ thuộc bộ phận vào khóa', 'Chỉ cần không có giá trị NULL', 'Có đúng 2 cột', 'B', 0.50, '2NF loại bỏ phụ thuộc hàm bộ phận vào một phần của khóa ứng viên.', 'san_sang'),
(2, 'de', '[CD02-D05] Một quan hệ đạt chuẩn 3NF khi nào?',
 'Mọi cột đều là khóa chính', 'Có nhiều hơn 3 bảng', 'Đạt 2NF và không có phụ thuộc bắc cầu của thuộc tính không khóa vào khóa', 'Đạt 1NF và có khóa ngoại', 'C', 0.50, '3NF loại bỏ phụ thuộc bắc cầu A -> B -> C với B không phải khóa và C không khóa.', 'san_sang'),
(2, 'de', '[CD02-D06] Hiện tượng "khi xóa sinh viên cuối cùng của một lớp thì thông tin tên khoa của lớp đó cũng bị mất" gọi là gì?',
 'Bất thường chèn (Insert anomaly)', 'Phụ thuộc tầm thường', 'Khóa ứng viên', 'Bất thường xóa (Delete anomaly)', 'D', 0.50, 'Delete anomaly xảy ra khi việc xóa một thực thể làm mất thông tin thực thể khác lưu chung bảng.', 'san_sang'),
(2, 'de', '[CD02-D07] Siêu khóa (Superkey) là gì?',
 'Tập thuộc tính xác định duy nhất mọi bộ trong quan hệ', 'Khóa chỉ có đúng 1 thuộc tính', 'Thuộc tính cho phép giá trị NULL', 'Khóa ngoại trỏ sang bảng khác', 'A', 0.50, 'Siêu khóa xác định duy nhất toàn bộ các thuộc tính của quan hệ (bao đóng bằng U).', 'san_sang'),
(2, 'de', '[CD02-D08] Khóa ứng viên (Candidate Key) là siêu khóa có đặc điểm gì?',
 'Luôn trùng với khóa ngoại', 'Siêu khóa tối tiểu (bỏ đi bất kỳ thuộc tính nào thì không còn là siêu khóa)', 'Siêu khóa có nhiều thuộc tính nhất', 'Thuộc tính bất kỳ kiểu chuỗi', 'B', 0.50, 'Khóa ứng viên không chứa tập con thực sự nào cũng là siêu khóa.', 'san_sang'),
(2, 'de', '[CD02-D09] Quy tắc phản xạ trong hệ tiên đề Armstrong phát biểu điều gì?',
 'Nếu X -> Y và Y -> Z thì X -> Z', 'Nếu X -> Y thì X -> Z', 'Nếu Y là tập con của X thì X -> Y', 'Nếu X -> Y thì Y -> X', 'C', 0.50, 'X -> Y khi Y ⊆ X là phụ thuộc hàm tầm thường (Reflexivity).', 'san_sang'),
(2, 'de', '[CD02-D10] Thuộc tính khóa (Prime Attribute) là thuộc tính như thế nào?',
 'Thuộc tính luôn đứng đầu bảng', 'Thuộc tính không nằm trong khóa chính', 'Thuộc tính có ràng buộc CHECK', 'Thuộc tính tham gia vào ít nhất một khóa ứng viên của quan hệ', 'D', 0.50, 'Thuộc tính thuộc bất kỳ khóa ứng viên nào gọi là thuộc tính khóa.', 'san_sang'),

-- CD02 - trung_binh (10 câu)
(2, 'trung_binh', '[CD02-TB01] Cho quan hệ R(A, B, C, D) và tập phụ thuộc hàm F = {A -> B, B -> C, A -> D}. Bao đóng A+ là tập nào?',
 '{A, B, C, D}', '{A, B, D}', '{A, B}', '{A, C, D}', 'A', 0.50, 'Từ A có B, D; từ B suy ra C, nên A+ = {A, B, C, D}.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB02] Nếu một quan hệ đạt 1NF và mọi khóa ứng viên của nó đều chỉ gồm 1 thuộc tính đơn, quan hệ đó chắc chắn đạt ít nhất dạng chuẩn nào?',
 '4NF', '2NF', '3NF', 'BCNF', 'B', 0.50, 'Khóa chỉ có 1 thuộc tính thì không thể tồn tại phụ thuộc bộ phận, nên luôn đạt 2NF.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB03] Cho bảng chi_tiet_bai_lam(bai_lam_id, cau_hoi_id, ten_chu_de, dap_an_chon) với khóa chính (bai_lam_id, cau_hoi_id). Cột ten_chu_de vi phạm dạng chuẩn nào?',
 'Chỉ vi phạm 1NF', 'Không vi phạm chuẩn nào', 'Vi phạm 2NF vì ten_chu_de chỉ phụ thuộc vào cau_hoi_id (bộ phận của khóa)', 'Đạt chuẩn BCNF', 'C', 0.50, 'cau_hoi_id -> ten_chu_de là phụ thuộc bộ phận vào một phần khóa chính.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB04] Cho bảng sinh_vien(ma_sv, ho_ten, ma_lop, ten_lop) với khóa ma_sv và ma_lop -> ten_lop. Quan hệ này đạt tối đa dạng chuẩn nào?',
 '3NF', 'BCNF', 'Chưa đạt 1NF', '2NF (vi phạm 3NF do phụ thuộc bắc cầu ma_sv -> ma_lop -> ten_lop)', 'D', 0.50, 'ten_lop phụ thuộc bắc cầu vào khóa ma_sv thông qua ma_lop.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB05] Điều kiện của dạng chuẩn Boyce-Codd (BCNF) đối với mọi phụ thuộc hàm không tầm thường X -> Y là gì?',
 'X phải là một siêu khóa của quan hệ', 'Y phải là khóa chính', 'X và Y đều không phải khóa', 'Quan hệ chỉ có 2 thuộc tính', 'A', 0.50, 'BCNF yêu cầu vế trái của mọi PTH không tầm thường X -> Y đều là siêu khóa.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB06] Khi thực hiện tách một quan hệ R thành R1 và R2, hai tính chất quan trọng nhất cần xét là gì?',
 'Chỉ cần giữ nguyên khóa ngoại', 'Kết nối không mất thông tin (Lossless Join) và bảo toàn phụ thuộc hàm', 'Số dòng bằng nhau và tên cột giống nhau', 'Giảm dung lượng đĩa và tăng số NULL', 'B', 0.50, 'Lossless join là bắt buộc để không sinh ra bộ giả khi JOIN lại.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB07] Phép tách R thành R1 và R2 đảm bảo kết nối không mất thông tin (Lossless Join) khi thỏa mãn điều kiện nào trên tập giao (R1 ∩ R2)?',
 'R1 và R2 có số cột bằng nhau', 'R1 ∩ R2 chỉ có kiểu số nguyên', '(R1 ∩ R2) -> R1 hoặc (R1 ∩ R2) -> R2 suy diễn được từ F', 'R1 ∩ R2 phải là tập rỗng', 'C', 0.50, 'Phần giao phải là siêu khóa của ít nhất một trong hai quan hệ con.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB08] Phủ tối tiểu (Minimal Cover / Canonical Cover) của tập phụ thuộc hàm F không yêu cầu tính chất nào sau đây?',
 'Vế phải của mỗi phụ thuộc hàm chỉ gồm 1 thuộc tính', 'Không có thuộc tính dư thừa ở vế trái', 'Không có phụ thuộc hàm dư thừa trong tập', 'Vế trái của mỗi phụ thuộc hàm chỉ chứa đúng 1 thuộc tính', 'D', 0.50, 'Vế trái có thể chứa nhiều thuộc tính nếu không có thuộc tính dư thừa.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB09] Cho R(A, B, C) và F = {A -> B, B -> A, B -> C}. Khóa ứng viên của R là gì?',
 'Có hai khóa ứng viên là A và B', 'Chỉ có khóa ứng viên AB', 'Chỉ có khóa ứng viên C', 'Khóa ứng viên là AC', 'A', 0.50, 'Cả A+ và B+ đều bằng {A, B, C} và đều tối tiểu.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB10] Trong thực tế thiết kế CSDL, khi nào người ta chủ động phi chuẩn hóa (Denormalization)?',
 'Để tránh tạo chỉ mục', 'Khi cần tăng tốc độ đọc báo cáo phức tạp và chấp nhận chi phí đồng bộ dữ liệu dư thừa', 'Khi chưa biết xác định khóa chính', 'Khi bảng có quá ít dòng', 'B', 0.50, 'Phi chuẩn hóa có kiểm soát giúp giảm JOIN ở hệ thống đọc nhiều hoặc kho dữ liệu.', 'san_sang'),

-- CD02 - kho (10 câu)
(2, 'kho', '[CD02-K01] Sự khác biệt cốt lõi giữa chuẩn 3NF và chuẩn BCNF là gì?',
 '3NF không cho phép khóa phức hợp', 'BCNF chỉ áp dụng cho bảng không có khóa', '3NF cho phép X -> A khi A là thuộc tính khóa dù X không là siêu khóa; BCNF thì không cho phép', 'BCNF yếu hơn 3NF', 'C', 0.50, 'Mọi quan hệ BCNF đều đạt 3NF nhưng chiều ngược lại không luôn đúng.', 'san_sang'),
(2, 'kho', '[CD02-K02] Cho R(A, B, C) với F = {AB -> C, C -> B}. Nhận định nào sau đây chính xác về dạng chuẩn của R?',
 'R đạt BCNF', 'R chỉ đạt 1NF', 'R vi phạm 2NF', 'R đạt 3NF nhưng vi phạm BCNF vì C -> B có C không phải siêu khóa (dù B là thuộc tính khóa)', 'D', 0.50, 'Các khóa ứng viên là AB và AC. C -> B có vế phải B là prime nên đạt 3NF, nhưng C không là siêu khóa nên vi phạm BCNF.', 'san_sang'),
(2, 'kho', '[CD02-K03] Phát biểu nào đúng về thuật toán phân rã về BCNF và 3NF?',
 'Luôn có thể tách một quan hệ bất kỳ về 3NF vừa lossless join vừa bảo toàn PTH; còn về BCNF luôn lossless join nhưng có thể làm mất PTH', 'Cả BCNF và 3NF đều không đảm bảo lossless join', 'BCNF luôn bảo toàn mọi phụ thuộc hàm', '3NF không bao giờ bảo toàn phụ thuộc hàm', 'A', 0.50, 'Ví dụ R(A,B,C) với AB->C, C->B khi tách về BCNF thành (C,B) và (A,C) sẽ mất PTH AB->C.', 'san_sang'),
(2, 'kho', '[CD02-K04] Cho R(A, B, C, D, E) và F = {AB -> C, C -> D, D -> E}. Tìm tất cả các khóa ứng viên của R.',
 'Khóa ứng viên là ABE', 'Chỉ có một khóa ứng viên duy nhất là AB', 'Có hai khóa ứng viên là AB và CD', 'Khóa ứng viên là ABC', 'B', 0.50, 'A và B không xuất hiện ở vế phải của bất kỳ PTH nào nên bắt buộc có trong mọi khóa; (AB)+ = ABCDE.', 'san_sang'),
(2, 'kho', '[CD02-K05] Phụ thuộc đa trị (MVD: X ->> Y) là cơ sở để định nghĩa dạng chuẩn nào?',
 'Chuẩn 3NF', 'Chuẩn 1NF', 'Chuẩn 4NF', 'Chuẩn 2NF', 'C', 0.50, '4NF xử lý các phụ thuộc đa trị độc lập gây dư thừa tích Đề-các.', 'san_sang'),
(2, 'kho', '[CD02-K06] Trong hệ tiên đề Armstrong, quy tắc giả bắc cầu (Pseudotransitivity) phát biểu rằng từ X -> Y và WY -> Z ta suy ra được gì?',
 'W -> Z', 'XY -> W', 'Z -> WX', 'WX -> Z', 'D', 0.50, 'Nhân thêm W vào X -> Y được WX -> WY, kết hợp WY -> Z cho WX -> Z.', 'san_sang'),
(2, 'kho', '[CD02-K07] Để kiểm tra hai tập phụ thuộc hàm F và G có tương đương nhau (F+ = G+) không, ta cần kiểm tra điều kiện nào?',
 'Mọi PTH trong F đều suy diễn được từ G và ngược lại mọi PTH trong G đều suy diễn được từ F', 'Số lượng PTH trong F và G phải bằng nhau', 'Các vế trái trong F và G giống hệt nhau từng ký tự', 'F và G đều chỉ có 1 thuộc tính vế phải', 'A', 0.50, 'F phủ G và G phủ F nghĩa là bao đóng của mỗi vế trái dưới tập kia chứa vế phải tương ứng.', 'san_sang'),
(2, 'kho', '[CD02-K08] Trong bảng bai_lam(bai_lam_id, de_thi_id, tong_so_cau_de, tong_diem), nếu tong_so_cau_de xác định bởi de_thi_id, việc lưu tong_so_cau_de trong bai_lam vi phạm dạng chuẩn nào và giải pháp đúng là gì?',
 'Vi phạm 4NF; xóa khóa chính bai_lam_id', 'Vi phạm 3NF (phụ thuộc bắc cầu qua de_thi_id); bỏ cột dư thừa ở bai_lam và lấy từ bảng de_thi', 'Đạt BCNF', 'Vi phạm 1NF; tách tong_so_cau_de thành mảng', 'B', 0.50, 'bai_lam_id -> de_thi_id -> tong_so_cau_de là phụ thuộc bắc cầu.', 'san_sang'),
(2, 'kho', '[CD02-K09] Cho R(A, B, C, D) với F = {A -> B, B -> C, C -> D, D -> A}. Số lượng khóa ứng viên của R là bao nhiêu?',
 '2 khóa ứng viên (AB, CD)', 'Không có khóa ứng viên', '4 khóa ứng viên (A, B, C, D)', '1 khóa ứng viên (A)', 'C', 0.50, 'Chu trình phụ thuộc hàm làm cho mỗi thuộc tính đơn đều có bao đóng bằng toàn bộ R.', 'san_sang'),
(2, 'kho', '[CD02-K10] Khi lưu cột tong_diem trong bảng bai_lam (dẫn xuất từ SUM(chi_tiet_bai_lam.diem_dat_duoc)), vì sao hệ thống thực tế thường giữ cột này kèm Trigger hoặc Procedure đồng bộ thay vì xóa bỏ hoàn toàn?',
 'Vì SQL không có hàm SUM', 'Vì BCNF bắt buộc phải có cột tổng hợp', 'Vì không thể JOIN hai bảng bai_lam và chi_tiet_bai_lam', 'Đánh đổi phi chuẩn hóa có kiểm soát để truy vấn bảng điểm nhanh mà vẫn đảm bảo nhất quán qua Trigger/Procedure', 'D', 0.50, 'Lưu giá trị tổng hợp kèm cơ chế đồng bộ chặt chẽ giúp tối ưu đọc báo cáo.', 'san_sang'),

-- ---------- CHỦ ĐỀ 3: Ngôn ngữ truy vấn SQL nâng cao (30 câu san_sang) ----------
-- CD03 - de (10 câu)
(3, 'de', '[CD03-D01] Trong câu lệnh SELECT, mệnh đề HAVING được sử dụng để làm gì?',
 'Lọc các nhóm sau khi thực hiện GROUP BY', 'Lọc từng dòng trước khi GROUP BY', 'Sắp xếp kết quả giảm dần', 'Đổi tên bảng tạm', 'A', 0.50, 'WHERE lọc dòng trước khi gom nhóm; HAVING lọc trên kết quả các nhóm.', 'san_sang'),
(3, 'de', '[CD03-D02] Phép nối LEFT JOIN giữa bảng A và bảng B trả về kết quả như thế nào?',
 'Tích Đề-các của A và B', 'Tất cả dòng của bảng A và các dòng khớp từ bảng B (NULL nếu B không khớp)', 'Chỉ các dòng khớp ở cả A và B', 'Tất cả dòng của bảng B và NULL cho A', 'B', 0.50, 'LEFT OUTER JOIN giữ lại toàn bộ bản ghi của bảng bên trái.', 'san_sang'),
(3, 'de', '[CD03-D03] Từ khóa nào loại bỏ các dòng trùng lặp trong kết quả của câu lệnh SELECT?',
 'FILTER', 'SINGLE', 'DISTINCT', 'UNIQUE_ROW', 'C', 0.50, 'SELECT DISTINCT trả về các bộ giá trị duy nhất.', 'san_sang'),
(3, 'de', '[CD03-D04] Trong PostgreSQL, để kiểm tra một cột có giá trị rỗng (NULL) hay không, cú pháp đúng là gì?',
 'WHERE thoi_gian_nop = NULL', 'WHERE thoi_gian_nop == NULL', 'WHERE NULL(thoi_gian_nop)', 'WHERE thoi_gian_nop IS NULL', 'D', 0.50, 'Trong SQL, mọi phép so sánh với NULL bằng toán tử = đều trả về UNKNOWN; phải dùng IS NULL.', 'san_sang'),
(3, 'de', '[CD03-D05] Hàm COALESCE(a, b, c) trong PostgreSQL trả về giá trị gì?',
 'Giá trị khác NULL đầu tiên trong danh sách đối số', 'Tổng của a, b và c', 'Giá trị lớn nhất trong a, b, c', 'Luôn trả về c', 'A', 0.50, 'COALESCE rất hữu ích để gán giá trị mặc định khi biểu thức trả về NULL.', 'san_sang'),
(3, 'de', '[CD03-D06] Sự khác biệt giữa COUNT(*) và COUNT(dap_an_chon) là gì?',
 'COUNT(dap_an_chon) đếm số ký tự của cột', 'COUNT(*) đếm mọi dòng kể cả NULL; COUNT(dap_an_chon) bỏ qua các dòng có dap_an_chon IS NULL', 'Hai biểu thức luôn cho kết quả giống hệt nhau', 'COUNT(*) chỉ đếm cột khóa chính', 'B', 0.50, 'COUNT(col) chỉ đếm những dòng mà col khác NULL.', 'san_sang'),
(3, 'de', '[CD03-D07] Trong câu lệnh SELECT chuẩn SQL, thứ tự thực thi logic đúng của các mệnh đề là gì?',
 'ORDER BY -> WHERE -> FROM -> SELECT', 'GROUP BY -> FROM -> SELECT -> HAVING', 'FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY -> LIMIT', 'SELECT -> FROM -> WHERE -> ORDER BY', 'C', 0.50, 'Hiểu thứ tự thực thi logic giúp biết lý do alias ở SELECT không dùng được trong WHERE.', 'san_sang'),
(3, 'de', '[CD03-D08] Sự khác biệt giữa UNION và UNION ALL khi gộp hai tập kết quả có cùng cấu trúc cột là gì?',
 'UNION ALL tự động sắp xếp tăng dần', 'UNION chỉ nối được tối đa 10 dòng', 'UNION ALL xóa các dòng NULL', 'UNION loại bỏ các dòng trùng lặp còn UNION ALL giữ lại toàn bộ kể cả trùng', 'D', 0.50, 'UNION ALL nhanh hơn vì không phải thực hiện bước sắp xếp/băm để loại trùng.', 'san_sang'),
(3, 'de', '[CD03-D09] Để lấy 5 sinh viên có điểm cao nhất trong kỳ thi, cặp mệnh đề nào đúng trong PostgreSQL?',
 'ORDER BY tong_diem DESC LIMIT 5', 'TOP 5 ORDER BY tong_diem', 'GROUP BY tong_diem LIMIT 5', 'FILTER 5 BY tong_diem DESC', 'A', 0.50, 'PostgreSQL dùng ORDER BY ... DESC LIMIT n (hoặc FETCH FIRST n ROWS ONLY).', 'san_sang'),
(3, 'de', '[CD03-D10] Khung nhìn (VIEW) thông thường trong PostgreSQL lưu trữ cái gì trên đĩa?',
 'Lưu tệp CSV xuất ra ngoài', 'Lưu định nghĩa câu truy vấn SQL, không lưu bản sao dữ liệu vật lý', 'Lưu toàn bộ bản sao dữ liệu như một bảng vật lý', 'Chỉ lưu tên các cột khóa chính', 'B', 0.50, 'Standard VIEW được mở rộng (query rewrite) mỗi khi truy vấn.', 'san_sang'),

-- CD03 - trung_binh (10 câu)
(3, 'trung_binh', '[CD03-TB01] Biểu thức bảng thông dụng CTE (WITH ... AS (...)) mang lại ưu điểm gì so với subquery lồng sâu?',
 'Cho phép bỏ qua toàn bộ khóa ngoại', 'Tự động xóa dữ liệu bảng gốc', 'Tăng tính dễ đọc, có thể tái sử dụng nhiều lần trong cùng truy vấn và hỗ trợ đệ quy (WITH RECURSIVE)', 'Luôn tự động tạo bảng vĩnh viễn trên đĩa', 'C', 0.50, 'CTE giúp chia nhỏ truy vấn phức tạp thành các bước logic rõ ràng.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB02] Khác biệt giữa RANK() và DENSE_RANK() khi xếp hạng hai sinh viên đồng điểm cao nhất (cùng 9.50) và người tiếp theo đạt 9.00 là gì?',
 'RANK() gán 1, 2, 3; còn DENSE_RANK() gán 1, 1, 3', 'Cả hai đều gán 1, 1, 2', 'DENSE_RANK() không hỗ trợ ORDER BY', 'RANK() gán hạng 1, 1, 3; còn DENSE_RANK() gán hạng 1, 1, 2', 'D', 0.50, 'RANK() tạo khoảng trống thứ hạng sau đồng hạng; DENSE_RANK() đánh số liên tiếp.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB03] Khi sử dụng Window Function (như AVG(tong_diem) OVER (PARTITION BY lop_hoc)), số lượng dòng trả về thay đổi như thế nào so với GROUP BY lop_hoc?',
 'Giữ nguyên từng dòng chi tiết của bảng, đồng thời gắn thêm giá trị tổng hợp của từng phân vùng', 'Thu gọn còn đúng 1 dòng mỗi lớp', 'Luôn giảm một nửa số dòng', 'Loại bỏ các dòng có điểm dưới trung bình', 'A', 0.50, 'Window function tính toán trên cửa sổ dòng mà không gộp mất chi tiết từng bản ghi.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB04] Trong PostgreSQL, mệnh đề FILTER (WHERE ...) đi kèm hàm tổng hợp như COUNT(*) FILTER (WHERE dung_sai = TRUE) có tác dụng gì?',
 'Chỉ dùng được trong Trigger', 'Đếm có điều kiện trực tiếp trong hàm tổng hợp mà không cần CASE WHEN rườm rà', 'Xóa các dòng có dung_sai = FALSE', 'Thay thế hoàn toàn mệnh đề FROM', 'B', 0.50, 'Aggregate FILTER là cú pháp chuẩn SQL rất gọn và sạch trong PostgreSQL.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB05] Hàm generate_series(1, 20) trong PostgreSQL thuộc loại hàm nào và thường dùng làm gì?',
 'Hàm băm mật khẩu', 'Hàm chỉ dùng trong câu lệnh DROP', 'Set-Returning Function (hàm trả về tập hợp), dùng sinh dãy số hoặc chuỗi thời gian kiểm thử', 'Hàm tổng hợp giống SUM', 'C', 0.50, 'generate_series sinh ra tập dòng liên tiếp rất hữu ích khi tạo dữ liệu mẫu hoặc điền khoảng trống.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB06] Materialized View khác với View thông thường ở điểm nào quan trọng nhất?',
 'Materialized View không thể dùng SELECT', 'View thông thường nhanh hơn khi không cần cập nhật', 'Materialized View tự động cập nhật sau mỗi INSERT không cần làm mới', 'Materialized View lưu trữ kết quả truy vấn vật lý trên đĩa và cần lệnh REFRESH MATERIALIZED VIEW để cập nhật dữ liệu mới', 'D', 0.50, 'Materialized View lưu snapshot kết quả để tăng tốc báo cáo nặng.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB07] Trong truy vấn tìm sinh viên CHƯA từng làm bất kỳ bài thi nào, vì sao toán tử NOT IN (subquery) dễ gây lỗi trả về 0 dòng nếu subquery có giá trị NULL?',
 'Vì x NOT IN (a, NULL) tương đương x <> a AND x <> NULL, cho kết quả UNKNOWN', 'Vì PostgreSQL cấm dùng NOT IN với INT', 'Vì NULL tự động bằng mọi số', 'Vì NOT IN chỉ chạy với bảng tạm', 'A', 0.50, 'Nên dùng NOT EXISTS hoặc LEFT JOIN ... WHERE pk IS NULL để an toàn trước giá trị NULL.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB08] Trong PostgreSQL, để chọn ngẫu nhiên N câu hỏi trong một nhóm (chu_de_id, muc_do) bằng SQL thuần, biểu thức ORDER BY nào thường được dùng cho tập dữ liệu vừa phải?',
 'GROUP BY random() LIMIT N', 'ORDER BY random() LIMIT N', 'ORDER BY first() LIMIT N', 'ORDER BY distinct() LIMIT N', 'B', 0.50, 'Kết hợp ROW_NUMBER() OVER (PARTITION BY chu_de_id, muc_do ORDER BY random()) giúp lấy ngẫu nhiên theo từng ô ma trận.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB09] Truy vấn EXISTS (SELECT 1 FROM ...) hoạt động hiệu quả hơn IN ở điểm nào trong nhiều trường hợp?',
 'Không cần điều kiện liên kết bảng', 'Tự động tạo khóa ngoại mới', 'Có thể dừng tìm kiếm ngay khi gặp dòng khớp đầu tiên (short-circuit) và an toàn với NULL', 'Luôn trả về toàn bộ các cột của bảng con', 'C', 0.50, 'Semi-join của EXISTS dừng ngay khi tìm thấy 1 bản ghi thỏa điều kiện.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB10] Toán tử STRING_AGG(ma_de, '', '' ORDER BY ma_de) trong PostgreSQL dùng để làm gì?',
 'Tách một chuỗi thành nhiều dòng', 'Đếm số ký tự trong ma_de', 'So sánh hai chuỗi không phân biệt dấu', 'Gộp các chuỗi ma_de trong cùng nhóm thành một chuỗi duy nhất ngăn cách bởi dấu phẩy', 'D', 0.50, 'STRING_AGG là hàm tổng hợp chuỗi chuẩn của PostgreSQL.', 'san_sang'),

-- CD03 - kho (10 câu)
(3, 'kho', '[CD03-K01] Sự khác biệt khi đặt điều kiện lọc bảng phải `AND b.trang_thai = ''da_cham''` vào mệnh đề ON so với mệnh đề WHERE trong câu lệnh `A LEFT JOIN B` là gì?',
 'Đặt ở ON giữ lại toàn bộ dòng của A (kể cả khi B không thỏa); đặt ở WHERE biến truy vấn thành tương đương INNER JOIN và loại mất các dòng A không khớp', 'Hai cách viết cho kết quả giống hệt nhau', 'Đặt ở ON gây lỗi cú pháp SQL', 'Đặt ở WHERE giữ nhiều dòng hơn đặt ở ON', 'A', 0.50, 'Điều kiện ở WHERE lọc sau khi đã nối, nên các dòng B bị NULL sẽ bị loại nếu lọc cột của B.', 'san_sang'),
(3, 'kho', '[CD03-K02] Từ khóa LATERAL trong `FROM ma_tran_de m CROSS JOIN LATERAL (...)` cho phép subquery phía sau làm điều gì mà subquery thông thường trong FROM không làm được?',
 'Chạy song song trên nhiều CSDL khác nhau', 'Tham chiếu trực tiếp tới các cột của bảng đứng trước nó (m.ma_tran_id) trong cùng mệnh đề FROM', 'Bỏ qua kiểm tra quyền người dùng', 'Tự động tạo bảng mới', 'B', 0.50, 'LATERAL join cực kỳ mạnh cho bài toán Top-N per group hoặc sinh câu hỏi ngẫu nhiên theo từng dòng ma trận.', 'san_sang'),
(3, 'kho', '[CD03-K03] Với câu lệnh `REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke;`, PostgreSQL yêu cầu điều kiện bắt buộc nào trên Materialized View?',
 'Chỉ chạy được trên bảng dưới 100 dòng', 'Phải tắt toàn bộ kết nối khác', 'Phải có ít nhất một UNIQUE INDEX không chứa biểu thức hoặc cột nullable tùy tiện bao phủ toàn bộ dòng duy nhất (không có WHERE)', 'Phải không có bất kỳ chỉ mục nào', 'C', 0.50, 'CONCURRENTLY cần UNIQUE INDEX để đối chiếu chênh lệch cũ-mới mà không khóa đọc View.', 'san_sang'),
(3, 'kho', '[CD03-K04] Khi dùng Window Function `SUM(diem) OVER (ORDER BY ngay_tao)` không chỉ định khung (frame), mặc định PostgreSQL áp dụng khung nào và hệ quả gì khi có 2 dòng cùng ngay_tao?',
 'ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING', 'Chỉ tính đúng 1 dòng hiện tại', 'Báo lỗi trùng khóa thời gian', 'RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW; các dòng trùng ngay_tao (peers) được cộng dồn chung một mức', 'D', 0.50, 'Mặc định là RANGE chứ không phải ROWS; dùng ROWS UNBOUNDED PRECEDING nếu muốn cộng lũy kế từng dòng riêng lẻ.', 'san_sang'),
(3, 'kho', '[CD03-K05] Để kiểm tra xem một đề thi đã sinh có khớp 100% với ma trận đề tương ứng về mọi ô (chủ đề, mức độ, số câu, điểm mỗi câu) hay không bằng một câu SQL đối chiếu hai chiều, kỹ thuật nào đầy đủ nhất?',
 'FULL OUTER JOIN giữa chi_tiet_ma_tran và tập hợp nhóm từ de_thi_cau_hoi JOIN cau_hoi theo (chu_de_id, muc_do)', 'Chỉ dùng INNER JOIN và đếm tổng số dòng', 'Chỉ kiểm tra COUNT(*) của de_thi_cau_hoi', 'Dùng CROSS JOIN giữa de_thi và chu_de', 'A', 0.50, 'FULL OUTER JOIN phát hiện được cả trường hợp thiếu ô ma trận lẫn trường hợp dư câu ngoài ma trận.', 'san_sang'),
(3, 'kho', '[CD03-K06] Trong PostgreSQL, nếu dùng một CTE gọi `ORDER BY random()` cho từng ô và tham chiếu CTE đó hai lần trong cùng câu lệnh, điều gì có thể xảy ra nếu CTE không được materialize?',
 'Kết quả luôn trả về thứ tự theo khóa chính', 'Bộ tối ưu có thể gộp (inline) CTE khiến hàm random() được đánh giá lại ở mỗi nhánh', 'PostgreSQL luôn từ chối chạy CTE có random()', 'random() chỉ chạy 1 lần mỗi ngày', 'B', 0.50, 'Từ PostgreSQL 12+, CTE không đệ quy mặc định có thể bị inline trừ khi dùng AS MATERIALIZED.', 'san_sang'),
(3, 'kho', '[CD03-K07] Toán tử `GROUPING SETS ((lop_hoc, muc_do), (lop_hoc), ())` trong một câu truy vấn SELECT có tác dụng gì?',
 'Chỉ giữ lại dòng tổng cuối cùng', 'Tự động tạo 3 bảng mới', 'Tính nhiều cấp độ tổng hợp (chi tiết, tổng theo lớp, tổng toàn bộ) chỉ trong một lần quét truy vấn', 'Xóa các nhóm bị trùng lặp', 'C', 0.50, 'GROUPING SETS (cùng ROLLUP, CUBE) thay thế hiệu quả cho nhiều câu UNION ALL.', 'san_sang'),
(3, 'kho', '[CD03-K08] Trong PostgreSQL, khi nào một VIEW đơn giản có thể thực hiện INSERT/UPDATE/DELETE trực tiếp (Updatable View)?',
 'Mọi View bất kỳ đều INSERT trực tiếp được', 'Chỉ khi View là Materialized View', 'Chỉ khi có ít nhất 2 phép JOIN', 'Khi FROM chỉ có đúng 1 bảng hoặc updatable view, không có GROUP BY, HAVING, DISTINCT, LIMIT, Window Function hay hàm tổng hợp', 'D', 0.50, 'View vi phạm tính ánh xạ 1-1 với dòng bảng gốc cần INSTEAD OF Trigger mới sửa được.', 'san_sang'),
(3, 'kho', '[CD03-K09] Hàm `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY tong_diem)` trong PostgreSQL tính giá trị thống kê nào?',
 'Trung vị (Median) nội suy liên tục của phân phối điểm', 'Điểm trung bình cộng', 'Điểm xuất hiện nhiều nhất (Mode)', 'Độ lệch chuẩn mẫu', 'A', 0.50, 'Ordered-set aggregate PERCENTILE_CONT(0.5) trả về trung vị chính xác của tập điểm.', 'san_sang'),
(3, 'kho', '[CD03-K10] Để chống lỗi chia cho 0 khi tính tỷ lệ phần trăm đúng của câu hỏi `so_dung * 100.0 / tong_luot`, biểu thức phòng thủ ngắn gọn nhất trong PostgreSQL là gì?',
 'ABS(tong_luot)', 'ROUND(so_dung * 100.0 / NULLIF(tong_luot, 0), 2)', 'ROUND(so_dung * 100.0 / COALESCE(tong_luot, 0), 2)', 'so_dung * 100 / tong_luot', 'B', 0.50, 'NULLIF(tong_luot, 0) biến 0 thành NULL để phép chia trả về NULL an toàn thay vì lỗi division by zero.', 'san_sang'),

-- ---------- CHỦ ĐỀ 4: Lập trình PL/pgSQL, Hàm và Thủ tục (30 câu san_sang) ----------
-- CD04 - de (10 câu)
(4, 'de', '[CD04-D01] Trong PostgreSQL, sự khác biệt cơ bản khi gọi PROCEDURE so với FUNCTION là gì?',
 'PROCEDURE bắt buộc phải có RETURN TABLE', 'FUNCTION chỉ dùng được trong psql', 'PROCEDURE được gọi bằng lệnh CALL và không trả về giá trị trực tiếp qua SELECT như FUNCTION (trừ tham số OUT/INOUT)', 'FUNCTION không thể nhận tham số đầu vào', 'C', 0.50, 'Từ PostgreSQL 11+, PROCEDURE tách biệt với FUNCTION và được triệu gọi bằng CALL.', 'san_sang'),
(4, 'de', '[CD04-D02] Khối lệnh cơ bản của một hàm PL/pgSQL gồm những phần chính nào?',
 'SELECT ... FROM ... WHERE', 'CREATE ... DROP ... ALTER', 'INPUT ... OUTPUT ... STOP', 'DECLARE (tùy chọn), BEGIN ... END, và EXCEPTION (tùy chọn)', 'D', 0.50, 'Cấu trúc khối chuẩn PL/pgSQL gồm phần khai báo biến, thân thực thi và xử lý ngoại lệ.', 'san_sang'),
(4, 'de', '[CD04-D03] Lệnh nào trong PL/pgSQL dùng để phát sinh ngoại lệ (báo lỗi nghiệp vụ) kèm thông báo tùy chỉnh?',
 'RAISE EXCEPTION', 'THROW ERROR', 'PRINT FAIL', 'EXIT LOOP', 'A', 0.50, 'RAISE EXCEPTION ném lỗi mức EXCEPTION và rollback câu lệnh hiện tại nếu không được bắt.', 'san_sang'),
(4, 'de', '[CD04-D04] Trong PL/pgSQL, toán tử gán giá trị cho một biến là gì?',
 '<<', ':= (hoặc =)', '==', '->', 'B', 0.50, 'Khuyến nghị dùng := để gán biến trong PL/pgSQL nhằm phân biệt rõ với phép so sánh = trong SQL.', 'san_sang'),
(4, 'de', '[CD04-D05] Khai báo biến dạng `v_diem cau_hoi.diem_mac_dinh%TYPE;` trong PL/pgSQL có lợi ích gì?',
 'Tạo thêm một cột mới trong bảng cau_hoi', 'Xóa dữ liệu cột diem_mac_dinh', 'Tự động lấy đúng kiểu dữ liệu hiện tại của cột diem_mac_dinh trong bảng cau_hoi', 'Ép kiểu thành chuỗi TEXT', 'C', 0.50, '%TYPE giúp mã PL/pgSQL tự thích nghi khi kiểu dữ liệu cột bảng thay đổi.', 'san_sang'),
(4, 'de', '[CD04-D06] Để trả về nhiều dòng dữ liệu dạng bảng từ một FUNCTION trong PostgreSQL, ta dùng mệnh đề khai báo nào?',
 'RETURNS VOID', 'RETURNS TRIGGER', 'RETURNS BOOLEAN', 'RETURNS TABLE (...)', 'D', 0.50, 'RETURNS TABLE(...) hoặc RETURNS SETOF cho phép dùng hàm như một nguồn bảng trong FROM.', 'san_sang'),
(4, 'de', '[CD04-D07] Một hàm phân loại xếp loại điểm (`>=8.5` Giỏi, `>=7.0` Khá...) chỉ phụ thuộc vào tham số điểm đầu vào, không đọc bảng nào thì nên gắn đặc tả độ biến động nào?',
 'IMMUTABLE', 'VOLATILE', 'STABLE', 'RESTRICTED', 'A', 0.50, 'Hàm thuần toán học/logic chỉ phụ thuộc đầu vào phải đánh dấu IMMUTABLE để tối ưu hiệu năng.', 'san_sang'),
(4, 'de', '[CD04-D08] Trong PL/pgSQL, câu lệnh `SELECT tong_diem INTO v_diem FROM bai_lam WHERE bai_lam_id = p_id;` dùng để làm gì?',
 'In ra màn hình v_diem', 'Gán giá trị cột truy vấn được vào biến v_diem', 'Tạo một bảng mới tên v_diem', 'Xóa dòng có bai_lam_id = p_id', 'B', 0.50, 'SELECT ... INTO lưu kết quả một dòng vào biến cục bộ PL/pgSQL.', 'san_sang'),
(4, 'de', '[CD04-D09] Từ khóa `RETURNS VOID` trên một hàm (hoặc dùng PROCEDURE) có ý nghĩa gì?',
 'Hàm trả về số nguyên 0', 'Hàm không được phép chứa lệnh INSERT', 'Hàm thực hiện tác vụ và không trả về giá trị dữ liệu cụ thể', 'Hàm trả về bảng rỗng', 'C', 0.50, 'RETURNS VOID thường dùng cho hàm thao tác không cần giá trị trả về.', 'san_sang'),
(4, 'de', '[CD04-D10] Để gỡ bỏ một hàm đã tồn tại mà không gây lỗi nếu chưa có hàm đó, cú pháp chuẩn là gì?',
 'DELETE FUNCTION ten_ham;', 'REMOVE FUNCTION ten_ham;', 'TRUNCATE FUNCTION ten_ham;', 'DROP FUNCTION IF EXISTS ten_ham(kieu_tham_so);', 'D', 0.50, 'PostgreSQL hỗ trợ nạp chồng hàm nên DROP FUNCTION cần kèm chữ ký kiểu tham số.', 'san_sang'),

-- CD04 - trung_binh (10 câu)
(4, 'trung_binh', '[CD04-TB01] Sự khác biệt giữa đặc tả STABLE và VOLATILE của một FUNCTION trong PostgreSQL là gì?',
 'STABLE không sửa CSDL và trả về cùng kết quả trong một câu lệnh đơn; VOLATILE có thể sửa CSDL hoặc thay đổi kết quả giữa các lần gọi (như random(), INSERT)', 'STABLE cho phép INSERT/UPDATE thoải mái', 'VOLATILE cấm đọc bất kỳ bảng nào', 'IMMUTABLE là tên khác của VOLATILE', 'A', 0.50, 'Hàm sinh đề ngẫu nhiên dùng random() và INSERT bắt buộc phải là VOLATILE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB02] Nếu đánh dấu sai một hàm có lệnh INSERT hoặc random() là IMMUTABLE, điều gì nguy hiểm sẽ xảy ra?',
 'CSDL tự động xóa bảng nguồn', 'PostgreSQL có thể tính trước (constant-fold) hoặc cache kết quả sai, hoặc báo lỗi không cho phép sửa dữ liệu trong ngữ cảnh chỉ đọc', 'Hàm chạy nhanh gấp 100 lần mà không có rủi ro', 'Hàm tự động chuyển thành PROCEDURE', 'B', 0.50, 'Khai báo sai volatility làm bộ lập kế hoạch truy vấn tối ưu sai ngữ nghĩa.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB03] Trong PL/pgSQL, biến trạng thái đặc biệt `FOUND` có giá trị TRUE khi nào?',
 'Khi bảng bị khóa hoàn toàn', 'Khi có lỗi chia cho 0', 'Ngay sau một lệnh SELECT INTO, UPDATE, DELETE, FETCH trả về hoặc tác động ít nhất 1 dòng', 'Khi hàm biên dịch thành công', 'C', 0.50, 'Kiểm tra `IF NOT FOUND THEN ...` rất phổ biến sau SELECT INTO hoặc UPDATE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB04] Khi viết `SELECT ... INTO STRICT v_row FROM ...`, điều gì xảy ra nếu truy vấn trả về 0 dòng hoặc nhiều hơn 1 dòng?',
 'Biến v_row tự động nhận dòng đầu tiên', 'Không có lỗi gì, hàm bỏ qua lệnh này', 'Hàm tự động trả về NULL', 'PL/pgSQL ném ngoại lệ NO_DATA_FOUND hoặc TOO_MANY_ROWS ngay lập tức', 'D', 0.50, 'INTO STRICT giúp phát hiện sớm lỗi dữ liệu thiếu hoặc trùng bất thường.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB05] Lệnh `RETURN NEXT` bên trong một hàm `RETURNS TABLE` dùng để làm gì?',
 'Đẩy thêm một dòng vào tập kết quả tích lũy của hàm rồi tiếp tục vòng lặp', 'Thoát ngay lập tức khỏi hàm', 'Quay lại đầu khối BEGIN', 'Xóa dòng vừa chèn khỏi bảng', 'A', 0.50, 'RETURN NEXT (hoặc RETURN QUERY) xây dựng tập kết quả dạng bảng từng bước.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB06] Lợi thế quan trọng của PROCEDURE so với FUNCTION khi xử lý lô dữ liệu lớn là gì?',
 'PROCEDURE tự động vô hiệu hóa toàn bộ Trigger', 'PROCEDURE (khi không nằm trong giao tác cha bắt buộc) có thể gọi COMMIT và ROLLBACK bên trong thân thủ tục', 'PROCEDURE không cần kiểm tra khóa ngoại', 'PROCEDURE luôn chạy không cần quyền EXECUTE', 'B', 0.50, 'Transaction control (COMMIT/ROLLBACK) trong PL/pgSQL chỉ được hỗ trợ ở PROCEDURE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB07] Trong khối xử lý ngoại lệ `EXCEPTION WHEN unique_violation THEN ...`, hành vi ngầm định của PostgreSQL trước khi chạy nhánh xử lý là gì?',
 'Rollback toàn bộ các phiên kết nối khác', 'Tắt toàn bộ ràng buộc UNIQUE của bảng', 'Tự động rollback các thay đổi đã thực hiện bên trong khối BEGIN ... EXCEPTION đó (như một savepoint ngầm)', 'Giữ nguyên mọi dòng đã chèn trước lỗi', 'C', 0.50, 'Mỗi khối có EXCEPTION tạo một subtransaction ẩn để bảo toàn tính nhất quán khi bắt lỗi.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB08] Khi sinh đề thi ngẫu nhiên theo ma trận trong PL/pgSQL, tại sao cần kiểm tra `COUNT(*) >= r.so_cau_hoi` cho từng ô (chủ đề, mức độ) trước khi hoặc trong khi chèn câu hỏi?',
 'Để tự động xóa ma trận đề', 'Để giảm số điểm tối đa về 0', 'Vì PostgreSQL không cho phép vòng lặp FOR', 'Để phát hiện sớm tình trạng ngân hàng thiếu câu hỏi ''san_sang'' và ném thông báo lỗi rõ ràng thay vì tạo đề thi thiếu câu', 'D', 0.50, 'Xác thực đủ câu hỏi cho mọi ô ma trận giúp đề thi sinh ra luôn hợp lệ và đủ cấu trúc.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB09] Trong hàm PL/pgSQL, sự khác biệt giữa `RAISE NOTICE` và `RAISE EXCEPTION` là gì?',
 'RAISE NOTICE chỉ ghi thông báo cho client và tiếp tục chạy; RAISE EXCEPTION ngắt thực thi và gây rollback', 'Cả hai đều hủy giao tác', 'RAISE NOTICE chỉ dùng trong VIEW', 'RAISE EXCEPTION chỉ in cảnh báo nhẹ', 'A', 0.50, 'RAISE NOTICE hữu ích để debug hoặc ghi nhận thông tin tiến trình.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB10] Để lấy ID vừa được sinh ra từ cột IDENTITY khi chèn một dòng mới vào bảng `de_thi` trong PL/pgSQL, cách chính xác và an toàn đồng thời nhất là gì?',
 'Đợi 1 giây rồi đọc dòng cuối', 'INSERT INTO de_thi (...) VALUES (...) RETURNING de_thi_id INTO v_de_thi_id;', 'SELECT MAX(de_thi_id) INTO v_de_thi_id FROM de_thi;', 'SELECT COUNT(*) FROM de_thi;', 'B', 0.50, 'Mệnh đề RETURNING an toàn tuyệt đối trước các giao tác đồng thời (concurrency-safe).', 'san_sang'),

-- CD04 - kho (10 câu)
(4, 'kho', '[CD04-K01] Trong hàm `RETURNS TABLE (de_thi_id INT, ...)` nếu tên cột đầu ra trùng với tên cột của bảng trong câu SQL bên trong hàm, rủi ro gì xảy ra nếu không đặt bí danh bảng (alias)?',
 'Hàm chạy nhanh hơn nhưng trả về 0', 'Không có rủi ro gì', 'Lỗi `column reference "..." is ambiguous` vì PL/pgSQL coi tên cột đầu ra như một biến cục bộ', 'PostgreSQL tự ưu tiên cột bảng hơn', 'C', 0.50, 'Luôn đặt alias bảng (ví dụ `dt.de_thi_id`) hoặc đặt tiền tố `p_` / `out_` cho biến/tham số.', 'san_sang'),
(4, 'kho', '[CD04-K02] Khi viết hàm chấm điểm bài thi `fn_cham_diem_bai_lam(p_bai_lam_id INT)`, nếu sinh viên bỏ trống một số câu trong đề (không có dòng hoặc `dap_an_chon IS NULL`), logic chấm điểm đúng phải đảm bảo điều gì?',
 'Cho điểm tuyệt đối các câu bỏ trống', 'Hủy toàn bộ đề thi gốc', 'Không cập nhật `tong_diem` của `bai_lam`', 'Câu chưa trả lời vẫn tính là sai (0 điểm, `dung_sai = FALSE`) và tổng điểm chỉ tính trên các câu đúng theo `de_thi_cau_hoi.diem_cau`', 'D', 0.50, 'Chấm điểm theo `de_thi_cau_hoi` LEFT JOIN `chi_tiet_bai_lam` đảm bảo không sót câu và không cộng nhầm điểm.', 'san_sang'),
(4, 'kho', '[CD04-K03] Trong một FUNCTION khai báo `SECURITY DEFINER`, cần lưu ý thiết lập bảo mật quan trọng nào trong PostgreSQL?',
 'Gắn `SET search_path = pg_catalog, public` để tránh tấn công chiếm quyền qua search_path (object shadowing)', 'Tắt toàn bộ khóa ngoại của bảng', 'Luôn dùng `VOLATILE` cho mọi hàm', 'Không bao giờ kiểm tra quyền tham số', 'A', 0.50, 'SECURITY DEFINER chạy dưới quyền người tạo hàm nên cố định search_path là thực hành bắt buộc.', 'san_sang'),
(4, 'kho', '[CD04-K04] Khi sử dụng `GET DIAGNOSTICS v_rows = ROW_COUNT;` ngay sau lệnh `UPDATE chi_tiet_bai_lam ...`, biến `v_rows` chứa giá trị gì?',
 'Mã lỗi SQLSTATE', 'Số dòng thực tế đã bị tác động bởi câu lệnh SQL vừa chạy trước đó', 'Tổng số dòng toàn bộ CSDL', 'Số cột của bảng', 'B', 0.50, 'GET DIAGNOSTICS ROW_COUNT giúp kiểm tra chính xác số bản ghi đã cập nhật/xóa.', 'san_sang'),
(4, 'kho', '[CD04-K05] Trong PL/pgSQL, khi một hàm `STABLE` được gọi trong `WHERE` của một truy vấn lớn, vì sao PostgreSQL có thể sử dụng Index Scan thay vì đánh giá lại hàm cho từng dòng như hàm `VOLATILE`?',
 'Vì VOLATILE luôn trả về NULL', 'Vì STABLE chạy bên ngoài máy chủ PostgreSQL', 'Vì STABLE đảm bảo kết quả hàm không đổi trong suốt một câu lệnh nên bộ lập kế hoạch có thể tính giá trị hàm để so sánh với chỉ mục', 'Vì STABLE tự động xóa chỉ mục cũ', 'C', 0.50, 'Đây là lý do phân loại đúng IMMUTABLE/STABLE/VOLATILE quyết định lớn đến kế hoạch thực thi.', 'san_sang'),
(4, 'kho', '[CD04-K06] Khi viết hàm sinh đề ngẫu nhiên `fn_sinh_de_thi_theo_ma_tran`, nếu hai phiên giao tác cùng sinh đề đồng thời với mã đề tự động dựa trên `COUNT(*) + 1`, lỗi gì dễ xảy ra và cách phòng tránh chuẩn là gì?',
 'Không bao giờ có lỗi đồng thời', 'PostgreSQL tự đổi tên bảng', 'Dùng `SLEEP(5)` để tránh trùng', 'Race condition gây trùng `ma_de` (`unique_violation`); nên dùng SEQUENCE riêng hoặc mã kết hợp timestamp/sequence/UUID', 'D', 0.50, 'Sequence trong PostgreSQL cấp phát số duy nhất an toàn cho đồng thời (lock-free atomic nextval).', 'san_sang'),
(4, 'kho', '[CD04-K07] Sự khác nhau giữa lệnh `PERFORM fn_abc();` và `SELECT fn_abc();` bên trong thân PL/pgSQL là gì?',
 'PERFORM thực thi câu lệnh/hàm và bỏ qua kết quả trả về; SELECT đơn thuần không có INTO sẽ báo lỗi trong PL/pgSQL', 'PERFORM chỉ dùng cho PROCEDURE', 'SELECT không cần INTO trong PL/pgSQL', 'PERFORM tự động COMMIT giao tác', 'A', 0.50, 'Trong PL/pgSQL, gọi hàm trả giá trị mà không gán biến phải dùng PERFORM.', 'san_sang'),
(4, 'kho', '[CD04-K08] Trong hàm trả về JSON/bảng hoặc tổng hợp kết quả, khi nào nên dùng `RETURN QUERY` thay cho vòng lặp `FOR ... LOOP ... RETURN NEXT`?',
 'RETURN QUERY chỉ dùng trong Trigger', 'Khi kết quả có thể lấy trực tiếp bằng một câu SQL tập hợp, giúp mã ngắn gọn và tận dụng tối đa bộ tối ưu SQL', 'Khi cần chạy chậm hơn', 'Khi câu lệnh không có bảng nguồn', 'B', 0.50, 'Xử lý theo tập hợp (set-based) với RETURN QUERY luôn nhanh hơn xử lý từng dòng (RBAR).', 'san_sang'),
(4, 'kho', '[CD04-K09] Trong khối EXCEPTION của PL/pgSQL, muốn lấy thông điệp lỗi gốc và mã SQLSTATE để ghi log hoặc chẩn đoán, ta dùng cơ chế nào?',
 'RAISE INFO ERROR;', 'READ LAST EXCEPTION;', 'GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;', 'SELECT * FROM pg_error_log;', 'C', 0.50, 'GET STACKED DIAGNOSTICS đọc chi tiết ngoại lệ đang được xử lý trong khối EXCEPTION.', 'san_sang'),
(4, 'kho', '[CD04-K10] Vì sao hàm đọc dữ liệu như `fn_tinh_diem_chuan_hoa(p_diem, p_diem_toi_da)` nên tách riêng thành hàm `IMMUTABLE`, còn `fn_cham_diem_bai_lam(p_bai_lam_id)` phải là `VOLATILE`?',
 'Cả hai đều phải là IMMUTABLE', 'Cả hai đều phải là STABLE', 'Chỉ có PROCEDURE mới có đặc tả IMMUTABLE', 'Hàm quy đổi thang điểm chỉ tính toán thuần trên tham số (IMMUTABLE), còn hàm chấm điểm đọc và UPDATE bảng bài làm (VOLATILE)', 'D', 0.50, 'Tách bạch logic thuần (pure) và logic có tác dụng phụ (side-effect) là thiết kế chuẩn.', 'san_sang'),

-- ---------- CHỦ ĐỀ 5: Trigger, Ràng buộc và Toàn vẹn dữ liệu (30 câu san_sang) ----------
-- CD05 - de (10 câu)
(5, 'de', '[CD05-D01] Trong PostgreSQL, trước khi tạo một Trigger trên bảng bằng `CREATE TRIGGER`, ta bắt buộc phải tạo đối tượng nào trước?',
 'Một Trigger Function trả về kiểu TRIGGER', 'Một Materialized View', 'Một bảng tạm', 'Một thủ tục PROCEDURE', 'A', 0.50, 'PostgreSQL tách biệt hàm trigger (RETURNS TRIGGER) và câu lệnh gắn trigger vào bảng.', 'san_sang'),
(5, 'de', '[CD05-D02] Biến bản ghi `NEW` trong một Trigger cấp dòng (`FOR EACH ROW`) có sẵn ở những sự kiện nào?',
 'Chỉ SELECT', 'INSERT và UPDATE', 'Chỉ DELETE', 'Chỉ TRUNCATE', 'B', 0.50, 'NEW đại diện cho dữ liệu dòng mới khi INSERT hoặc UPDATE; giá trị là NULL khi DELETE.', 'san_sang'),
(5, 'de', '[CD05-D03] Biến bản ghi `OLD` trong Trigger `FOR EACH ROW` chứa dữ liệu dòng trước khi thay đổi ở những sự kiện nào?',
 'Chỉ CREATE TABLE', 'Chỉ SELECT', 'UPDATE và DELETE', 'Chỉ INSERT', 'C', 0.50, 'OLD lưu bản ghi cũ trước khi bị UPDATE hoặc DELETE.', 'san_sang'),
(5, 'de', '[CD05-D04] Nếu muốn tự động chuẩn hóa giá trị hoặc gán `ngay_cap_nhat = NOW()` vào bản ghi sắp lưu, nên dùng loại Trigger thời điểm nào?',
 'AFTER DELETE ... FOR EACH STATEMENT', 'INSTEAD OF TRUNCATE', 'AFTER SELECT', 'BEFORE INSERT OR UPDATE ... FOR EACH ROW', 'D', 0.50, 'BEFORE ROW trigger cho phép chỉnh sửa các trường của NEW trước khi ghi xuống bảng.', 'san_sang'),
(5, 'de', '[CD05-D05] Khi một Trigger `BEFORE INSERT` trả về `NULL` (RETURN NULL;), điều gì xảy ra với dòng dữ liệu đang chèn?',
 'Thao tác INSERT dòng đó bị bỏ qua âm thầm (không chèn dòng và không chạy AFTER trigger cho dòng đó)', 'Toàn bộ CSDL bị xóa', 'Hệ thống chèn toàn giá trị NULL vào mọi cột', 'Tự động chuyển thành UPDATE', 'A', 0.50, 'RETURN NULL trong BEFORE ROW trigger hủy bỏ thao tác trên riêng dòng hiện tại.', 'san_sang'),
(5, 'de', '[CD05-D06] Biến ngữ cảnh `TG_OP` bên trong Trigger Function cho biết thông tin gì?',
 'Địa chỉ IP máy khách', 'Tên thao tác kích hoạt trigger: ''INSERT'', ''UPDATE'', ''DELETE'' hoặc ''TRUNCATE''', 'Tên người dùng đăng nhập', 'Tổng số cột của bảng', 'B', 0.50, 'TG_OP giúp viết một hàm trigger dùng chung xử lý nhiều sự kiện khác nhau.', 'san_sang'),
(5, 'de', '[CD05-D07] Trigger loại `INSTEAD OF` trong PostgreSQL được phép gắn trên đối tượng nào?',
 'Sequence', 'Kiểu ENUM', 'VIEW (khung nhìn)', 'Chỉ mục B-tree', 'C', 0.50, 'INSTEAD OF trigger hỗ trợ thực hiện INSERT/UPDATE/DELETE trên View phức tạp.', 'san_sang'),
(5, 'de', '[CD05-D08] Khác biệt giữa `FOR EACH ROW` và `FOR EACH STATEMENT` là gì?',
 'FOR EACH STATEMENT chạy nhanh hơn và có sẵn NEW/OLD từng dòng', 'FOR EACH ROW chỉ chạy khi bảng rỗng', 'Hai tùy chọn giống hệt nhau', 'FOR EACH ROW chạy 1 lần cho mỗi dòng bị tác động; FOR EACH STATEMENT chạy đúng 1 lần cho cả câu lệnh', 'D', 0.50, 'Statement-level trigger không truy cập trực tiếp NEW/OLD từng dòng (trừ transition tables).', 'san_sang'),
(5, 'de', '[CD05-D09] Nếu một Trigger dùng `RAISE EXCEPTION` khi phát hiện vi phạm quy tắc nghiệp vụ, tác dụng lên giao tác là gì?',
 'Ngăn chặn thao tác vi phạm và rollback câu lệnh hiện tại', 'Chỉ ghi log cảnh báo và vẫn lưu dữ liệu sai', 'Vô hiệu hóa tất cả các trigger khác', 'Tự động sửa dữ liệu rồi lưu', 'A', 0.50, 'Ngoại lệ trong trigger đảm bảo dữ liệu không hợp lệ không bao giờ lọt vào bảng.', 'san_sang'),
(5, 'de', '[CD05-D10] Trong PostgreSQL, trigger loại `AFTER` có thể sửa đổi trực tiếp giá trị của `NEW` để thay đổi dữ liệu vừa ghi vào chính bảng đó không?',
 'Có nếu dùng từ khóa RETURNING', 'Không, mọi thay đổi trên NEW trong AFTER trigger đều bị bỏ qua vì dòng đã được ghi xong', 'Có, thay đổi trực tiếp không cần lệnh UPDATE', 'Chỉ sửa được nếu bảng không có khóa chính', 'B', 0.50, 'Muốn sửa cột của NEW trước khi ghi phải dùng BEFORE trigger.', 'san_sang'),

-- CD05 - trung_binh (10 câu)
(5, 'trung_binh', '[CD05-TB01] Vì sao cần Trigger kiểm tra `chi_tiet_bai_lam.cau_hoi_id` phải thuộc `de_thi_cau_hoi` của đúng đề thi trong `bai_lam`?',
 'Vì PostgreSQL không hỗ trợ khóa ngoại trên INT', 'Để cho phép sinh viên trả lời câu hỏi của đề khác', 'Vì khóa ngoại thông thường trên `(bai_lam_id, cau_hoi_id)` không kiểm tra chéo được câu hỏi đó có nằm trong đề thi sinh viên đang làm hay không', 'Vì bảng chi_tiet_bai_lam không có khóa chính', 'C', 0.50, 'Đây là ràng buộc toàn vẹn liên bảng (cross-table integrity) mà FK đơn thuần chưa phủ hết.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB02] Nếu sinh viên cố tình UPDATE hoặc INSERT đáp án vào `chi_tiet_bai_lam` khi `bai_lam.trang_thai` đã là ''da_nop'' hoặc ''da_cham'', Trigger nên xử lý thế nào?',
 'Tự động đổi trạng thái bài làm về dang_lam', 'Xóa sạch toàn bộ đáp án cũ', 'Cho phép sửa tự do không giới hạn', 'Kiểm tra trạng thái bài làm cha và `RAISE EXCEPTION` từ chối mọi chỉnh sửa bài đã nộp/đã chấm', 'D', 0.50, 'Khóa bài làm sau khi nộp là quy tắc cốt lõi chống gian lận.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB03] Khi cài đặt Trigger trên bảng `chi_tiet_bai_lam` tự động cập nhật `bai_lam.tong_diem`, nếu sau đó một hàm/thủ tục chấm điểm cũng cập nhật `chi_tiet_bai_lam` hàng loạt, cần chú ý điều gì?',
 'Tránh vòng lặp đệ quy vô tận giữa Trigger hai bảng và đảm bảo kết quả tổng hợp nhất quán khi INSERT/UPDATE/DELETE', 'Trigger tự động tắt sau 5 lần chạy', 'Không thể cập nhật bảng khác từ Trigger', 'Phải xóa hết khóa ngoại trước khi chạy Trigger', 'A', 0.50, 'Luôn kiểm tra điều kiện thay đổi hoặc giới hạn phạm vi cột kích hoạt (UPDATE OF ...).', 'san_sang'),
(5, 'trung_binh', '[CD05-TB04] Cú pháp `CREATE TRIGGER trg_abc BEFORE UPDATE OF dap_an_dung, muc_do ON cau_hoi ...` có ưu điểm gì?',
 'Biến Trigger thành kiểu STATEMENT', 'Chỉ kích hoạt Trigger khi cột `dap_an_dung` hoặc `muc_do` được liệt kê trong lệnh UPDATE, giảm chi phí thừa', 'Cấm cập nhật mọi cột còn lại', 'Tự động tạo bản sao bảng cau_hoi', 'B', 0.50, 'UPDATE OF <columns> giúp tránh kích hoạt trigger không cần thiết khi sửa các cột khác.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB05] Trong bảng `de_thi_cau_hoi`, quy tắc "không cho phép sửa hoặc xóa câu hỏi của một đề thi đã có sinh viên làm bài (`bai_lam`)" nên cài đặt ở đâu?',
 'Đặt `ON DELETE CASCADE` ở `bai_lam`', 'Không thể kiểm tra được trong PostgreSQL', 'Trigger BEFORE UPDATE OR DELETE trên `de_thi_cau_hoi` kiểm tra sự tồn tại của `bai_lam` gắn với `OLD.de_thi_id`', 'Ràng buộc CHECK trên bảng `de_thi_cau_hoi`', 'C', 0.50, 'CHECK không truy vấn được bảng khác nên Trigger là cơ chế đúng cho quy tắc liên bảng này.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB06] Khi có nhiều Trigger cùng loại `BEFORE INSERT` gắn trên một bảng trong PostgreSQL, thứ tự thực thi giữa chúng được quyết định như thế nào?',
 'Theo thứ tự ngẫu nhiên', 'Trigger nào viết nhiều dòng hơn chạy trước', 'Chạy song song cùng lúc', 'Theo thứ tự bảng chữ cái (alphabetical order) của tên Trigger', 'D', 0.50, 'PostgreSQL sắp xếp và chạy các trigger cùng cấp theo tên từ A-Z.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB07] Mệnh đề `WHEN (OLD.trang_thai IS DISTINCT FROM NEW.trang_thai)` trong `CREATE TRIGGER` dùng để làm gì?',
 'Chỉ gọi hàm Trigger khi giá trị cột `trang_thai` thực sự thay đổi (kể cả thay đổi từ/sang NULL)', 'Chặn mọi lệnh UPDATE lên bảng', 'Đổi kiểu dữ liệu của cột trang_thai', 'Ghi đè giá trị NEW bằng OLD', 'A', 0.50, 'Mệnh đề WHEN lọc điều kiện trước khi gọi Trigger Function, rất tối ưu và an toàn với NULL.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB08] Khi xóa một dòng trong `BEFORE DELETE` Trigger, biến nào được trả về để cho phép thao tác xóa tiếp tục bình thường?',
 'RETURN FALSE;', 'RETURN OLD;', 'RETURN NEW;', 'RETURN NULL;', 'B', 0.50, 'Với DELETE trigger, NEW là NULL nên phải RETURN OLD để cho phép tiếp tục xóa.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB09] Để kiểm tra xem câu hỏi được thêm vào `de_thi_cau_hoi` có đang ở trạng thái ''san_sang'' hay không và thuộc chủ đề/mức độ có trong ma trận của đề hay không, thời điểm trigger phù hợp là gì?',
 'BEFORE DELETE ON chu_de', 'AFTER INSERT ON sinh_vien', 'BEFORE INSERT OR UPDATE ON de_thi_cau_hoi FOR EACH ROW', 'AFTER TRUNCATE ON de_thi', 'C', 0.50, 'Kiểm tra ngay BEFORE INSERT/UPDATE giúp chặn dữ liệu sai trước khi ghi vào bảng.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB10] Trong PostgreSQL, bảng chuyển tiếp (Transition Tables: `REFERENCING NEW TABLE AS ...`) dùng được với loại Trigger nào?',
 'Chỉ BEFORE Trigger không có điều kiện', 'Chỉ trên Materialized View', 'Chỉ trên câu lệnh SELECT', 'AFTER Trigger cấp câu lệnh (`FOR EACH STATEMENT`) hoặc cấp dòng không có WHEN phức tạp tùy cấu hình', 'D', 0.50, 'Transition tables cho phép AFTER STATEMENT trigger đọc toàn bộ tập dòng vừa thay đổi một lần.', 'san_sang'),

-- CD05 - kho (10 câu)
(5, 'kho', '[CD05-K01] Tại sao một Trigger kiểm tra tổng số câu của `chi_tiet_ma_tran` phải bằng `ma_tran_de.tong_so_cau` bằng `AFTER INSERT` đơn lẻ trên từng dòng lại dễ gây lỗi khi chèn lần lượt 15 ô chi tiết?',
 'Vì sau dòng đầu tiên tổng mới bằng 2 < 20 nên Trigger thường sẽ báo lỗi ngay trước khi kịp chèn các ô tiếp theo', 'Vì AFTER INSERT không nhìn thấy dòng vừa chèn', 'Vì SUM() bị cấm trong Trigger', 'Vì ma_tran_de không có cột tong_so_cau', 'A', 0.50, 'Quy tắc tổng hợp nhiều dòng cần `CREATE CONSTRAINT TRIGGER ... DEFERRABLE INITIALLY DEFERRED` để kiểm tra tại thời điểm COMMIT.', 'san_sang'),
(5, 'kho', '[CD05-K02] `CONSTRAINT TRIGGER` với tùy chọn `DEFERRABLE INITIALLY DEFERRED` trong PostgreSQL giải quyết bài toán nào?',
 'Chạy trigger bên ngoài giao tác', 'Hoãn kiểm tra ràng buộc liên bảng/tổng hợp cho đến khi kết thúc giao tác (COMMIT), cho phép nhiều lệnh DML hoàn thiện bộ dữ liệu trước khi kiểm tra', 'Tắt vĩnh viễn toàn bộ trigger trên bảng', 'Cho phép lưu dữ liệu sai qua nhiều giao tác', 'B', 0.50, 'Constraint trigger là tính năng mạnh của PostgreSQL cho các ràng buộc đa dòng như khớp tổng ma trận.', 'san_sang'),
(5, 'kho', '[CD05-K03] Nếu một Trigger trên bảng `chi_tiet_bai_lam` thực hiện `SELECT ... FROM bai_lam WHERE bai_lam_id = NEW.bai_lam_id FOR UPDATE`, mục đích là gì?',
 'Cho phép đọc bẩn (dirty read)', 'Tắt chỉ mục của bảng bai_lam', 'Khóa dòng `bai_lam` cha để tuần tự hóa các cập nhật đồng thời, tránh mất dữ liệu (lost update) khi tính tổng điểm hoặc kiểm tra trạng thái', 'Xóa dòng bai_lam cha ngay lập tức', 'C', 0.50, 'Khóa dòng cha bằng FOR UPDATE tránh race condition giữa thao tác nộp bài và lưu câu trả lời.', 'san_sang'),
(5, 'kho', '[CD05-K04] Khi viết Trigger ghi nhật ký kiểm toán (Audit Log) cho mọi thay đổi trên `cau_hoi(dap_an_dung)`, vì sao nên dùng `AFTER INSERT OR UPDATE OR DELETE` thay vì `BEFORE`?',
 'Vì BEFORE trigger không đọc được NEW', 'Vì AFTER trigger chạy ngoài giao tác', 'Vì BEFORE không có biến TG_OP', 'Vì AFTER chỉ ghi log khi thao tác và tất cả ràng buộc/BEFORE trigger khác đã chắc chắn thành công (tránh ghi log giả cho dòng bị hủy bởi trigger BEFORE khác)', 'D', 0.50, 'Audit log chuẩn luôn dùng AFTER trigger để phản ánh đúng trạng thái dữ liệu đã qua kiểm duyệt.', 'san_sang'),
(5, 'kho', '[CD05-K05] Trong PostgreSQL, nếu bạn cập nhật một cột bằng `UPDATE` bên trong một `AFTER UPDATE` Trigger trên chính bảng đó mà không có điều kiện dừng, chuyện gì xảy ra?',
 'Trigger tự gọi lại chính nó đệ quy đến khi tràn ngăn xếp (stack depth limit exceeded) và rollback', 'PostgreSQL tự bỏ qua lần thứ 2', 'Cập nhật tự động chuyển sang bảng khác', 'Chỉ chạy tối đa 2 lần rồi thành công', 'A', 0.50, 'Cần điều kiện `WHEN` hoặc kiểm tra `pg_trigger_depth() = 1` để chống đệ quy trigger.', 'san_sang'),
(5, 'kho', '[CD05-K06] Khác biệt giữa `ENABLE TRIGGER ALL` và `ENABLE REPLICA TRIGGER` trên một bảng PostgreSQL là gì?',
 'Không có chế độ REPLICA trong PostgreSQL', 'REPLICA trigger chỉ chạy khi session ở chế độ replica (thường dùng trong logical replication); mặc định session bình thường chạy ORIGIN/ALWAYS trigger', 'REPLICA trigger xóa dữ liệu bản sao', 'ALL chỉ bật trigger DELETE', 'B', 0.50, 'session_replication_role quyết định các mức kích hoạt trigger khi đồng bộ dữ liệu.', 'san_sang'),
(5, 'kho', '[CD05-K07] Biến `TG_ARGV[]` bên trong Trigger Function dùng để làm gì?',
 'Chứa mật khẩu kết nối CSDL', 'Lưu số dòng bị xóa', 'Nhận các tham số chuỗi tĩnh được truyền vào lúc khai báo `CREATE TRIGGER ... EXECUTE FUNCTION fn_trg(''arg1'')`', 'Chứa danh sách tên toàn bộ các bảng trong CSDL', 'C', 0.50, 'TG_ARGV và TG_NARGS cho phép tái sử dụng một hàm trigger tổng quát cho nhiều bảng với tham số khác nhau.', 'san_sang'),
(5, 'kho', '[CD05-K08] Trong PostgreSQL, sự kiện `TRUNCATE` có kích hoạt Trigger `BEFORE DELETE ... FOR EACH ROW` không?',
 'Có, chạy cho từng dòng giống hệt DELETE', 'Có, nhưng chỉ chạy khi bảng dưới 10 dòng', 'TRUNCATE tự động xóa định nghĩa Trigger', 'Không; TRUNCATE không quét từng dòng nên chỉ kích hoạt Trigger khai báo sự kiện `TRUNCATE` ở mức `FOR EACH STATEMENT`', 'D', 0.50, 'TRUNCATE nhanh vì giải phóng trang dữ liệu thay vì xóa từng dòng, nên không chạy ROW DELETE trigger.', 'san_sang'),
(5, 'kho', '[CD05-K09] Event Trigger (`CREATE EVENT TRIGGER`) khác với Table Trigger thông thường ở điểm nào?',
 'Event Trigger bắt các sự kiện DDL (như CREATE TABLE, ALTER TABLE, DROP TABLE) ở mức toàn CSDL thay vì DML trên một bảng cụ thể', 'Event Trigger chỉ chạy khi INSERT dữ liệu', 'Event Trigger thay thế cho khóa chính', 'Event Trigger chỉ chạy khi tắt máy chủ', 'A', 0.50, 'DDL Event Trigger giúp kiểm soát thay đổi lược đồ ở cấp độ quản trị CSDL.', 'san_sang'),
(5, 'kho', '[CD05-K10] Khi `chi_tiet_bai_lam` bị xóa theo hiệu ứng `ON DELETE CASCADE` do xóa một dòng ở `bai_lam`, các Trigger `AFTER DELETE` trên `chi_tiet_bai_lam` có được kích hoạt không?',
 'Chỉ kích hoạt trên sự kiện UPDATE', 'Có, các Trigger trên bảng con vẫn kích hoạt cho các dòng bị xóa theo CASCADE', 'Không, CASCADE bỏ qua toàn bộ Trigger', 'Chỉ kích hoạt nếu bảng con không có khóa chính', 'B', 0.50, 'Nếu Trigger con lại cố cập nhật ngược lại bảng cha đang bị xóa, cần kiểm tra để tránh xung đột hoặc vô nghĩa.', 'san_sang'),

-- ---------- CHỦ ĐỀ 6: Giao tác, Đồng thời và Sao lưu phục hồi (30 câu san_sang) ----------
-- CD06 - de (10 câu)
(6, 'de', '[CD06-D01] Trong bốn tính chất ACID của giao tác, chữ "A" (Atomicity - Tính nguyên tử) có nghĩa là gì?',
 'Mọi bảng đều không có khóa ngoại', 'Dữ liệu chỉ được lưu trong RAM', 'Giao tác hoặc thực hiện thành công toàn bộ, hoặc hủy bỏ (rollback) toàn bộ nếu có lỗi', 'Giao tác luôn chạy trong 1 mili-giây', 'C', 0.50, 'Atomicity đảm bảo không tồn tại trạng thái dở dang một nửa.', 'san_sang'),
(6, 'de', '[CD06-D02] Lệnh nào dùng để xác nhận lưu vĩnh viễn mọi thay đổi của giao tác hiện tại trong PostgreSQL?',
 'SAVE;', 'APPLY;', 'KEEP;', 'COMMIT;', 'D', 0.50, 'COMMIT kết thúc giao tác và bền vững hóa mọi thay đổi.', 'san_sang'),
(6, 'de', '[CD06-D03] Lệnh nào hủy bỏ các thay đổi chưa xác nhận trong giao tác hiện tại về trạng thái trước `BEGIN`?',
 'ROLLBACK;', 'UNDO_ALL;', 'REVERT;', 'CANCEL;', 'A', 0.50, 'ROLLBACK hoàn tác toàn bộ thay đổi chưa commit.', 'san_sang'),
(6, 'de', '[CD06-D04] Công cụ dòng lệnh chuẩn của PostgreSQL dùng để sao lưu logic một cơ sở dữ liệu là gì?',
 'psql_export', 'pg_dump', 'pg_copy', 'pg_save', 'B', 0.50, 'pg_dump trích xuất cấu trúc và dữ liệu CSDL ở mức nhất quán (snapshot).', 'san_sang'),
(6, 'de', '[CD06-D05] Công cụ nào dùng để phục hồi tệp sao lưu định dạng tùy chỉnh (`-Fc`) hoặc tar (`-Ft`) được tạo bởi `pg_dump`?',
 'pg_load', 'pg_recover', 'pg_restore', 'pg_import', 'C', 0.50, 'pg_restore phục hồi linh hoạt các bản dump định dạng custom/directory/tar.', 'san_sang'),
(6, 'de', '[CD06-D06] Mức cô lập giao tác mặc định trong PostgreSQL là gì?',
 'READ UNCOMMITTED', 'REPEATABLE READ', 'SERIALIZABLE', 'READ COMMITTED', 'D', 0.50, 'PostgreSQL mặc định sử dụng READ COMMITTED.', 'san_sang'),
(6, 'de', '[CD06-D07] Tình huống "Deadlock" (bế tắc) xảy ra khi nào?',
 'Hai hay nhiều giao tác giữ khóa tài nguyên này và chờ vô hạn khóa tài nguyên mà giao tác kia đang giữ', 'Khi ổ cứng đầy 100%', 'Khi bảng chưa có dữ liệu', 'Khi câu lệnh SELECT không có WHERE', 'A', 0.50, 'PostgreSQL tự phát hiện deadlock và hủy một giao tác để các giao tác khác tiếp tục.', 'san_sang'),
(6, 'de', '[CD06-D08] Trong `pg_dump -Fc -f backup.dump ten_db`, cờ `-Fc` có ý nghĩa gì?',
 'Xóa cơ sở dữ liệu sau khi sao lưu', 'Xuất bản sao lưu ở định dạng nhị phân tùy chỉnh (Custom format) nén sẵn và dùng được với pg_restore', 'Chỉ xuất tên các cột', 'Chỉ sao lưu bảng có tên bắt đầu bằng c', 'B', 0.50, 'Custom format (-Fc) hỗ trợ phục hồi chọn lọc và song song (-j).', 'san_sang'),
(6, 'de', '[CD06-D09] Điểm lưu tạm `SAVEPOINT sp1;` bên trong một giao tác dùng để làm gì?',
 'Tắt toàn bộ khóa của bảng', 'Sao lưu CSDL ra ổ đĩa ngoài', 'Cho phép `ROLLBACK TO SAVEPOINT sp1` để hoàn tác một phần thay đổi mà không hủy toàn bộ giao tác', 'Kết thúc giao tác ngay lập tức', 'C', 0.50, 'Savepoint hỗ trợ phục hồi cục bộ từng bước trong giao tác dài.', 'san_sang'),
(6, 'de', '[CD06-D10] Tính chất "D" (Durability - Tính bền vững) của ACID đảm bảo điều gì?',
 'Không ai có thể đọc được dữ liệu', 'Giao tác chạy mãi mãi không kết thúc', 'Bảng không bao giờ bị đầy', 'Dữ liệu đã COMMIT sẽ không bị mất ngay cả khi hệ thống mất điện hoặc gặp sự cố ngay sau đó', 'D', 0.50, 'PostgreSQL đảm bảo Durability nhờ cơ chế Write-Ahead Logging (WAL).', 'san_sang'),

-- CD06 - trung_binh (10 câu)
(6, 'trung_binh', '[CD06-TB01] Trong PostgreSQL, cơ chế MVCC (Multi-Version Concurrency Control) mang lại lợi ích lớn nhất gì cho đồng thời?',
 'Người đọc không chặn người ghi và người ghi không chặn người đọc nhờ lưu nhiều phiên bản dòng (tuple)', 'Cho phép hai người sửa cùng một dòng đồng thời không cần khóa', 'Loại bỏ hoàn toàn nhu cầu dùng VACUUM', 'Tự động sửa mọi lỗi cú pháp SQL', 'A', 0.50, 'MVCC giúp mức đồng thời đọc/ghi cực cao bằng cách mỗi giao tác thấy snapshot phù hợp.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB02] Hiện tượng "Non-repeatable Read" là gì?',
 'Bị mất toàn bộ bảng', 'Trong cùng một giao tác, đọc lại cùng một dòng hai lần nhưng nhận được hai giá trị khác nhau do giao tác khác vừa UPDATE và COMMIT ở giữa', 'Đọc phải dữ liệu chưa commit của giao tác khác', 'Không thể kết nối tới máy chủ', 'B', 0.50, 'READ COMMITTED có thể gặp Non-repeatable Read; từ REPEATABLE READ trở lên sẽ ngăn được.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB03] Trong PostgreSQL, ở mức cô lập `READ UNCOMMITTED`, liệu có xảy ra hiện tượng Dirty Read (đọc dữ liệu chưa commit) không?',
 'Chỉ xảy ra khi dùng DELETE', 'Chỉ xảy ra trên bảng có khóa ngoại', 'Không, vì PostgreSQL ánh xạ READ UNCOMMITTED hoạt động giống READ COMMITTED nên không bao giờ cho phép Dirty Read', 'Có, luôn đọc được dữ liệu chưa commit', 'C', 0.50, 'Kiến trúc MVCC của PostgreSQL không cho phép đọc dữ liệu chưa commit ở bất kỳ mức cô lập nào.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB04] Lệnh `VACUUM` trong PostgreSQL (và tiến trình Autovacuum) thực hiện nhiệm vụ chính gì?',
 'Xóa toàn bộ bảng trong CSDL', 'Sao lưu CSDL sang máy chủ khác', 'Đổi mật khẩu người dùng', 'Thu hồi không gian các phiên bản dòng chết (dead tuples) do UPDATE/DELETE tạo ra và ngăn tràn XID (transaction ID wraparound)', 'D', 0.50, 'Do MVCC giữ lại tuple cũ cho đến khi không còn giao tác nào cần, VACUUM rất quan trọng để dọn dẹp.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB05] Khi sử dụng `pg_dump` để sao lưu một CSDL đang hoạt động có nhiều giao tác ghi liên tục, bản sao lưu thu được có nhất quán không?',
 'Có, pg_dump chạy trong một giao tác REPEATABLE READ nên chụp được một ảnh chụp (snapshot) nhất quán tại thời điểm bắt đầu dump', 'Không, các bảng sẽ bị lệch thời điểm với nhau', 'Phải tắt máy chủ PostgreSQL mới chạy được pg_dump', 'pg_dump tự động xóa các kết nối khác', 'A', 0.50, 'pg_dump không khóa đọc ghi thông thường (chỉ lấy AccessShareLock) mà vẫn đảm bảo nhất quán toàn bộ CSDL.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB06] Công cụ nào đi kèm PostgreSQL dùng để sao lưu TOÀN BỘ cụm máy chủ (bao gồm tất cả các database, roles/users và tablespaces)?',
 'createdb', 'pg_dumpall', 'pg_restore', 'pg_ctl', 'B', 0.50, 'pg_dump chỉ sao lưu 1 database và không chứa global roles; pg_dumpall sao lưu toàn cụm.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB07] Trong một giao tác mức `REPEATABLE READ`, nếu giao tác A và B cùng đọc một dòng `bai_lam` rồi giao tác B cập nhật và COMMIT trước, chuyện gì xảy ra khi giao tác A cố UPDATE cùng dòng đó?',
 'Cả hai đều thành công không báo lỗi', 'Hệ thống tự tắt mức cô lập', 'PostgreSQL báo lỗi `ERROR: could not serialize access due to concurrent update` để bảo vệ snapshot và yêu cầu ứng dụng thử lại', 'Giao tác A ghi đè lặng lẽ lên kết quả của B', 'C', 0.50, 'First-committer-wins ngăn chặn Lost Update ở mức REPEATABLE READ/SERIALIZABLE.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB08] Khi chạy `SELECT * FROM cau_hoi WHERE chu_de_id = 1 FOR UPDATE SKIP LOCKED LIMIT 5;`, tùy chọn `SKIP LOCKED` có tác dụng gì?',
 'Tắt toàn bộ cơ chế khóa của PostgreSQL', 'Xóa các dòng đang bị khóa', 'Khóa toàn bộ bảng cau_hoi', 'Bỏ qua các dòng đang bị giao tác khác khóa thay vì đứng chờ hoặc báo lỗi', 'D', 0.50, 'FOR UPDATE SKIP LOCKED rất hiệu quả để xây dựng hàng đợi công việc đồng thời.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB09] Trong tệp cấu hình hoặc lệnh phục hồi, sự khác biệt giữa sao lưu logic (`pg_dump`) và sao lưu vật lý (`pg_basebackup` + WAL archiving) là gì?',
 'Sao lưu vật lý hỗ trợ Point-In-Time Recovery (PITR) tới từng giây cụ thể, còn pg_dump chỉ phục hồi tới đúng thời điểm snapshot lúc dump', 'pg_dump hỗ trợ PITR từng giây', 'pg_basebackup tạo ra tệp văn bản .sql', 'Hai phương pháp giống hệt nhau', 'A', 0.50, 'PITR kết hợp base backup với WAL logs cho phép khôi phục ngay trước thời điểm xảy ra sự cố xóa nhầm.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB10] Để giảm nguy cơ Deadlock khi nhiều giao tác cùng cập nhật nhiều dòng trên bảng `cau_hoi` hoặc `bai_lam`, quy tắc lập trình tốt nhất là gì?',
 'Bỏ qua hoàn toàn khóa giao tác', 'Luôn khóa/cập nhật các bản ghi theo một thứ tự khóa chính nhất quán (ví dụ ORDER BY id ASC)', 'Khóa ngẫu nhiên để chia đều tải', 'Tăng thời gian ngủ giữa các lệnh UPDATE', 'B', 0.50, 'Thứ tự tài nguyên nhất quán phá vỡ điều kiện chờ vòng tròn (circular wait) gây deadlock.', 'san_sang'),

-- CD06 - kho (10 câu)
(6, 'kho', '[CD06-K01] Cơ chế `SERIALIZABLE` trong PostgreSQL được triển khai bằng thuật toán nào để không cần khóa đọc (read locks) như 2PL truyền thống?',
 'Khóa toàn bộ CSDL cho mỗi câu lệnh', 'Chạy đơn luồng trên 1 CPU', 'Serializable Snapshot Isolation (SSI) phát hiện xung đột đọc-ghi (rw-antidependency) và hủy giao tác khi có nguy cơ bất thường tuần tự hóa', 'Strict Two-Phase Locking chặn toàn bộ SELECT', 'C', 0.50, 'SSI giữ hiệu năng cao của MVCC nhưng vẫn đảm bảo tương đương thực thi tuần tự tuyệt đối.', 'san_sang'),
(6, 'kho', '[CD06-K02] Trong PostgreSQL, khi dùng `pg_restore -j 4 -d db_moi backup.dump` (phục hồi song song với 4 luồng), điều kiện định dạng tệp dump nào là bắt buộc?',
 'Chỉ dùng được với tệp `.sql` văn bản thuần', 'Phải nén bằng `.zip` thủ công', 'Phải chạy với `--schema-only`', 'Phải là định dạng Custom (`-Fc`) hoặc Directory (`-Fd`), không dùng được với Plain SQL (`.sql`)', 'D', 0.50, 'Định dạng `-Fc` và `-Fd` chứa mục lục (TOC) cho phép pg_restore phân phối bảng/index cho nhiều worker.', 'san_sang'),
(6, 'kho', '[CD06-K03] Trong ngữ cảnh `ALTER TABLE ...` trên bảng lớn đang hoạt động, vì sao lệnh cần `AccessExclusiveLock` lại có thể gây nghẽn toàn bộ truy vấn SELECT dù nó chỉ chờ một giao tác đọc dài đang mở?',
 'Do hàng đợi khóa (lock queue): AccessExclusiveLock đứng chờ giao tác đọc cũ hoàn tất, và mọi SELECT mới đến sau đều phải xếp hàng sau AccessExclusiveLock', 'Vì SELECT không dùng khóa nào cả', 'Vì AccessExclusiveLock tự hủy sau 1ms', 'Vì PostgreSQL cấm ALTER TABLE khi có dữ liệu', 'A', 0.50, 'Nên đặt `SET lock_timeout = ''2s''` trước khi chạy DDL để tránh làm tắc nghẽn toàn hệ thống.', 'san_sang'),
(6, 'kho', '[CD06-K04] Khi sử dụng `pg_dump` ở định dạng Custom (`-Fc`) rồi phục hồi sang một CSDL trống hoàn toàn bằng `pg_restore`, tùy chọn nào tự động tạo luôn CSDL đích trước khi nạp schema và dữ liệu?',
 'Cờ `-v` (`--verbose`)', 'Kết nối tới database bảo trì (như `-d postgres`) kèm cờ `-C` (`--create`)', 'Cờ `-a` (`--data-only`)', 'Cờ `-s` (`--schema-only`)', 'B', 0.50, 'Với `-C`, pg_restore phát lệnh CREATE DATABASE rồi tự kết nối vào CSDL mới tạo để khôi phục.', 'san_sang'),
(6, 'kho', '[CD06-K05] Trong hệ thống Write-Ahead Logging (WAL) của PostgreSQL, quy tắc "Write-Ahead" có nghĩa là gì?',
 'WAL chỉ ghi các câu lệnh SELECT', 'WAL chỉ lưu trong bộ nhớ RAM và xóa khi COMMIT', 'Mọi bản ghi nhật ký thay đổi (WAL record) phải được ghi bền vững xuống đĩa trước khi các trang dữ liệu đã sửa trong bộ nhớ (dirty buffers) được đẩy xuống đĩa', 'Trang dữ liệu ghi xuống đĩa trước rồi mới ghi WAL', 'C', 0.50, 'WAL đảm bảo khả năng crash recovery (redo) mà không cần flush ngẫu nhiên từng trang dữ liệu ngay lúc COMMIT.', 'san_sang'),
(6, 'kho', '[CD06-K06] Khi thực hiện `pg_restore --clean --if-exists -d target_db backup.dump`, các cờ `--clean --if-exists` có tác dụng gì?',
 'Xóa sạch tệp backup.dump sau khi phục hồi', 'Chỉ phục hồi dữ liệu bảng sinh_vien', 'Bỏ qua toàn bộ khóa ngoại', 'Phát lệnh DROP các đối tượng (nếu đang tồn tại) trước khi tạo lại đối tượng từ bản sao lưu', 'D', 0.50, 'Giúp khôi phục đè sạch lên một database đã có sẵn cấu trúc cũ.', 'san_sang'),
(6, 'kho', '[CD06-K07] Hiện tượng "Write Skew" (lệch ghi) có thể xảy ra ở mức cô lập nào trong PostgreSQL và không xảy ra ở mức nào?',
 'Có thể xảy ra ở REPEATABLE READ (Snapshot Isolation) nhưng được ngăn chặn hoàn toàn ở SERIALIZABLE (SSI)', 'Xảy ra ở SERIALIZABLE nhưng không xảy ra ở READ COMMITTED', 'Không bao giờ xảy ra ở REPEATABLE READ', 'Chỉ xảy ra khi dùng TRUNCATE', 'A', 0.50, 'Write Skew xảy ra khi hai giao tác đọc tập giao nhau và cập nhật hai dòng khác nhau vi phạm ràng buộc tổng thể.', 'san_sang'),
(6, 'kho', '[CD06-K08] Trong PostgreSQL, nếu dùng `pg_dump` sao lưu xong rồi chạy `pg_restore` vào DB mới, điều gì xảy ra với giá trị hiện tại của các đối tượng `SEQUENCE` / cột `IDENTITY`?',
 'Phải viết script riêng đặt lại sequence sau mọi lần pg_restore', 'pg_dump tự động xuất câu lệnh `SELECT pg_catalog.setval(...)` nên các sequence được phục hồi đúng giá trị mới nhất', 'Mọi sequence bị đặt lại về 1 gây lỗi trùng khóa khi INSERT mới', 'Sequence không được sao lưu bởi pg_dump', 'B', 0.50, 'pg_dump lưu cả trạng thái sequence hiện tại trong dữ liệu dump.', 'san_sang'),
(6, 'kho', '[CD06-K09] Giao thức Commit hai pha (Two-Phase Commit: `PREPARE TRANSACTION` / `COMMIT PREPARED`) dùng trong trường hợp nào?',
 'Để thay thế cho khóa chính', 'Để nén bản sao lưu pg_dump', 'Khi cần phối hợp giao tác phân tán nguyên tử trên nhiều nút/tài nguyên CSDL độc lập nhau', 'Để tăng tốc độ một câu SELECT đơn giản', 'C', 0.50, '2PC đảm bảo đồng thuận commit/abort trên các hệ quản trị phân tán.', 'san_sang'),
(6, 'kho', '[CD06-K10] Vì sao một giao tác `IDLE IN TRANSACTION` kéo dài hàng giờ trên máy khách lại gây hại nghiêm trọng cho hiệu năng của toàn bộ CSDL PostgreSQL?',
 'Chiếm toàn bộ dung lượng ổ cứng bằng tệp log văn bản', 'Tự động xóa bảng dữ liệu', 'Làm hỏng mã hóa SSL', 'Ngăn cản Autovacuum dọn dẹp các phiên bản dòng chết (dead tuples) phát sinh sau thời điểm giao tác đó mở snapshot, làm phình bảng (bloat)', 'D', 0.50, 'Cần cấu hình `idle_in_transaction_session_timeout` để tự ngắt các phiên treo.', 'san_sang'),

-- ---------- 6 CÂU HỎI TRẠNG THÁI 'nhap' VÀ 'ngung_su_dung' (phục vụ kiểm thử) ----------
(1, 'de', '[CD01-NHAP01] Câu hỏi nháp chưa duyệt về khái niệm thuộc tính phức hợp trong ERD.',
 'Thuộc tính có thể tách nhỏ thành các thuộc tính con', 'Thuộc tính không tách nhỏ được', 'Thuộc tính chỉ có số nguyên', 'Thuộc tính khóa ngoại', 'A', 0.50, 'Câu hỏi đang ở trạng thái nháp, không được chọn khi sinh đề.', 'nhap'),
(2, 'trung_binh', '[CD02-NHAP02] Câu hỏi nháp về phụ thuộc bắc cầu trong 3NF.',
 'Không tồn tại phụ thuộc hàm', 'A -> B -> C với B không là siêu khóa và C không là thuộc tính khóa', 'A -> A', 'A -> B với A là khóa chính', 'B', 0.50, 'Câu hỏi trạng thái nháp.', 'nhap'),
(3, 'kho', '[CD03-NHAP03] Câu hỏi nháp về truy vấn đệ quy WITH RECURSIVE.',
 'Chỉ chạy được với DELETE', 'Không dùng được trong View', 'Gồm phần neo (anchor) và phần đệ quy nối bằng UNION/UNION ALL', 'Không cần điều kiện dừng', 'C', 0.50, 'Câu hỏi trạng thái nháp.', 'nhap'),
(4, 'de', '[CD04-NGUNG01] Câu hỏi cũ ngừng sử dụng về cú pháp kiểu dữ liệu SERIAL cũ.',
 'Kiểu chuỗi độ dài cố định', 'Kiểu thời gian có múi giờ', 'Kiểu nhị phân', 'Tạo sequence ngầm và gán DEFAULT nextval(...)', 'D', 0.50, 'Câu hỏi đã ngừng sử dụng, phải bị loại khỏi đề thi mới.', 'ngung_su_dung'),
(5, 'trung_binh', '[CD05-NGUNG02] Câu hỏi cũ ngừng sử dụng về vô hiệu hóa Trigger tạm thời.',
 'ALTER TABLE ... DISABLE TRIGGER ...', 'DROP DATABASE ...', 'TRUNCATE TRIGGER ...', 'SELECT DISABLE TRIGGER', 'A', 0.50, 'Câu hỏi đã ngừng sử dụng.', 'ngung_su_dung'),
(6, 'kho', '[CD06-NGUNG03] Câu hỏi cũ ngừng sử dụng về tham số checkpoint_completion_target.',
 'Khóa bảng vô thời hạn', 'Phân tán quá trình ghi checkpoint đều hơn để giảm đột biến I/O', 'Tắt ghi WAL hoàn toàn', 'Xóa bảng khi mất điện', 'B', 0.50, 'Câu hỏi đã ngừng sử dụng.', 'ngung_su_dung');

-- ============================================================================
-- 5. ĐỀ THI KHỞI TẠO (3 đề thi) VÀ CHI TIẾT ĐỀ THI (55 câu hỏi)
-- ============================================================================
INSERT INTO de_thi (de_thi_id, ma_de, ma_tran_id, ten_de_thi, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, trang_thai) VALUES
(1, 'DE_GK_M01', 1, 'Đề thi Giữa kỳ HQT CSDL - Mã đề 01', 20, 45, 10.00, 'san_sang'),
(2, 'DE_CK_M01', 2, 'Đề thi Cuối kỳ HQT CSDL - Mã đề 01', 25, 60, 10.00, 'san_sang'),
(3, 'DE_OT_M01', 3, 'Đề ôn tập SQL và PL/pgSQL - Mã đề 01', 10, 20, 10.00, 'san_sang');

-- Nạp de_thi_cau_hoi khớp chính xác 100% với chi_tiet_ma_tran cho cả 3 đề thi khởi tạo
WITH cau_hoi_xep_hang AS (
    SELECT
        ch.cau_hoi_id,
        ch.chu_de_id,
        ch.muc_do,
        ROW_NUMBER() OVER (PARTITION BY ch.chu_de_id, ch.muc_do ORDER BY ch.cau_hoi_id) AS stt_trong_o
    FROM cau_hoi ch
    WHERE ch.trang_thai = 'san_sang'
),
chi_tiet_chon AS (
    SELECT
        dt.de_thi_id,
        chxh.cau_hoi_id,
        ctmt.diem_moi_cau,
        ROW_NUMBER() OVER (
            PARTITION BY dt.de_thi_id
            ORDER BY ctmt.chu_de_id,
                     CASE ctmt.muc_do WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END,
                     chxh.cau_hoi_id
        ) AS thu_tu_cau
    FROM de_thi dt
    JOIN chi_tiet_ma_tran ctmt ON ctmt.ma_tran_id = dt.ma_tran_id
    JOIN cau_hoi_xep_hang chxh
      ON chxh.chu_de_id = ctmt.chu_de_id
     AND chxh.muc_do = ctmt.muc_do
     AND chxh.stt_trong_o <= ctmt.so_cau_hoi
    WHERE dt.de_thi_id IN (1, 2, 3)
)
INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
SELECT de_thi_id, cau_hoi_id, thu_tu_cau, diem_moi_cau
FROM chi_tiet_chon
ORDER BY de_thi_id, thu_tu_cau;

-- ============================================================================
-- 6. DỮ LIỆU GIAO DỊCH: BÀI LÀM (25 lượt) VÀ CHI TIẾT BÀI LÀM (485 câu trả lời)
-- ============================================================================
-- 6.1. Sinh 15 bài làm đã chấm cho Đề 1 (DE_GK_M01 - 20 câu -> 300 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
SELECT
    gs AS bai_lam_id,
    gs AS sinh_vien_id,
    1  AS de_thi_id,
    1  AS lan_thi,
    TIMESTAMPTZ '2026-10-15 08:00:00+07' + ((gs - 1) * INTERVAL '2 minutes') AS thoi_gian_bat_dau,
    TIMESTAMPTZ '2026-10-15 08:32:00+07' + ((gs - 1) * INTERVAL '3 minutes') AS thoi_gian_nop,
    'da_cham' AS trang_thai,
    'Bài thi giữa kỳ đợt 1' AS ghi_chu
FROM generate_series(1, 15) AS gs;

-- 6.2. Sinh 6 bài làm đã chấm cho Đề 2 (DE_CK_M01 - 25 câu -> 150 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
SELECT
    15 + gs AS bai_lam_id,
    15 + gs AS sinh_vien_id,
    2       AS de_thi_id,
    1       AS lan_thi,
    TIMESTAMPTZ '2026-11-20 09:00:00+07' + ((gs - 1) * INTERVAL '2 minutes') AS thoi_gian_bat_dau,
    TIMESTAMPTZ '2026-11-20 09:48:00+07' + ((gs - 1) * INTERVAL '3 minutes') AS thoi_gian_nop,
    'da_cham' AS trang_thai,
    'Bài thi cuối kỳ đợt 1' AS ghi_chu
FROM generate_series(1, 6) AS gs;

-- 6.3. Sinh 2 bài làm đã chấm cho Đề 3 (DE_OT_M01 - 10 câu -> 20 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
VALUES
(22, 1, 3, 1, '2026-11-25 14:00:00+07', '2026-11-25 14:15:00+07', 'da_cham', 'Ôn tập SQL & PL/pgSQL'),
(23, 2, 3, 1, '2026-11-25 14:02:00+07', '2026-11-25 14:18:00+07', 'da_cham', 'Ôn tập SQL & PL/pgSQL'),
-- Bài 24: đã nộp nhưng chưa chấm (phục vụ kiểm thử hàm chấm điểm)
(24, 22, 3, 1, '2026-12-01 10:00:00+07', '2026-12-01 10:16:00+07', 'da_nop', 'Chờ chấm điểm tự động'),
-- Bài 25: đang làm dở (chưa nộp, trả lời 5/10 câu)
(25, 23, 3, 1, '2026-12-05 15:00:00+07', NULL, 'dang_lam', 'Sinh viên đang làm bài');

-- 6.4. Sinh chi_tiet_bai_lam cho 23 bài làm 'da_cham' (tổng 470 dòng trả lời)
-- Quy tắc tái lập: mỗi sinh viên có tỷ lệ đúng đa dạng (từ ~50% đến ~95%), có câu bỏ trống (NULL)
WITH dap_an_sinh AS (
    SELECT
        bl.bai_lam_id,
        dtch.cau_hoi_id,
        dtch.thu_tu_cau,
        dtch.diem_cau,
        ch.dap_an_dung,
        bl.thoi_gian_bat_dau,
        CASE
            -- Tạo vài câu bỏ trống ở sinh viên có mã lẻ để dữ liệu thực tế hơn
            WHEN (bl.bai_lam_id % 5 = 0) AND (dtch.thu_tu_cau = dt.tong_so_cau) THEN NULL
            -- Đúng nếu chỉ số băm vượt ngưỡng theo từng sinh viên (tạo phổ điểm phong phú)
            WHEN ((bl.bai_lam_id * 7 + dtch.thu_tu_cau * 13) % 10) < (5 + (bl.bai_lam_id % 5)) THEN ch.dap_an_dung
            -- Chọn đáp án sai khác dap_an_dung
            ELSE CASE ch.dap_an_dung
                WHEN 'A' THEN 'B'
                WHEN 'B' THEN 'C'
                WHEN 'C' THEN 'D'
                ELSE 'A'
            END
        END AS dap_an_chon
    FROM bai_lam bl
    JOIN de_thi dt ON dt.de_thi_id = bl.de_thi_id
    JOIN de_thi_cau_hoi dtch ON dtch.de_thi_id = bl.de_thi_id
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    WHERE bl.trang_thai = 'da_cham'
)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    das.bai_lam_id,
    das.cau_hoi_id,
    das.dap_an_chon,
    (das.dap_an_chon IS NOT NULL AND das.dap_an_chon = das.dap_an_dung) AS dung_sai,
    CASE
        WHEN das.dap_an_chon IS NOT NULL AND das.dap_an_chon = das.dap_an_dung THEN das.diem_cau
        ELSE 0.00
    END AS diem_dat_duoc,
    das.thoi_gian_bat_dau + (das.thu_tu_cau * INTERVAL '45 seconds') AS thoi_gian_tra_loi
FROM dap_an_sinh das
ORDER BY das.bai_lam_id, das.thu_tu_cau;

-- 6.5. Sinh chi_tiet_bai_lam cho bài 24 ('da_nop' - 10 câu, chưa chấm nên dung_sai IS NULL)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    24 AS bai_lam_id,
    dtch.cau_hoi_id,
    CASE
        WHEN dtch.thu_tu_cau <= 7 THEN ch.dap_an_dung
        WHEN dtch.thu_tu_cau = 8 THEN NULL
        ELSE CASE ch.dap_an_dung WHEN 'A' THEN 'C' ELSE 'A' END
    END AS dap_an_chon,
    NULL AS dung_sai,
    0.00 AS diem_dat_duoc,
    TIMESTAMPTZ '2026-12-01 10:00:00+07' + (dtch.thu_tu_cau * INTERVAL '50 seconds') AS thoi_gian_tra_loi
FROM de_thi_cau_hoi dtch
JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
WHERE dtch.de_thi_id = 3
ORDER BY dtch.thu_tu_cau;

-- 6.6. Sinh chi_tiet_bai_lam cho bài 25 ('dang_lam' - mới trả lời 5/10 câu đầu)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    25 AS bai_lam_id,
    dtch.cau_hoi_id,
    CASE WHEN dtch.thu_tu_cau <= 4 THEN ch.dap_an_dung ELSE 'D' END AS dap_an_chon,
    NULL AS dung_sai,
    0.00 AS diem_dat_duoc,
    TIMESTAMPTZ '2026-12-05 15:00:00+07' + (dtch.thu_tu_cau * INTERVAL '40 seconds') AS thoi_gian_tra_loi
FROM de_thi_cau_hoi dtch
JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
WHERE dtch.de_thi_id = 3
  AND dtch.thu_tu_cau <= 5
ORDER BY dtch.thu_tu_cau;

-- 6.7. Đồng bộ chính xác tong_diem và so_cau_dung cho tất cả các bài đã chấm
UPDATE bai_lam bl
SET
    so_cau_dung = COALESCE(kq.cnt_dung, 0),
    tong_diem   = COALESCE(kq.sum_diem, 0.00)
FROM (
    SELECT
        ctbl.bai_lam_id,
        COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE) AS cnt_dung,
        SUM(ctbl.diem_dat_duoc) AS sum_diem
    FROM chi_tiet_bai_lam ctbl
    GROUP BY ctbl.bai_lam_id
) kq
WHERE bl.bai_lam_id = kq.bai_lam_id
  AND bl.trang_thai = 'da_cham';

-- ============================================================================
-- 7. ĐỒNG BỘ LẠI CÁC SEQUENCE IDENTITY SAU KHI CHÈN DỮ LIỆU KHỞI TẠO
-- ============================================================================
SELECT setval(pg_get_serial_sequence('chu_de', 'chu_de_id'),               COALESCE((SELECT MAX(chu_de_id) FROM chu_de), 1));
SELECT setval(pg_get_serial_sequence('sinh_vien', 'sinh_vien_id'),         COALESCE((SELECT MAX(sinh_vien_id) FROM sinh_vien), 1));
SELECT setval(pg_get_serial_sequence('cau_hoi', 'cau_hoi_id'),             COALESCE((SELECT MAX(cau_hoi_id) FROM cau_hoi), 1));
SELECT setval(pg_get_serial_sequence('ma_tran_de', 'ma_tran_id'),          COALESCE((SELECT MAX(ma_tran_id) FROM ma_tran_de), 1));
SELECT setval(pg_get_serial_sequence('chi_tiet_ma_tran', 'chi_tiet_mt_id'),COALESCE((SELECT MAX(chi_tiet_mt_id) FROM chi_tiet_ma_tran), 1));
SELECT setval(pg_get_serial_sequence('de_thi', 'de_thi_id'),               COALESCE((SELECT MAX(de_thi_id) FROM de_thi), 1));
SELECT setval(pg_get_serial_sequence('de_thi_cau_hoi', 'de_thi_cau_hoi_id'),COALESCE((SELECT MAX(de_thi_cau_hoi_id) FROM de_thi_cau_hoi), 1));
SELECT setval(pg_get_serial_sequence('bai_lam', 'bai_lam_id'),             COALESCE((SELECT MAX(bai_lam_id) FROM bai_lam), 1));
SELECT setval(pg_get_serial_sequence('chi_tiet_bai_lam', 'chi_tiet_bl_id'),COALESCE((SELECT MAX(chi_tiet_bl_id) FROM chi_tiet_bai_lam), 1));

COMMIT;
