-- ==============================================================================
-- TAC NHAN 3: NHA TUYEN DUNG / HR (ACT03)
-- Tai khoan mau chinh: Tran Thi Minh Thu (FPT Software) | hrfpt@jobportal.vn | ID = 2 | macongty = 1
-- Tep: database/views_tacnhan/03_nhatuyendung/view_nhatuyendung.sql
-- Muc dich:
--   Bao phu 100% cac thao tac thay doi du lieu cua Nha tuyen dung tren giao dien:
--     1. Cap nhat ho so cong ty (PUT /api/nhatuyendung/congty)
--     2. Dang tin tuyen dung moi, sua tin, dong/mo lai tin, xoa tin
--        (POST/PUT/PATCH/DELETE /api/nhatuyendung/vieclam) + gan ky nang + ghi Outbox + Audit JSONB
--     3. Duyet ho so ung vien & cap nhat trang thai don + ghi chu (PATCH .../donungtuyen/{id}/trangthai)
--        (gom tu dong dong tin & ghi Outbox khi tuyen du soluongtuyen)
--     4. Dat lich phong van cho ung vien (POST .../donungtuyen/{id}/lichphongvan)
--     5. Quen mat khau / Dat lai mat khau bang OTP (POST /api/xacthuc/quenmatkhau, datlaimatkhau)
--     6. Danh dau da doc thong bao (PUT /api/thongbao/dadoc)
--
-- HUONG DAN CHAY TRONG pgAdmin 4 / VS Code Database Client:
--   - Buoc 1: Boi den PHAN A bam Run 1 lan de tao cac View vao DB tuyendungdt11.
--   - Buoc 2: Khi demo dang tin / sua cong ty / duyet don / dat lich phong van bang tai khoan
--             Tran Thi Minh Thu (hrfpt@jobportal.vn), boi den cau SELECT tuong ung o PHAN B
--             va bam Run de hien thi ngay du lieu vua thay doi!
-- ==============================================================================


-- ==============================================================================
-- PHAN A: DINH NGHIA CAC VIEW CHO TAC NHAN NHA TUYEN DUNG (HR)
-- ==============================================================================

-- 1. View ho so doanh nghiep cua HR (kiem chung khi HR sua thong tin cong ty)
CREATE OR REPLACE VIEW v_hr_hoso_congty AS
SELECT
    c.macongty,
    u.manguoidung AS ma_hr,
    u.hovaten AS ten_hr,
    u.email AS email_hr,
    c.tencongty,
    c.masothue,
    c.quymo,
    c.diachi,
    c.thanhpho,
    c.trangweb,
    c.logo,
    c.gioithieu,
    c.trangthai AS trangthai_congty,
    c.ngaytao,
    c.ngaycapnhat
FROM congty c
JOIN nguoidung u ON u.manguoidung = c.manguoidung;

-- 2. View TOAN BO TIN TUYEN DUNG MA HR DA DANG (kiem chung dang tin moi, sua tin, dong/mo tin, gan ky nang)
CREATE OR REPLACE VIEW v_hr_tin_tuyen_dung AS
SELECT
    v.mavieclam,
    c.macongty,
    c.tencongty,
    u.manguoidung AS ma_hr,
    u.hovaten AS ten_hr,
    u.email AS email_hr,
    v.tieude,
    dm.tendanhmuc,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    v.luongtoithieu,
    v.luongtoida,
    v.diadiem,
    v.capbac,
    v.hinhthuclamviec,
    v.soluongtuyen,
    COUNT(DISTINCT d.madonungtuyen) AS so_don_da_nop,
    COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS so_trung_tuyen,
    v.hannop,
    v.trangthai AS trangthai_tin,
    v.ngaytao,
    v.ngaycapnhat
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung u ON u.manguoidung = v.manguoidang
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
LEFT JOIN kynang k ON k.makynang = vk.makynang
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
GROUP BY
    v.mavieclam, c.macongty, c.tencongty, u.manguoidung, u.hovaten, u.email,
    v.tieude, dm.tendanhmuc, v.luongtoithieu, v.luongtoida, v.diadiem,
    v.capbac, v.hinhthuclamviec, v.soluongtuyen, v.hannop, v.trangthai,
    v.ngaytao, v.ngaycapnhat;

-- 3. View danh sach don ung tuyen & ket qua HR duyet trang thai + ghi chu
CREATE OR REPLACE VIEW v_hr_don_ung_tuyen AS
SELECT
    d.madonungtuyen,
    c.macongty,
    c.tencongty,
    hr.email AS email_hr,
    v.mavieclam,
    v.tieude AS vitri_tuyendung,
    v.soluongtuyen AS chitieu_tin,
    v.trangthai AS trangthai_tin,
    uv.hovaten AS ten_ungvien,
    uv.email AS email_ungvien,
    d.tieudecv AS cv_snapshot,
    d.duongdancv AS link_cv_snapshot,
    d.trangthai AS trangthai_don,
    d.ghichunhatuyendung,
    d.ngaytao AS ngay_ungvien_nop,
    d.ngaycapnhat AS ngay_hr_capnhat
FROM donungtuyen d
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung;

-- 4. View lich su tung buoc HR chuyen trang thai ho so (lichsutrangthai)
CREATE OR REPLACE VIEW v_hr_lichsu_duyet_don AS
SELECT
    ls.malichsu,
    c.macongty,
    c.tencongty,
    hr.email AS email_hr,
    d.madonungtuyen,
    v.tieude AS vitri_tuyendung,
    uv.hovaten AS ten_ungvien,
    ls.trangthaicu,
    ls.trangthaimoi,
    ls.ghichu,
    ng_cn.hovaten AS nguoi_thuchien,
    ls.ngaytao AS thoigian_capnhat
FROM lichsutrangthai ls
JOIN donungtuyen d ON d.madonungtuyen = ls.madonungtuyen
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung
LEFT JOIN nguoidung ng_cn ON ng_cn.manguoidung = ls.nguoicapnhat;

-- 5. View lich phong van ma HR da dat cho ung vien
CREATE OR REPLACE VIEW v_hr_lich_phong_van AS
SELECT
    lp.malichphongvan,
    c.macongty,
    c.tencongty,
    hr.email AS email_hr,
    d.madonungtuyen,
    v.tieude AS vitri_tuyendung,
    uv.hovaten AS ten_ungvien,
    uv.email AS email_ungvien,
    lp.thoigian AS thoigian_phongvan,
    lp.hinhthuc,
    lp.diadiem,
    lp.duongdanphonghop,
    lp.ghichu,
    lp.trangthai AS trangthai_phongvan,
    d.trangthai AS trangthai_don_hientai,
    lp.ngaytao AS thoigian_dat_lich
FROM lichphongvan lp
JOIN donungtuyen d ON d.madonungtuyen = lp.madonungtuyen
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung;

-- 6. View dau vet Outbox (dong bo ES) & Nhat ky kiem toan JSONB (chung minh ca thao tac XOA tin!)
CREATE OR REPLACE VIEW v_hr_outbox_va_kiemtoan AS
SELECT
    'OUTBOX'::VARCHAR(20) AS nguon_log,
    s.masukien AS ma_ban_ghi_log,
    s.madoituong AS ma_doi_tuong,
    s.loaisukien AS hanh_dong,
    s.trangthai AS trang_thai_dong_bo,
    COALESCE(v.tieude, s.dulieu) AS noi_dung_hoac_tieude,
    c.macongty,
    hr.email AS email_hr,
    s.ngaytao AS thoigian
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong
LEFT JOIN congty c ON c.macongty = v.macongty
LEFT JOIN nguoidung hr ON hr.manguoidung = c.manguoidung

UNION ALL

SELECT
    'AUDIT_JSONB'::VARCHAR(20) AS nguon_log,
    nk.manhatky AS ma_ban_ghi_log,
    nk.mabanghi AS ma_doi_tuong,
    nk.tenbang || ':' || nk.hanhdong AS hanh_dong,
    COALESCE(nk.dulieucu->>'trangthai', 'NULL') || ' -> ' || COALESCE(nk.dulieumoi->>'trangthai', 'DELETED') AS trang_thai_dong_bo,
    COALESCE(nk.dulieumoi->>'tieude', nk.dulieucu->>'tieude', nk.dulieumoi->>'ghichunhatuyendung', '') AS noi_dung_hoac_tieude,
    COALESCE(
        NULLIF(nk.dulieumoi->>'macongty', '')::BIGINT,
        NULLIF(nk.dulieucu->>'macongty', '')::BIGINT,
        v_don.macongty
    ) AS macongty,
    hr_ct.email AS email_hr,
    nk.thoigian
FROM nhatkykiemtoan nk
LEFT JOIN donungtuyen d_log
    ON nk.tenbang = 'donungtuyen' AND d_log.madonungtuyen = nk.mabanghi
LEFT JOIN vieclam v_don
    ON v_don.mavieclam = COALESCE(
        d_log.mavieclam,
        NULLIF(nk.dulieumoi->>'mavieclam', '')::BIGINT,
        NULLIF(nk.dulieucu->>'mavieclam', '')::BIGINT
    )
LEFT JOIN congty ct_log
    ON ct_log.macongty = COALESCE(
        NULLIF(nk.dulieumoi->>'macongty', '')::BIGINT,
        NULLIF(nk.dulieucu->>'macongty', '')::BIGINT,
        v_don.macongty
    )
LEFT JOIN nguoidung hr_ct ON hr_ct.manguoidung = ct_log.manguoidung;

-- 7. View OTP quen mat khau & Thong bao cua HR (kiem chung quen mat khau & danh dau da doc)
CREATE OR REPLACE VIEW v_hr_thongbao_va_otp AS
SELECT
    'THONGBAO'::VARCHAR(20) AS loai_ban_ghi,
    tb.mathongbao AS ma_ban_ghi,
    u.email AS email_hr,
    u.hovaten AS ten_hr,
    tb.loai AS chi_tiet_loai,
    tb.tieude AS tieu_de,
    tb.noidung AS noi_dung,
    CASE WHEN tb.dadoc THEN 'DA_DOC' ELSE 'CHUA_DOC' END AS trang_thai,
    tb.ngaytao AS thoigian
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'nhatuyendung'

UNION ALL

SELECT
    'OTP_MATKHAU'::VARCHAR(20) AS loai_ban_ghi,
    otp.mamaxacthuc AS ma_ban_ghi,
    u.email AS email_hr,
    u.hovaten AS ten_hr,
    'sai=' || otp.solannhapsai || '/5' AS chi_tiet_loai,
    'Ma xac thuc khoi phuc mat khau (BCrypt)' AS tieu_de,
    'Het han luc: ' || TO_CHAR(otp.thoigianhethan, 'YYYY-MM-DD HH24:MI:SS') AS noi_dung,
    CASE
        WHEN otp.dasudung THEN 'DA_SU_DUNG'
        WHEN otp.thoigianhethan < CURRENT_TIMESTAMP THEN 'HET_HAN'
        ELSE 'CON_HIEU_LUC'
    END AS trang_thai,
    otp.ngaytao AS thoigian
FROM maxacthucmatkhau otp
JOIN nguoidung u ON u.manguoidung = otp.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'nhatuyendung';


-- ==============================================================================
-- PHAN B: CAC CAU LENH SELECT KIEM CHUNG NGAY SAU KHI THAO TAC TREN GIAO DIEN
-- (Mac dinh loc Tran Thi Minh Thu - HR FPT Software: 'hrfpt@jobportal.vn')
-- ==============================================================================

-- [Hanh dong 1: HR cap nhat ho so cong ty FPT Software]
SELECT *
FROM v_hr_hoso_congty
WHERE email_hr = 'hrfpt@jobportal.vn';

-- [Hanh dong 2: HR dang tin tuyen dung moi / sua tin / dong-mo tin / xoa tin]
-- -> Lay ra TAT CA cac tin ma HR FPT (Tran Thi Minh Thu) da dang, tin moi nhat o dong dau tien!
SELECT *
FROM v_hr_tin_tuyen_dung
WHERE email_hr = 'hrfpt@jobportal.vn'
ORDER BY ngaycapnhat DESC, mavieclam DESC;

-- [Hanh dong 3: HR duyet don ung tuyen & cap nhat trang thai / ghi chu]
SELECT *
FROM v_hr_don_ung_tuyen
WHERE email_hr = 'hrfpt@jobportal.vn'
ORDER BY ngay_hr_capnhat DESC, madonungtuyen DESC;

-- [Kiem tra vet lich su tung lan HR doi trang thai don]
SELECT *
FROM v_hr_lichsu_duyet_don
WHERE email_hr = 'hrfpt@jobportal.vn'
ORDER BY thoigian_capnhat DESC, malichsu DESC
LIMIT 20;

-- [Hanh dong 4: HR dat lich phong van cho ung vien]
SELECT *
FROM v_hr_lich_phong_van
WHERE email_hr = 'hrfpt@jobportal.vn'
ORDER BY thoigian_dat_lich DESC, malichphongvan DESC;

-- [Hanh dong 5: Kiem chung log Outbox & Audit JSONB (hien ro ca tin vua XOA cua FPT Software)]
SELECT *
FROM v_hr_outbox_va_kiemtoan
WHERE email_hr = 'hrfpt@jobportal.vn'
   OR (nguon_log = 'OUTBOX' AND hanh_dong = 'xoa')
ORDER BY thoigian DESC, ma_ban_ghi_log DESC
LIMIT 20;

-- [Hanh dong 6: Kiem chung thong bao (bam Danh dau da doc) & OTP quen mat khau cua HR FPT]
SELECT *
FROM v_hr_thongbao_va_otp
WHERE email_hr = 'hrfpt@jobportal.vn'
ORDER BY thoigian DESC
LIMIT 20;
