-- ==============================================================================
-- TEP CAI DAT NHANH TOAN BO 24 VIEW THEO 5 TAC NHAN (CHAY 1 LAN DUY NHAT)
-- Tep: database/views_tacnhan/00_khoitao_tat_ca_views_tacnhan.sql
-- Muc dich:
--   Neu muon tao san toan bo 24 View cho ca 5 tac nhan vao CSDL tuyendungdt11
--   truoc gio bao ve, chi can mo tep nay trong pgAdmin 4 va bam F5 (Run) 1 lan.
--   Sau do khi thuyet trinh, mo tung folder tac nhan va chi can boi den lenh SELECT o PHAN B!
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 01. KHACH (2 View)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_khach_taikhoan_moidangky AS
SELECT
    ng.manguoidung, ng.hovaten, ng.email,
    CASE
        WHEN ng.sodienthoai IS NULL OR LENGTH(ng.sodienthoai) < 4 THEN NULL
        ELSE REPEAT('*', GREATEST(LENGTH(ng.sodienthoai) - 3, 1)) || RIGHT(ng.sodienthoai, 3)
    END AS sodienthoai_che,
    vt.tenvaitro, ng.trangthai AS trangthai_taikhoan,
    ct.macongty, ct.tencongty, ct.thanhpho AS thanhpho_congty,
    ct.trangthai AS trangthai_congty, ng.ngaytao AS thoigian_dangky
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro
LEFT JOIN congty ct ON ct.manguoidung = ng.manguoidung;

CREATE OR REPLACE VIEW v_khach_vieclam_congkhai AS
SELECT
    v.mavieclam, v.tieude, c.macongty, c.tencongty, dm.tendanhmuc,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    v.diadiem, v.capbac, v.hinhthuclamviec, v.luongtoithieu, v.luongtoida,
    v.soluongtuyen, v.hannop, v.ngaytao, v.ngaycapnhat
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
LEFT JOIN kynang k ON k.makynang = vk.makynang
WHERE v.trangthai = 'dangtuyen' AND c.trangthai = 'daduyet'
GROUP BY
    v.mavieclam, v.tieude, c.macongty, c.tencongty, dm.tendanhmuc,
    v.diadiem, v.capbac, v.hinhthuclamviec, v.luongtoithieu, v.luongtoida,
    v.soluongtuyen, v.hannop, v.ngaytao, v.ngaycapnhat;

-- ------------------------------------------------------------------------------
-- 02. UNG VIEN (6 View)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_uv_hosocv AS
SELECT
    u.manguoidung, u.hovaten AS ten_ungvien, u.email AS email_ungvien,
    hs.chucdanhmongmuon, hs.sonamkinhnghiem, hs.mucluongmongmuon,
    cv.mahosocv, cv.tieudecv, cv.duongdancv, cv.tomtat,
    cv.kynangcanhan, cv.kinhnghiem, cv.macdinh, cv.ngaytao AS ngaytao_cv
FROM nguoidung u
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien'
LEFT JOIN hosoungvien hs ON hs.manguoidung = u.manguoidung
LEFT JOIN hosocv cv ON cv.manguoidung = u.manguoidung;

CREATE OR REPLACE VIEW v_uv_viecdaluu AS
SELECT
    u.manguoidung, u.hovaten AS ten_ungvien, u.email AS email_ungvien,
    vd.mavieclam, v.tieude AS tieude_vieclam, c.tencongty, v.diadiem,
    v.luongtoithieu, v.luongtoida, v.trangthai AS trangthai_tin,
    v.hannop, vd.ngaytao AS thoigian_luu
FROM viecdaluu vd
JOIN nguoidung u ON u.manguoidung = vd.manguoidung
JOIN vieclam v ON v.mavieclam = vd.mavieclam
JOIN congty c ON c.macongty = v.macongty;

CREATE OR REPLACE VIEW v_uv_donungtuyen AS
SELECT
    d.madonungtuyen, u.manguoidung, u.hovaten AS ten_ungvien, u.email AS email_ungvien,
    v.mavieclam, v.tieude AS vitri_ungtuyen, c.tencongty,
    d.mahosocv AS ma_cv_goc, d.tieudecv AS tieudecv_snapshot, d.duongdancv AS duongdancv_snapshot,
    d.thugioithieu, d.trangthai AS trangthai_don, d.ghichunhatuyendung,
    d.ngaytao AS thoigian_nop, d.ngaycapnhat AS thoigian_capnhat
FROM donungtuyen d
JOIN nguoidung u ON u.manguoidung = d.manguoidung
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty;

CREATE OR REPLACE VIEW v_uv_lichsu_va_phongvan AS
SELECT
    u.manguoidung, u.email AS email_ungvien, d.madonungtuyen,
    v.tieude AS vitri_ungtuyen, c.tencongty,
    ls.malichsu, ls.trangthaicu, ls.trangthaimoi, ls.ghichu AS ghichu_trangthai,
    ng_cn.hovaten AS nguoi_capnhat, ls.ngaytao AS thoigian_chuyen,
    lp.malichphongvan, lp.thoigian AS thoigian_phongvan, lp.hinhthuc AS hinhthuc_phongvan,
    lp.diadiem AS diadiem_phongvan, lp.duongdanphonghop, lp.trangthai AS trangthai_phongvan
FROM donungtuyen d
JOIN nguoidung u ON u.manguoidung = d.manguoidung
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN lichsutrangthai ls ON ls.madonungtuyen = d.madonungtuyen
LEFT JOIN nguoidung ng_cn ON ng_cn.manguoidung = ls.nguoicapnhat
LEFT JOIN lichphongvan lp ON lp.madonungtuyen = d.madonungtuyen;

CREATE OR REPLACE VIEW v_uv_otp_khoiphuc_matkhau AS
SELECT
    otp.mamaxacthuc, u.manguoidung, u.hovaten AS ten_ungvien, u.email AS email_ungvien,
    CASE WHEN otp.maxacthuc LIKE '$2%' THEN 'DA_BAM_BCRYPT' ELSE 'KHAC' END AS trangthai_mahoa,
    otp.dasudung, otp.solannhapsai, otp.thoigianhethan,
    CASE
        WHEN otp.dasudung THEN 'DA_SU_DUNG_HOAC_VOHIEU'
        WHEN otp.thoigianhethan < CURRENT_TIMESTAMP THEN 'DA_HET_HAN'
        ELSE 'CON_HIEU_LUC'
    END AS tinh_trang_otp,
    otp.ngaytao AS thoigian_tao_otp, u.ngaycapnhat AS thoigian_capnhat_matkhau_gannhat
FROM maxacthucmatkhau otp
JOIN nguoidung u ON u.manguoidung = otp.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien';

CREATE OR REPLACE VIEW v_uv_thongbao AS
SELECT
    tb.mathongbao, u.manguoidung, u.hovaten AS ten_ungvien, u.email AS email_ungvien,
    tb.loai, tb.tieude, tb.noidung, tb.dadoc, tb.ngaytao
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'ungvien';

-- ------------------------------------------------------------------------------
-- 03. NHA TUYEN DUNG / HR (7 View)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_hr_hoso_congty AS
SELECT
    c.macongty, u.manguoidung AS ma_hr, u.hovaten AS ten_hr, u.email AS email_hr,
    c.tencongty, c.masothue, c.quymo, c.diachi, c.thanhpho, c.trangweb,
    c.logo, c.gioithieu, c.trangthai AS trangthai_congty, c.ngaytao, c.ngaycapnhat
FROM congty c
JOIN nguoidung u ON u.manguoidung = c.manguoidung;

CREATE OR REPLACE VIEW v_hr_tin_tuyen_dung AS
SELECT
    v.mavieclam, c.macongty, c.tencongty, u.manguoidung AS ma_hr, u.hovaten AS ten_hr, u.email AS email_hr,
    v.tieude, dm.tendanhmuc,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    v.luongtoithieu, v.luongtoida, v.diadiem, v.capbac, v.hinhthuclamviec, v.soluongtuyen,
    COUNT(DISTINCT d.madonungtuyen) AS so_don_da_nop,
    COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS so_trung_tuyen,
    v.hannop, v.trangthai AS trangthai_tin, v.ngaytao, v.ngaycapnhat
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

CREATE OR REPLACE VIEW v_hr_don_ung_tuyen AS
SELECT
    d.madonungtuyen, c.macongty, c.tencongty, hr.email AS email_hr,
    v.mavieclam, v.tieude AS vitri_tuyendung, v.soluongtuyen AS chitieu_tin, v.trangthai AS trangthai_tin,
    uv.hovaten AS ten_ungvien, uv.email AS email_ungvien,
    d.tieudecv AS cv_snapshot, d.duongdancv AS link_cv_snapshot,
    d.trangthai AS trangthai_don, d.ghichunhatuyendung,
    d.ngaytao AS ngay_ungvien_nop, d.ngaycapnhat AS ngay_hr_capnhat
FROM donungtuyen d
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung;

CREATE OR REPLACE VIEW v_hr_lichsu_duyet_don AS
SELECT
    ls.malichsu, c.macongty, c.tencongty, hr.email AS email_hr,
    d.madonungtuyen, v.tieude AS vitri_tuyendung, uv.hovaten AS ten_ungvien,
    ls.trangthaicu, ls.trangthaimoi, ls.ghichu,
    ng_cn.hovaten AS nguoi_thuchien, ls.ngaytao AS thoigian_capnhat
FROM lichsutrangthai ls
JOIN donungtuyen d ON d.madonungtuyen = ls.madonungtuyen
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung
LEFT JOIN nguoidung ng_cn ON ng_cn.manguoidung = ls.nguoicapnhat;

CREATE OR REPLACE VIEW v_hr_lich_phong_van AS
SELECT
    lp.malichphongvan, c.macongty, c.tencongty, hr.email AS email_hr,
    d.madonungtuyen, v.tieude AS vitri_tuyendung,
    uv.hovaten AS ten_ungvien, uv.email AS email_ungvien,
    lp.thoigian AS thoigian_phongvan, lp.hinhthuc, lp.diadiem, lp.duongdanphonghop,
    lp.ghichu, lp.trangthai AS trangthai_phongvan, d.trangthai AS trangthai_don_hientai,
    lp.ngaytao AS thoigian_dat_lich
FROM lichphongvan lp
JOIN donungtuyen d ON d.madonungtuyen = lp.madonungtuyen
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung;

CREATE OR REPLACE VIEW v_hr_outbox_va_kiemtoan AS
SELECT
    'OUTBOX'::VARCHAR(20) AS nguon_log,
    s.masukien AS ma_ban_ghi_log, s.madoituong AS ma_doi_tuong,
    s.loaisukien AS hanh_dong, s.trangthai AS trang_thai_dong_bo,
    COALESCE(v.tieude, s.dulieu) AS noi_dung_hoac_tieude,
    c.macongty, hr.email AS email_hr, s.ngaytao AS thoigian
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong
LEFT JOIN congty c ON c.macongty = v.macongty
LEFT JOIN nguoidung hr ON hr.manguoidung = c.manguoidung
UNION ALL
SELECT
    'AUDIT_JSONB'::VARCHAR(20) AS nguon_log,
    nk.manhatky AS ma_ban_ghi_log, nk.mabanghi AS ma_doi_tuong,
    nk.tenbang || ':' || nk.hanhdong AS hanh_dong,
    COALESCE(nk.dulieucu->>'trangthai', 'NULL') || ' -> ' || COALESCE(nk.dulieumoi->>'trangthai', 'DELETED') AS trang_thai_dong_bo,
    COALESCE(nk.dulieumoi->>'tieude', nk.dulieucu->>'tieude', nk.dulieumoi->>'ghichunhatuyendung', '') AS noi_dung_hoac_tieude,
    COALESCE(
        NULLIF(nk.dulieumoi->>'macongty', '')::BIGINT,
        NULLIF(nk.dulieucu->>'macongty', '')::BIGINT,
        v_don.macongty
    ) AS macongty,
    hr_ct.email AS email_hr, nk.thoigian
FROM nhatkykiemtoan nk
LEFT JOIN donungtuyen d_log ON nk.tenbang = 'donungtuyen' AND d_log.madonungtuyen = nk.mabanghi
LEFT JOIN vieclam v_don ON v_don.mavieclam = COALESCE(
    d_log.mavieclam,
    NULLIF(nk.dulieumoi->>'mavieclam', '')::BIGINT,
    NULLIF(nk.dulieucu->>'mavieclam', '')::BIGINT
)
LEFT JOIN congty ct_log ON ct_log.macongty = COALESCE(
    NULLIF(nk.dulieumoi->>'macongty', '')::BIGINT,
    NULLIF(nk.dulieucu->>'macongty', '')::BIGINT,
    v_don.macongty
)
LEFT JOIN nguoidung hr_ct ON hr_ct.manguoidung = ct_log.manguoidung;

CREATE OR REPLACE VIEW v_hr_thongbao_va_otp AS
SELECT
    'THONGBAO'::VARCHAR(20) AS loai_ban_ghi, tb.mathongbao AS ma_ban_ghi,
    u.email AS email_hr, u.hovaten AS ten_hr, tb.loai AS chi_tiet_loai,
    tb.tieude AS tieu_de, tb.noidung AS noi_dung,
    CASE WHEN tb.dadoc THEN 'DA_DOC' ELSE 'CHUA_DOC' END AS trang_thai,
    tb.ngaytao AS thoigian
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'nhatuyendung'
UNION ALL
SELECT
    'OTP_MATKHAU'::VARCHAR(20) AS loai_ban_ghi, otp.mamaxacthuc AS ma_ban_ghi,
    u.email AS email_hr, u.hovaten AS ten_hr,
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

-- ------------------------------------------------------------------------------
-- 04. QUAN TRI VIEN (7 View)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_qt_duyet_congty AS
SELECT
    c.macongty, c.tencongty, c.masothue, c.thanhpho,
    u.hovaten AS chu_doanh_nghiep, u.email AS email_hr,
    c.trangthai AS trangthai_congty, COUNT(v.mavieclam) AS tong_so_tin,
    c.ngaytao, c.ngaycapnhat
FROM congty c
JOIN nguoidung u ON u.manguoidung = c.manguoidung
LEFT JOIN vieclam v ON v.macongty = c.macongty
GROUP BY
    c.macongty, c.tencongty, c.masothue, c.thanhpho,
    u.hovaten, u.email, c.trangthai, c.ngaytao, c.ngaycapnhat;

CREATE OR REPLACE VIEW v_qt_kiemduyet_vieclam AS
SELECT
    v.mavieclam, v.tieude, c.tencongty, c.trangthai AS trangthai_congty,
    u.hovaten AS nguoi_dang, u.email AS email_hr, dm.tendanhmuc,
    v.diadiem, v.capbac, v.luongtoithieu, v.luongtoida, v.soluongtuyen,
    v.trangthai AS trangthai_tin, v.ngaytao, v.ngaycapnhat
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung u ON u.manguoidung = v.manguoidang
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc;

CREATE OR REPLACE VIEW v_qt_tudien_kynang AS
SELECT
    k.makynang, k.tenkynang, k.nhomkynang,
    COUNT(vk.mavieclam) AS so_tin_dang_su_dung, k.ngaytao
FROM kynang k
LEFT JOIN vieclamkynang vk ON vk.makynang = k.makynang
GROUP BY k.makynang, k.tenkynang, k.nhomkynang, k.ngaytao;

CREATE OR REPLACE VIEW v_qt_quanly_nguoidung AS
SELECT
    ng.manguoidung, ng.hovaten, ng.email,
    CASE
        WHEN ng.sodienthoai IS NULL OR LENGTH(ng.sodienthoai) < 4 THEN NULL
        ELSE REPEAT('*', GREATEST(LENGTH(ng.sodienthoai) - 3, 1)) || RIGHT(ng.sodienthoai, 3)
    END AS sodienthoai_che,
    vt.tenvaitro, ng.trangthai AS trangthai_taikhoan, ng.ngaytao, ng.ngaycapnhat
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro;

CREATE OR REPLACE VIEW v_qt_giamsat_outbox AS
SELECT
    s.masukien, s.loaidoituong, s.madoituong AS mavieclam,
    COALESCE(v.tieude, '[Tin da bi xoa khoi bang vieclam]') AS tieude_vieclam,
    s.loaisukien, s.dulieu, s.trangthai AS trangthai_outbox,
    s.solanthulai, s.thongbaoloi, s.ngaytao, s.ngayxuly
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong;

CREATE OR REPLACE VIEW v_qt_nhatky_kiemtoan AS
SELECT
    manhatky, tenbang, mabanghi, hanhdong, nguoithuchien, thoigian,
    dulieucu->>'trangthai' AS trangthai_cu,
    dulieumoi->>'trangthai' AS trangthai_moi,
    COALESCE(dulieumoi->>'tieude', dulieucu->>'tieude') AS tieude_vieclam,
    dulieucu, dulieumoi
FROM nhatkykiemtoan;

CREATE OR REPLACE VIEW v_qt_thongbao AS
SELECT
    tb.mathongbao, u.email AS email_quantri,
    tb.loai, tb.tieude, tb.noidung, tb.dadoc, tb.ngaytao
FROM thongbao tb
JOIN nguoidung u ON u.manguoidung = tb.manguoidung
JOIN vaitro vt ON vt.mavaitro = u.mavaitro AND vt.tenvaitro = 'quantrivien';

-- ------------------------------------------------------------------------------
-- 05. OUTBOX WORKER - HE THONG NEN (2 View)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_sys_outbox_tonghop AS
SELECT
    loaidoituong, loaisukien, trangthai,
    COUNT(*) AS tong_su_kien, MAX(solanthulai) AS so_lan_thu_lai_max,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ngayxuly - ngaytao)))
        FILTER (WHERE ngayxuly IS NOT NULL)::NUMERIC,
        2
    ) AS do_tre_dong_bo_tb_giay,
    MIN(ngaytao) AS sukien_cu_nhat, MAX(ngaytao) AS sukien_moi_nhat
FROM sukienoutbox
GROUP BY loaidoituong, loaisukien, trangthai;

CREATE OR REPLACE VIEW v_sys_outbox_lichsu_dongbo AS
SELECT
    s.masukien, s.loaidoituong, s.madoituong AS mavieclam,
    COALESCE(v.tieude, '[Tin da bi xoa]') AS tieude_vieclam,
    c.tencongty, s.loaisukien, s.trangthai, s.solanthulai, s.thongbaoloi,
    s.ngaytao, s.ngayxuly,
    CASE
        WHEN s.ngayxuly IS NOT NULL
        THEN ROUND(EXTRACT(EPOCH FROM (s.ngayxuly - s.ngaytao))::NUMERIC, 2)
        ELSE NULL
    END AS do_tre_giay
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong
LEFT JOIN congty c ON c.macongty = v.macongty;

-- Kiem tra danh sach tat ca View vua tao (bao gom 4 View V8 + 24 View tac nhan)
SELECT table_name AS ten_view
FROM information_schema.views
WHERE table_schema = 'public'
ORDER BY table_name;
