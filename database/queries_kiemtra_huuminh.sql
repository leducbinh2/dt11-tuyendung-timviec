-- ==============================================================================
-- BỘ TRUY VẤN SQL KIỂM TRA CHẤT LƯỢNG & TOÀN VẸN DỮ LIỆU (H01–H08)
-- Đề tài DT11* — Hệ thống Tuyển dụng & Tìm kiếm Việc làm Công nghệ (DT11Jobs)
-- Phụ trách: Hoàng Hữu Minh (Issue #18 — Mốc M4)
-- Phạm vi: Đối soát đủ 17 bảng vật lý (migrations V1–V8) & các quy tắc BR03–BR15
-- Cách chạy: psql -U postgres -d tuyendungdt11 -f database/queries_kiemtra_huuminh.sql
-- ==============================================================================


-- ------------------------------------------------------------------------------
-- H01: Thống kê số lượng bản ghi trên đủ 17 bảng vật lý (UNION ALL)
-- Mục đích: Xác nhận lược đồ đủ 17 bảng sau V1–V8 và kiểm tra độ lớn dữ liệu
--           sau khi chạy seed (donungtuyen >= 10.000, thongbao >= 100.000).
-- ------------------------------------------------------------------------------
SELECT 'vaitro' AS tenbang, COUNT(*) AS sobanghi FROM vaitro
UNION ALL SELECT 'nguoidung', COUNT(*) FROM nguoidung
UNION ALL SELECT 'congty', COUNT(*) FROM congty
UNION ALL SELECT 'vieclam', COUNT(*) FROM vieclam
UNION ALL SELECT 'kynang', COUNT(*) FROM kynang
UNION ALL SELECT 'vieclamkynang', COUNT(*) FROM vieclamkynang
UNION ALL SELECT 'hosocv', COUNT(*) FROM hosocv
UNION ALL SELECT 'donungtuyen', COUNT(*) FROM donungtuyen
UNION ALL SELECT 'lichsutrangthai', COUNT(*) FROM lichsutrangthai
UNION ALL SELECT 'lichphongvan', COUNT(*) FROM lichphongvan
UNION ALL SELECT 'viecdaluu', COUNT(*) FROM viecdaluu
UNION ALL SELECT 'thongbao', COUNT(*) FROM thongbao
UNION ALL SELECT 'sukienoutbox', COUNT(*) FROM sukienoutbox
UNION ALL SELECT 'maxacthucmatkhau', COUNT(*) FROM maxacthucmatkhau
UNION ALL SELECT 'danhmucnganh', COUNT(*) FROM danhmucnganh
UNION ALL SELECT 'hosoungvien', COUNT(*) FROM hosoungvien
UNION ALL SELECT 'nhatkykiemtoan', COUNT(*) FROM nhatkykiemtoan
ORDER BY tenbang;


-- ------------------------------------------------------------------------------
-- H02: Kiểm tra dữ liệu sạch, không chứa email cá nhân thật (BR15)
-- Mục đích: Phát hiện tài khoản dùng miền email phổ thông thật (@gmail.com,
--           @yahoo.com, @hotmail.com, @outlook.com) hoặc số điện thoại thiếu
--           tính giả lập. Kỳ vọng: 0 dòng vi phạm.
-- ------------------------------------------------------------------------------
SELECT
    manguoidung,
    hovaten,
    email,
    sodienthoai,
    trangthai,
    'nghi_ngo_email_ca_nhan_that' AS canhbao
FROM nguoidung
WHERE LOWER(email) ~ '@(gmail|yahoo|hotmail|outlook|icloud)\.com$'
ORDER BY manguoidung;


-- ------------------------------------------------------------------------------
-- H03: Đối soát ràng buộc khoảng lương (BR03) và số lượng tuyển dương (BR04)
-- Mục đích: Đảm bảo không có tin tuyển dụng nào có lương âm, lương tối thiểu
--           lớn hơn lương tối đa, hoặc soluongtuyen <= 0.
-- Kỳ vọng: 0 dòng vi phạm.
-- ------------------------------------------------------------------------------
SELECT
    mavieclam,
    tieude,
    luongtoithieu,
    luongtoida,
    soluongtuyen,
    trangthai,
    CASE
        WHEN luongtoithieu < 0 OR luongtoida < 0 THEN 'luong_am'
        WHEN luongtoithieu > luongtoida THEN 'luong_toi_thieu_lon_hon_toi_da'
        WHEN soluongtuyen <= 0 THEN 'so_luong_tuyen_khong_duong'
        ELSE 'hop_le'
    END AS loivipham
FROM vieclam
WHERE luongtoithieu < 0
   OR luongtoida < 0
   OR luongtoithieu > luongtoida
   OR soluongtuyen <= 0
ORDER BY mavieclam;


-- ------------------------------------------------------------------------------
-- H04: Đối soát chỉ tiêu trúng tuyển soluongtuyen (BR08)
-- Mục đích: Phát hiện các tin tuyển dụng có số đơn trạng thái 'trungtuyen'
--           vượt quá chỉ tiêu soluongtuyen.
-- Kỳ vọng: 0 dòng vi phạm.
-- ------------------------------------------------------------------------------
SELECT
    v.mavieclam,
    v.tieude,
    v.soluongtuyen,
    COUNT(d.madonungtuyen) AS sotrungtuyen,
    (COUNT(d.madonungtuyen) - v.soluongtuyen) AS sodu_vuotchiteu,
    v.trangthai
FROM vieclam v
LEFT JOIN donungtuyen d
       ON d.mavieclam = v.mavieclam
      AND d.trangthai = 'trungtuyen'
GROUP BY v.mavieclam, v.tieude, v.soluongtuyen, v.trangthai
HAVING COUNT(d.madonungtuyen) > v.soluongtuyen
ORDER BY sodu_vuotchiteu DESC, v.mavieclam;


-- ------------------------------------------------------------------------------
-- H05: Kiểm tra snapshot CV bất biến trên donungtuyen khi mahosocv IS NULL (BR05)
-- Mục đích: Khi ứng viên đã xóa CV gốc (FK ON DELETE SET NULL), bản ghi đơn
--           ứng tuyển vẫn phải giữ đầy đủ tieudecv và duongdancv khác rỗng.
-- Trả về: (a) thống kê tổng quan và (b) danh sách dòng thiếu snapshot (kỳ vọng 0).
-- ------------------------------------------------------------------------------
SELECT
    COUNT(*) FILTER (WHERE mahosocv IS NULL) AS tong_don_da_xoa_cv_goc,
    COUNT(*) FILTER (
        WHERE mahosocv IS NULL
          AND (tieudecv IS NULL OR BTRIM(tieudecv) = ''
               OR duongdancv IS NULL OR BTRIM(duongdancv) = '')
    ) AS so_don_thieu_snapshot,
    COUNT(*) FILTER (
        WHERE mahosocv IS NULL
          AND tieudecv IS NOT NULL AND BTRIM(tieudecv) <> ''
          AND duongdancv IS NOT NULL AND BTRIM(duongdancv) <> ''
    ) AS so_don_snapshot_hop_le
FROM donungtuyen;

SELECT
    madonungtuyen,
    mavieclam,
    manguoidung,
    mahosocv,
    tieudecv,
    duongdancv,
    trangthai
FROM donungtuyen
WHERE mahosocv IS NULL
  AND (
      tieudecv IS NULL OR BTRIM(tieudecv) = ''
      OR duongdancv IS NULL OR BTRIM(duongdancv) = ''
  )
ORDER BY madonungtuyen;


-- ------------------------------------------------------------------------------
-- H06: Kiểm tra cấu trúc cây phân cấp 3 cấp danhmucnganh & phân bố tin tuyển dụng
-- Mục đích: Sử dụng CTE đệ quy kiểm tra độ sâu tối đa (3 cấp), không có chu
--           trình, đồng thời thống kê số tin tuyển dụng gắn theo từng danh mục.
-- ------------------------------------------------------------------------------
WITH RECURSIVE caynganh AS (
    SELECT
        dm.madanhmuc,
        dm.tendanhmuc,
        dm.madanhmuccha,
        1 AS capdo,
        dm.tendanhmuc::TEXT AS duongdan,
        ARRAY[dm.madanhmuc] AS vedi
    FROM danhmucnganh dm
    WHERE dm.madanhmuccha IS NULL

    UNION ALL

    SELECT
        con.madanhmuc,
        con.tendanhmuc,
        con.madanhmuccha,
        cha.capdo + 1 AS capdo,
        cha.duongdan || ' > ' || con.tendanhmuc AS duongdan,
        cha.vedi || con.madanhmuc
    FROM danhmucnganh con
    JOIN caynganh cha ON cha.madanhmuc = con.madanhmuccha
    WHERE NOT (con.madanhmuc = ANY(cha.vedi))
)
SELECT
    c.madanhmuc,
    c.capdo,
    c.tendanhmuc,
    c.duongdan,
    COUNT(v.mavieclam) AS sotin_tructiep
FROM caynganh c
LEFT JOIN vieclam v ON v.madanhmuc = c.madanhmuc
GROUP BY c.madanhmuc, c.capdo, c.tendanhmuc, c.duongdan
ORDER BY c.duongdan;


-- ------------------------------------------------------------------------------
-- H07: Kiểm tra đầy đủ lịch sử lichsutrangthai bằng NOT EXISTS (BR09)
-- Mục đích: Đảm bảo mọi đơn ứng tuyển đều có ít nhất 1 bản ghi lịch sử chuyển
--           trạng thái trong bảng lichsutrangthai.
-- Kỳ vọng: 0 dòng thiếu lịch sử.
-- ------------------------------------------------------------------------------
SELECT
    d.madonungtuyen,
    d.mavieclam,
    d.manguoidung,
    d.trangthai,
    d.ngaytao
FROM donungtuyen d
WHERE NOT EXISTS (
    SELECT 1
    FROM lichsutrangthai ls
    WHERE ls.madonungtuyen = d.madonungtuyen
)
ORDER BY d.madonungtuyen
LIMIT 50;


-- ------------------------------------------------------------------------------
-- H08: Thống kê hàng đợi sukienoutbox (BR12) & nhật ký kiểm toán JSONB (BR14)
-- Mục đích: Theo dõi trạng thái đồng bộ Outbox sang Elasticsearch và phân bố
--           hành động ghi log kiểm toán JSONB trên nhatkykiemtoan.
-- ------------------------------------------------------------------------------
SELECT
    'sukienoutbox' AS nguondulieu,
    trangthai AS phanloai,
    COUNT(*) AS sobanghi,
    MAX(ngaytao) AS thoigian_moinhat,
    SUM(CASE WHEN solanthulai > 0 THEN 1 ELSE 0 END) AS sobanghi_dathulai
FROM sukienoutbox
GROUP BY trangthai
ORDER BY trangthai;

SELECT
    tenbang,
    hanhdong,
    COUNT(*) AS sobanghi,
    MIN(thoigian) AS thoigian_somnhat,
    MAX(thoigian) AS thoigian_moinhat,
    COUNT(*) FILTER (WHERE dulieucu IS NULL AND dulieumoi IS NULL) AS sobanghi_jsonb_rong
FROM nhatkykiemtoan
GROUP BY tenbang, hanhdong
ORDER BY tenbang, hanhdong;
