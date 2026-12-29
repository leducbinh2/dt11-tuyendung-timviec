-- ==============================================================================
-- TAC NHAN 2: UNG VIEN (ACT02 - Tai khoan mau: Pham Quoc Bao | ungvien@jobportal.vn | ID = 4)
-- Tep: database/views_tacnhan/02_ungvien/view_ungvien.sql
-- Muc dich:
--   Bao phu 100% cac thao tac thay doi du lieu cua Ung vien tren giao dien:
--     1. Them CV moi, dat CV mac dinh, xoa CV (POST/PUT/DELETE /api/ungvien/hosocv)
--     2. Luu / Bo luu viec lam yeu thich (POST /api/ungvien/viecdaluu/{mavieclam})
--     3. Nop don ung tuyen & chup Snapshot CV (POST /api/ungvien/donungtuyen)
--     4. Xem lich su trang thai tu dong sinh khi nop don & lich phong van nhan duoc
--     5. Quen mat khau / Dat lai mat khau bang OTP (POST /api/xacthuc/quenmatkhau, datlaimatkhau)
--     6. Danh dau da doc tat ca thong bao (PUT /api/thongbao/dadoc)
--
-- HUONG DAN CHAY TRONG pgAdmin 4 / VS Code Database Client:
--   - Buoc 1: Boi den PHAN A bam Run 1 lan de tao cac View vao DB tuyendungdt11.
--   - Buoc 2: Sau moi thao tac tren web (dang nhap ungvien@jobportal.vn), boi den cau SELECT
--             tuong ung o PHAN B bam Run de thay ngay du lieu vua luu/cap nhat.
-- ==============================================================================


-- ==============================================================================
-- PHAN A: DINH NGHIA CAC VIEW CHO TAC NHAN UNG VIEN
-- ==============================================================================

-- 1. View danh sach Ho so CV & Ho so mo rong 1-1 cua ung vien (kiem chung them/dat mac dinh/xoa CV)
CREATE OR REPLACE VIEW v_uv_hosocv AS
SELECT
    u.manguoidung,
    u.hovaten AS ten_ungvien,
    u.email AS email_ungvien,
    hs.chucdanhmongmuon,
    hs.sonamkinhnghiem,
    hs.mucluongmongmuon,
    cv.mahosocv,
    cv.tieudecv,
    cv.duongdancv,
    cv.tomtat,
    cv.kynangcanhan,
    cv.kinhnghiem,
    cv.macdinh,
    cv.ngaytao AS ngaytao_cv
FROM nguoidung u
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien'
LEFT JOIN hosoungvien hs ON hs.manguoidung = u.manguoidung
LEFT JOIN hosocv cv ON cv.manguoidung = u.manguoidung;

-- 2. View danh sach viec lam ung vien da luu (kiem chung bam nut Luu / Bo luu)
CREATE OR REPLACE VIEW v_uv_viecdaluu AS
SELECT
    u.manguoidung,
    u.hovaten AS ten_ungvien,
    u.email AS email_ungvien,
    vd.mavieclam,
    v.tieude AS tieude_vieclam,
    c.tencongty,
    v.diadiem,
    v.luongtoithieu,
    v.luongtoida,
    v.trangthai AS trangthai_tin,
    v.hannop,
    vd.ngaytao AS thoigian_luu
FROM viecdaluu vd
JOIN nguoidung u ON u.manguoidung = vd.manguoidung
JOIN vieclam v ON v.mavieclam = vd.mavieclam
JOIN congty c ON c.macongty = v.macongty;

-- 3. View danh sach don ung tuyen da nop kem Snapshot CV bat bien (kiem chung nop don)
CREATE OR REPLACE VIEW v_uv_donungtuyen AS
SELECT
    d.madonungtuyen,
    u.manguoidung,
    u.hovaten AS ten_ungvien,
    u.email AS email_ungvien,
    v.mavieclam,
    v.tieude AS vitri_ungtuyen,
    c.tencongty,
    d.mahosocv AS ma_cv_goc,
    d.tieudecv AS tieudecv_snapshot,
    d.duongdancv AS duongdancv_snapshot,
    d.thugioithieu,
    d.trangthai AS trangthai_don,
    d.ghichunhatuyendung,
    d.ngaytao AS thoigian_nop,
    d.ngaycapnhat AS thoigian_capnhat
FROM donungtuyen d
JOIN nguoidung u ON u.manguoidung = d.manguoidung
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty;

-- 4. View timeline lich su trang thai & lich phong van cua ung vien
CREATE OR REPLACE VIEW v_uv_lichsu_va_phongvan AS
SELECT
    u.manguoidung,
    u.email AS email_ungvien,
    d.madonungtuyen,
    v.tieude AS vitri_ungtuyen,
    c.tencongty,
    ls.malichsu,
    ls.trangthaicu,
    ls.trangthaimoi,
    ls.ghichu AS ghichu_trangthai,
    ng_cn.hovaten AS nguoi_capnhat,
    ls.ngaytao AS thoigian_chuyen,
    lp.malichphongvan,
    lp.thoigian AS thoigian_phongvan,
    lp.hinhthuc AS hinhthuc_phongvan,
    lp.diadiem AS diadiem_phongvan,
    lp.duongdanphonghop,
    lp.trangthai AS trangthai_phongvan
FROM donungtuyen d
JOIN nguoidung u ON u.manguoidung = d.manguoidung
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN lichsutrangthai ls ON ls.madonungtuyen = d.madonungtuyen
LEFT JOIN nguoidung ng_cn ON ng_cn.manguoidung = ls.nguoicapnhat
LEFT JOIN lichphongvan lp ON lp.madonungtuyen = d.madonungtuyen;

-- 5. View kiem chung yeu cau Quen mat khau / Dat lai mat khau OTP (an chuoi hash BCrypt)
CREATE OR REPLACE VIEW v_uv_otp_khoiphuc_matkhau AS
SELECT
    otp.mamaxacthuc,
    u.manguoidung,
    u.hovaten AS ten_ungvien,
    u.email AS email_ungvien,
    CASE WHEN otp.maxacthuc LIKE '$2%' THEN 'DA_BAM_BCRYPT' ELSE 'KHAC' END AS trangthai_mahoa,
    otp.dasudung,
    otp.solannhapsai,
    otp.thoigianhethan,
    CASE
        WHEN otp.dasudung THEN 'DA_SU_DUNG_HOAC_VOHIEU'
        WHEN otp.thoigianhethan < CURRENT_TIMESTAMP THEN 'DA_HET_HAN'
        ELSE 'CON_HIEU_LUC'
    END AS tinh_trang_otp,
    otp.ngaytao AS thoigian_tao_otp,
    u.ngaycapnhat AS thoigian_capnhat_matkhau_gannhat
FROM maxacthucmatkhau otp
JOIN nguoidung u ON u.manguoidung = otp.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien';

-- 6. View thong bao ca nhan cua ung vien (kiem chung thong bao moi & nut Danh dau da doc)
CREATE OR REPLACE VIEW v_uv_thongbao AS
SELECT
    tb.mathongbao,
    u.manguoidung,
    u.hovaten AS ten_ungvien,
    u.email AS email_ungvien,
    tb.loai,
    tb.tieude,
    tb.noidung,
    tb.dadoc,
    tb.ngaytao
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien';


-- ==============================================================================
-- PHAN B: CAC CAU LENH SELECT KIEM CHUNG NGAY SAU KHI THAO TAC TREN GIAO DIEN
-- (Mac dinh loc tai khoan mau Pham Quoc Bao: 'ungvien@jobportal.vn' - doi email neu dung TK khac)
-- ==============================================================================

-- [Hanh dong 1: Ung vien tao CV moi / dat CV mac dinh / xoa CV]
SELECT *
FROM v_uv_hosocv
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY macdinh DESC NULLS LAST, ngaytao_cv DESC;

-- [Hanh dong 2: Ung vien bam Luu / Bo luu tin tuyen dung]
SELECT *
FROM v_uv_viecdaluu
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY thoigian_luu DESC;

-- [Hanh dong 3: Ung vien nop don ung tuyen (thay don moi + Snapshot CV o dong dau tien)]
SELECT *
FROM v_uv_donungtuyen
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY thoigian_nop DESC, madonungtuyen DESC;

-- [Hanh dong 4: Kiem tra dong lich su trang thai (NULL -> danop) & lich phong van]
SELECT *
FROM v_uv_lichsu_va_phongvan
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY thoigian_chuyen DESC, malichsu DESC;

-- [Hanh dong 5: Ung vien bam Quen mat khau / Dat lai mat khau bang OTP]
SELECT *
FROM v_uv_otp_khoiphuc_matkhau
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY thoigian_tao_otp DESC, mamaxacthuc DESC;

-- [Hanh dong 6: Ung vien xem thong bao & bam Danh dau da doc tat ca]
SELECT *
FROM v_uv_thongbao
WHERE email_ungvien = 'ungvien@jobportal.vn'
ORDER BY ngaytao DESC, mathongbao DESC
LIMIT 20;
