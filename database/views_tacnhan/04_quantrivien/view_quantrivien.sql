-- ==============================================================================
-- TAC NHAN 4: QUAN TRI VIEN (ACT04 - Tai khoan mau: Quan Tri Vien | quantri@jobportal.vn | ID = 1)
-- Muc dich:
--     1. Duyet / Tu choi ho so doanh nghiep (PATCH /api/quantri/congty/{id}/trangthai)
--     2. Duyet / Dong / Tu choi / Xoa tin tuyen dung (PATCH/DELETE /api/quantri/vieclam/{id})
--     3. Them / Sua / Xoa tu dien ky nang (POST/PUT/DELETE /api/quantri/kynang)
--     4. Khoa / Mo khoa tai khoan nguoi dung (PATCH /api/quantri/nguoidung/{id}/trangthai)
--     5. Dong bo thu cong / Tai dong bo toan bo Outbox (POST /api/quantri/outbox/dongbo, dongbotoanbo)
--     6. Xem nhat ky kiem toan JSONB (ca khi xoa tin) & danh dau da doc thong bao (PUT /api/thongbao/dadoc)
-- ==============================================================================
-- PHAN A: DINH NGHIA CAC VIEW CHO TAC NHAN QUAN TRI VIEN
-- ==============================================================================

-- 1. View kiem chung duyet / tu choi ho so cong ty
CREATE OR REPLACE VIEW v_qt_duyet_congty AS
SELECT
    c.macongty,
    c.tencongty,
    c.masothue,
    c.thanhpho,
    u.hovaten AS chu_doanh_nghiep,
    u.email AS email_hr,
    c.trangthai AS trangthai_congty,
    COUNT(v.mavieclam) AS tong_so_tin,
    c.ngaytao,
    c.ngaycapnhat
FROM congty c
JOIN nguoidung u ON u.manguoidung = c.manguoidung
LEFT JOIN vieclam v ON v.macongty = c.macongty
GROUP BY
    c.macongty, c.tencongty, c.masothue, c.thanhpho,
    u.hovaten, u.email, c.trangthai, c.ngaytao, c.ngaycapnhat;

-- 2. View kiem chung duyet / dong / tu choi tin tuyen dung toan he thong
CREATE OR REPLACE VIEW v_qt_kiemduyet_vieclam AS
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    c.trangthai AS trangthai_congty,
    u.hovaten AS nguoi_dang,
    u.email AS email_hr,
    dm.tendanhmuc,
    v.diadiem,
    v.capbac,
    v.luongtoithieu,
    v.luongtoida,
    v.soluongtuyen,
    v.trangthai AS trangthai_tin,
    v.ngaytao,
    v.ngaycapnhat
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung u ON u.manguoidung = v.manguoidang
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc;

-- 3. View kiem chung CRUD tu dien ky nang (them / sua / xoa ky nang)
CREATE OR REPLACE VIEW v_qt_tudien_kynang AS
SELECT
    k.makynang,
    k.tenkynang,
    k.nhomkynang,
    COUNT(vk.mavieclam) AS so_tin_dang_su_dung,
    k.ngaytao
FROM kynang k
LEFT JOIN vieclamkynang vk ON vk.makynang = k.makynang
GROUP BY k.makynang, k.tenkynang, k.nhomkynang, k.ngaytao;

-- 4. View kiem chung Khoa / Mo khoa tai khoan nguoi dung (an mat khau, che SDT)
CREATE OR REPLACE VIEW v_qt_quanly_nguoidung AS
SELECT
    ng.manguoidung,
    ng.hovaten,
    ng.email,
    CASE
        WHEN ng.sodienthoai IS NULL OR LENGTH(ng.sodienthoai) < 4 THEN NULL
        ELSE REPEAT('*', GREATEST(LENGTH(ng.sodienthoai) - 3, 1)) || RIGHT(ng.sodienthoai, 3)
    END AS sodienthoai_che,
    vt.tenvaitro,
    ng.trangthai AS trangthai_taikhoan,
    ng.ngaytao,
    ng.ngaycapnhat
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro;

-- 5. View kiem chung hang doi Transactional Outbox (sau khi duyet/xoa tin hoac bam Dong bo)
CREATE OR REPLACE VIEW v_qt_giamsat_outbox AS
SELECT
    s.masukien,
    s.loaidoituong,
    s.madoituong AS mavieclam,
    COALESCE(v.tieude, '[Tin da bi xoa khoi bang vieclam]') AS tieude_vieclam,
    s.loaisukien,
    s.dulieu,
    s.trangthai AS trangthai_outbox,
    s.solanthulai,
    s.thongbaoloi,
    s.ngaytao,
    s.ngayxuly
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong;

-- 6. View nhat ky kiem toan JSONB toan he thong (hien ro ban ghi vua sua/xoa o vieclam & donungtuyen)
CREATE OR REPLACE VIEW v_qt_nhatky_kiemtoan AS
SELECT
    manhatky,
    tenbang,
    mabanghi,
    hanhdong,
    nguoithuchien,
    thoigian,
    dulieucu->>'trangthai' AS trangthai_cu,
    dulieumoi->>'trangthai' AS trangthai_moi,
    COALESCE(dulieumoi->>'tieude', dulieucu->>'tieude') AS tieude_vieclam,
    dulieucu,
    dulieumoi
FROM nhatkykiemtoan;

-- 7. View thong bao cua Quan tri vien (kiem chung bam Danh dau da doc)
CREATE OR REPLACE VIEW v_qt_thongbao AS
SELECT
    tb.mathongbao,
    u.email AS email_quantri,
    tb.loai,
    tb.tieude,
    tb.noidung,
    tb.dadoc,
    tb.ngaytao
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'quantrivien';


-- ==============================================================================
-- PHAN B: CAC CAU LENH SELECT KIEM CHUNG NGAY SAU KHI THAO TAC TREN GIAO DIEN
-- ==============================================================================

-- [Hanh dong 1: Admin duyet / tu choi ho so cong ty]
SELECT *
FROM v_qt_duyet_congty
ORDER BY ngaycapnhat DESC, macongty DESC
LIMIT 20;

-- [Hanh dong 2: Admin duyet / dong / tu choi / xoa tin tuyen dung]
SELECT *
FROM v_qt_kiemduyet_vieclam
ORDER BY ngaycapnhat DESC, mavieclam DESC
LIMIT 20;

-- [Hanh dong 3: Admin them / sua / xoa ky nang]
SELECT *
FROM v_qt_tudien_kynang
ORDER BY ngaytao DESC, makynang DESC;

-- [Hanh dong 4: Admin khoa ('bikhoa') / mo khoa ('hoatdong') tai khoan nguoi dung]
SELECT *
FROM v_qt_quanly_nguoidung
ORDER BY ngaycapnhat DESC, manguoidung DESC
LIMIT 20;

-- [Hanh dong 5: Admin bam Dong bo thu cong / Tai dong bo toan bo Outbox]
SELECT *
FROM v_qt_giamsat_outbox
ORDER BY masukien DESC
LIMIT 25;

-- [Hanh dong 6: Kiem chung vet kiem toan JSONB (kể cả khi Admin XOA tin tuyen dung)]
SELECT
    manhatky, tenbang, mabanghi, hanhdong, nguoithuchien,
    thoigian, trangthai_cu, trangthai_moi, tieude_vieclam
FROM v_qt_nhatky_kiemtoan
ORDER BY manhatky DESC
LIMIT 20;

-- [Hanh dong 7: Kiem chung danh dau da doc thong bao cua Admin]
SELECT *
FROM v_qt_thongbao
ORDER BY ngaytao DESC
LIMIT 15;
