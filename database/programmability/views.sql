-- ==============================================================================
-- M3 - Danh muc View Bao Mat & Tong Hop (PostgreSQL 16)
-- Phu trach: Bui Duc Thinh (Issue #6)
-- ==============================================================================

-- 1. View an mat khau va che bot so dien thoai nhay cam phuc vu phan quyen
CREATE OR REPLACE VIEW v_nguoidungcongkhai AS
SELECT
    ng.manguoidung,
    ng.hovaten,
    ng.email,
    CASE
        WHEN ng.sodienthoai IS NULL OR LENGTH(ng.sodienthoai) < 4 THEN NULL
        ELSE REPEAT('*', GREATEST(LENGTH(ng.sodienthoai) - 3, 1)) || RIGHT(ng.sodienthoai, 3)
    END AS sodienthoai_che,
    vt.tenvaitro,
    ng.trangthai,
    hs.chucdanhmongmuon,
    hs.sonamkinhnghiem,
    hs.trangthaitimviec,
    ng.ngaytao
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro
LEFT JOIN hosoungvien hs ON hs.manguoidung = ng.manguoidung;

-- 2. View tin dang tuyen hop le cua cac doanh nghiep da duoc duyet
CREATE OR REPLACE VIEW v_vieclamdangtuyen AS
SELECT
    v.mavieclam,
    v.tieude,
    c.macongty,
    c.tencongty,
    c.thanhpho AS thanhphocongty,
    dm.madanhmuc,
    dm.tendanhmuc,
    v.diadiem,
    v.capbac,
    v.hinhthuclamviec,
    v.luongtoithieu,
    v.luongtoida,
    v.soluongtuyen,
    v.hannop,
    v.ngaytao,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    COUNT(DISTINCT d.madonungtuyen) AS sodonungtuyen
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
LEFT JOIN kynang k ON k.makynang = vk.makynang
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
WHERE v.trangthai = 'dangtuyen'
  AND c.trangthai = 'daduyet'
GROUP BY
    v.mavieclam, v.tieude, c.macongty, c.tencongty, c.thanhpho,
    dm.madanhmuc, dm.tendanhmuc, v.diadiem, v.capbac,
    v.hinhthuclamviec, v.luongtoithieu, v.luongtoida,
    v.soluongtuyen, v.hannop, v.ngaytao;

-- 3. View thong ke hieu suat tuyen dung theo doanh nghiep
CREATE OR REPLACE VIEW v_thongkecongty AS
SELECT
    c.macongty,
    c.tencongty,
    c.trangthai AS trangthaicongty,
    COUNT(DISTINCT v.mavieclam) AS tongtin,
    COUNT(DISTINCT v.mavieclam) FILTER (WHERE v.trangthai = 'dangtuyen') AS tindangtuyen,
    COUNT(DISTINCT d.madonungtuyen) AS tongdon,
    COUNT(DISTINCT lp.malichphongvan) AS tongbuoiphongvan,
    COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS sotrungtuyen,
    ROUND(
        COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') * 100.0
        / NULLIF(COUNT(DISTINCT d.madonungtuyen), 0),
        2
    ) AS tyletrungtuyen_phantram
FROM congty c
LEFT JOIN vieclam v ON v.macongty = c.macongty
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
LEFT JOIN lichphongvan lp ON lp.madonungtuyen = d.madonungtuyen
GROUP BY c.macongty, c.tencongty, c.trangthai;

-- 4. View giam sat hang doi Transactional Outbox
CREATE OR REPLACE VIEW v_outboxgiamsat AS
SELECT
    loaidoituong,
    loaisukien,
    trangthai,
    COUNT(*) AS sosukien,
    MAX(solanthulai) AS solanthulaitoida,
    MIN(ngaytao) AS sukiencunhat,
    MAX(ngaytao) AS sukienmoinhat
FROM sukienoutbox
GROUP BY loaidoituong, loaisukien, trangthai;
