-- ==============================================================================
-- TAC NHAN 1: KHACH (ACT01 - Chua dang nhap / Public)
-- Tep: database/views_tacnhan/01_khach/view_khach.sql
-- Muc dich:
--   Truy van kiem chung toan bo du lieu thay doi tu thao tac cua Khach tren giao dien:
--     1. Dang ky tai khoan moi (POST /api/xacthuc/dangky) -> bang nguoidung (+ congty neu la HR)
--     2. Kiem chung tin dang tuyen & cong ty cong khai ma Khach nhin thay (UC05, UC08)
--
-- HUONG DAN CHAY TRONG pgAdmin 4 / VS Code Database Client:
--   - Buoc 1: Boi den PHAN A (lenh CREATE OR REPLACE VIEW) bam Run 1 lan de tao View vao DB.
--   - Buoc 2: Sau moi lan thao tac tren web, boi den cau SELECT tuong ung o PHAN B bam Run
--             de xem ngay du lieu vua luu trong PostgreSQL (dong moi nhat o tren cung).
-- ==============================================================================


-- ==============================================================================
-- PHAN A: DINH NGHIA CAC VIEW CHO TAC NHAN KHACH (Chay 1 lan de tao/cap nhat View)
-- ==============================================================================

-- 1. View kiem chung tai khoan vua dang ky moi (an mat khau, che SDT, kem cong ty neu dang ky HR)
CREATE OR REPLACE VIEW v_khach_taikhoan_moidangky AS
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
    ct.macongty,
    ct.tencongty,
    ct.thanhpho AS thanhpho_congty,
    ct.trangthai AS trangthai_congty,
    ng.ngaytao AS thoigian_dangky
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro
LEFT JOIN congty ct ON ct.manguoidung = ng.manguoidung;

-- 2. View kiem chung danh sach viec lam dang tuyen cong khai ma Khach tim thay tren trang chu
CREATE OR REPLACE VIEW v_khach_vieclam_congkhai AS
SELECT
    v.mavieclam,
    v.tieude,
    c.macongty,
    c.tencongty,
    dm.tendanhmuc,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    v.diadiem,
    v.capbac,
    v.hinhthuclamviec,
    v.luongtoithieu,
    v.luongtoida,
    v.soluongtuyen,
    v.hannop,
    v.ngaytao,
    v.ngaycapnhat
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
LEFT JOIN kynang k ON k.makynang = vk.makynang
WHERE v.trangthai = 'dangtuyen'
  AND c.trangthai = 'daduyet'
GROUP BY
    v.mavieclam, v.tieude, c.macongty, c.tencongty, dm.tendanhmuc,
    v.diadiem, v.capbac, v.hinhthuclamviec, v.luongtoithieu, v.luongtoida,
    v.soluongtuyen, v.hannop, v.ngaytao, v.ngaycapnhat;


-- ==============================================================================
-- PHAN B: CAC CAU LENH SELECT KIEM CHUNG NGAY SAU KHI THAO TAC TREN GIAO DIEN
-- ==============================================================================

-- [Hanh dong 1: Khach dang ky tai khoan Ung vien hoac HR moi tai /dangky]
-- Tai khoan moi dang ky se hien ngay o dong dau tien (neu dang ky HR se thay them cong ty 'choduyet')
SELECT *
FROM v_khach_taikhoan_moidangky
ORDER BY thoigian_dangky DESC, manguoidung DESC
LIMIT 15;

-- [Loc theo email vua dang ky cu the - thay email neu can]
-- SELECT * FROM v_khach_taikhoan_moidangky WHERE email = 'email_vua_dang_ky@demo.vn';

-- [Hanh dong 2: Kiem chung tin dang tuyen cong khai moi nhat hien thi cho Khach]
SELECT *
FROM v_khach_vieclam_congkhai
ORDER BY ngaycapnhat DESC, mavieclam DESC
LIMIT 20;
