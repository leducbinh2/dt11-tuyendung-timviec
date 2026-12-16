-- ==============================================================================
-- M3 - Bo 22 Truy Van Nghiep Vu & Phan Tich SQL (PostgreSQL 16)
-- De tai: DT11* - He thong Tuyen dung & Tim kiem Viec lam Cong nghe
-- Phu trach: Vu Khanh Vy (Issue #7)
--
-- Bao phu day du cac ky thuat SQL theo yeu cau:
--   - Nhom A (Q01-Q05): JOIN nhieu bang (3-5 bang) & LEFT OUTER JOIN
--   - Nhom B (Q06-Q09): GROUP BY + HAVING & tong hop nghiep vu
--   - Nhom C (Q10-Q12): Truy van con tuong quan (Correlated Subquery)
--   - Nhom D (Q13-Q15): CTE thuong & CTE De quy (WITH RECURSIVE)
--   - Nhom E (Q16-Q20): Window Functions & doi chieu thongkedichvu.java
--   - Nhom F (Q21-Q22): Phep chia quan he / NOT EXISTS
-- ==============================================================================


-- ==============================================================================
-- NHOM A: JOIN NHIEU BANG (3-5 BANG) & OUTER JOIN
-- ==============================================================================

-- Q01: Liet ke cac tin dang tuyen kem ten cong ty, danh muc nganh, nguoi dang
-- va so luong ky nang yeu cau (JOIN 4 bang + LEFT OUTER JOIN 2 bang).
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    COALESCE(dm.tendanhmuc, 'Chưa phân ngành') AS danhmucnganh,
    u.hovaten AS nguoidangtin,
    v.diadiem,
    v.capbac,
    v.luongtoithieu,
    v.luongtoida,
    COUNT(DISTINCT vk.makynang) AS sokynangyeucau
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
JOIN nguoidung u ON u.manguoidung = v.manguoidang
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
WHERE v.trangthai = 'dangtuyen'
GROUP BY v.mavieclam, v.tieude, c.tencongty, dm.tendanhmuc, u.hovaten, v.diadiem, v.capbac, v.luongtoithieu, v.luongtoida
ORDER BY v.ngaytao DESC
LIMIT 50;

-- Q02: Danh sach ho so ung tuyen chi tiet kem thong tin ung vien, vi tri,
-- cong ty va lich phong van gan nhat neu co (JOIN 4 bang + LEFT OUTER JOIN).
SELECT
    d.madonungtuyen,
    uv.hovaten AS tenungvien,
    uv.email,
    v.tieude AS vitrituyendung,
    c.tencongty,
    d.tieudecv AS cvsnapshot,
    d.trangthai AS trangthaidon,
    lp.thoigian AS lichphongvan,
    lp.hinhthuc AS hinhthucphongvan,
    lp.trangthai AS trangthaiphongvan
FROM donungtuyen d
JOIN nguoidung uv ON uv.manguoidung = d.manguoidung
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN congty c ON c.macongty = v.macongty
LEFT OUTER JOIN lichphongvan lp ON lp.madonungtuyen = d.madonungtuyen
ORDER BY d.ngaytao DESC
LIMIT 50;

-- Q03: Tim cac tin dang tuyen hien chua co ung vien nao nop don (LEFT OUTER JOIN)
-- de HR hoac Admin de xuat day top / dieu chinh mo ta.
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    v.diadiem,
    v.capbac,
    v.hannop,
    v.ngaytao
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
LEFT OUTER JOIN donungtuyen d ON d.mavieclam = v.mavieclam
WHERE v.trangthai = 'dangtuyen'
  AND d.madonungtuyen IS NULL
ORDER BY v.ngaytao ASC;

-- Q04: Tim cac ung vien da tao ho so CV nhung chua tung ung tuyen bat ky tin nao
-- (LEFT OUTER JOIN giua nguoidung, hosocv, hosoungvien va donungtuyen).
SELECT
    u.manguoidung,
    u.hovaten,
    u.email,
    hs.chucdanhmongmuon,
    COUNT(cv.mahosocv) AS sohocv
FROM nguoidung u
JOIN vaitro vt ON vt.mavaitro = u.mavaitro
JOIN hosocv cv ON cv.manguoidung = u.manguoidung
LEFT JOIN hosoungvien hs ON hs.manguoidung = u.manguoidung
LEFT OUTER JOIN donungtuyen d ON d.manguoidung = u.manguoidung
WHERE vt.tenvaitro = 'ungvien'
  AND u.trangthai = 'hoatdong'
  AND d.madonungtuyen IS NULL
GROUP BY u.manguoidung, u.hovaten, u.email, hs.chucdanhmongmuon
ORDER BY u.manguoidung ASC;

-- Q05: Liet ke cac ky nang trong tu dien chua gan voi tin dang tuyen nao
-- (LEFT OUTER JOIN phuc vu ra soat tu dien ky nang).
SELECT
    k.makynang,
    k.tenkynang,
    k.nhomkynang
FROM kynang k
LEFT OUTER JOIN vieclamkynang vk ON vk.makynang = k.makynang
LEFT OUTER JOIN vieclam v ON v.mavieclam = vk.mavieclam AND v.trangthai = 'dangtuyen'
GROUP BY k.makynang, k.tenkynang, k.nhomkynang
HAVING COUNT(v.mavieclam) = 0
ORDER BY k.nhomkynang, k.tenkynang;


-- ==============================================================================
-- NHOM B: GROUP BY + HAVING & TONG HOP NGHIEP VU
-- ==============================================================================

-- Q06: Thong ke hieu suat tuyen dung theo tung cong ty da duyet co tu 2 tin
-- tro len: tong tin, so tin dang tuyen, muc luong toi da TB, tong don nhan duoc.
SELECT
    c.macongty,
    c.tencongty,
    c.thanhpho,
    COUNT(DISTINCT v.mavieclam) AS tongtin,
    COUNT(DISTINCT v.mavieclam) FILTER (WHERE v.trangthai = 'dangtuyen') AS tindangtuyen,
    ROUND(AVG(v.luongtoida), 0) AS luongtoidatrungbinh,
    COUNT(DISTINCT d.madonungtuyen) AS tongdonungtuyen,
    COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS sotrangthaichungtuyen
FROM congty c
JOIN vieclam v ON v.macongty = c.macongty
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
WHERE c.trangthai = 'daduyet'
GROUP BY c.macongty, c.tencongty, c.thanhpho
HAVING COUNT(DISTINCT v.mavieclam) >= 2
ORDER BY tongdonungtuyen DESC, tongtin DESC;

-- Q07: Phan bo nhu cau tuyen dung va muc luong theo dia diem va cap bac
-- cho cac nhom co it nhat 2 tin dang tuyen (GROUP BY + HAVING).
SELECT
    v.diadiem,
    v.capbac,
    COUNT(*) AS sotin,
    SUM(v.soluongtuyen) AS tongchitieu,
    ROUND(AVG(v.luongtoithieu), 0) AS luongmin_tb,
    ROUND(AVG(v.luongtoida), 0) AS luongmax_tb
FROM vieclam v
WHERE v.trangthai = 'dangtuyen'
GROUP BY v.diadiem, v.capbac
HAVING COUNT(*) >= 2
ORDER BY v.diadiem ASC, luongmax_tb DESC;

-- Q08: Danh sach ung vien tich cuc (nop >= 2 don) kem ty le lot vao vong
-- phong van tro len (GROUP BY + HAVING).
SELECT
    u.manguoidung,
    u.hovaten,
    u.email,
    COUNT(d.madonungtuyen) AS tongdon,
    COUNT(d.madonungtuyen) FILTER (
        WHERE d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')
    ) AS sodondatphongvan,
    ROUND(
        COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')) * 100.0
        / NULLIF(COUNT(d.madonungtuyen), 0),
        2
    ) AS tylephongvan_phantram
FROM nguoidung u
JOIN donungtuyen d ON d.manguoidung = u.manguoidung
GROUP BY u.manguoidung, u.hovaten, u.email
HAVING COUNT(d.madonungtuyen) >= 2
ORDER BY sodondatphongvan DESC, tongdon DESC
LIMIT 50;

-- Q09: Kiem soat ty le lap day chi tieu cac tin tuyen dung da co it nhat 1
-- ung vien trung tuyen (GROUP BY + HAVING).
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    v.soluongtuyen AS chitieu,
    COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS datrungtuyen,
    ROUND(
        COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') * 100.0
        / NULLIF(v.soluongtuyen, 0),
        2
    ) AS tylelapday_phantram
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
JOIN donungtuyen d ON d.mavieclam = v.mavieclam
GROUP BY v.mavieclam, v.tieude, c.tencongty, v.soluongtuyen
HAVING COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') >= 1
ORDER BY tylelapday_phantram DESC, datrungtuyen DESC
LIMIT 50;


-- ==============================================================================
-- NHOM C: TRUY VAN CON TUONG QUAN (CORRELATED SUBQUERY)
-- ==============================================================================

-- Q10: Tim cac tin dang tuyen co muc luong toi da cao hon muc luong toi da
-- trung binh cua chinh dia diem (thanh pho) do (Correlated Subquery).
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    v.diadiem,
    v.capbac,
    v.luongtoida
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
WHERE v.trangthai = 'dangtuyen'
  AND v.luongtoida > (
      SELECT AVG(v2.luongtoida)
      FROM vieclam v2
      WHERE v2.trangthai = 'dangtuyen'
        AND v2.diadiem = v.diadiem
  )
ORDER BY v.diadiem, v.luongtoida DESC
LIMIT 50;

-- Q11: Voi moi tin tuyen dung da co don, lay thong tin don ung tuyen moi nhat
-- theo ngaytao bang truy van con tuong quan (Correlated Subquery).
SELECT
    v.mavieclam,
    v.tieude,
    d.madonungtuyen,
    u.hovaten AS ungvienmoinhat,
    d.trangthai,
    d.ngaytao AS thoigiannop
FROM donungtuyen d
JOIN vieclam v ON v.mavieclam = d.mavieclam
JOIN nguoidung u ON u.manguoidung = d.manguoidung
WHERE d.ngaytao = (
    SELECT MAX(d2.ngaytao)
    FROM donungtuyen d2
    WHERE d2.mavieclam = d.mavieclam
)
ORDER BY d.ngaytao DESC
LIMIT 50;

-- Q12: Tim cac cong ty co ty le don duoc moi phong van tro len cao hon
-- ty le trung binh toan he thong (Correlated / Scalar Subquery).
SELECT
    c.macongty,
    c.tencongty,
    COUNT(d.madonungtuyen) AS tongdon,
    ROUND(
        COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')) * 100.0
        / NULLIF(COUNT(d.madonungtuyen), 0),
        2
    ) AS tylephongvancongty
FROM congty c
JOIN vieclam v ON v.macongty = c.macongty
JOIN donungtuyen d ON d.mavieclam = v.mavieclam
GROUP BY c.macongty, c.tencongty
HAVING (
    COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')) * 100.0
    / NULLIF(COUNT(d.madonungtuyen), 0)
) > (
    SELECT
        COUNT(*) FILTER (WHERE d_all.trangthai IN ('phongvan', 'denghi', 'trungtuyen')) * 100.0
        / NULLIF(COUNT(*), 0)
    FROM donungtuyen d_all
)
ORDER BY tylephongvancongty DESC;


-- ==============================================================================
-- NHOM D: CTE THUONG & CTE DE QUY (WITH RECURSIVE)
-- ==============================================================================

-- Q13 [CTE DE QUY]: Duyet toan bo cay phan cap danhmucnganh (3 cap),
-- dung duong dan phan cap va thong ke tong tin dang tuyen gom ca danh muc con.
WITH RECURSIVE caynganh AS (
    -- Neo de quy: danh muc goc (madanhmuccha IS NULL)
    SELECT
        madanhmuc,
        tendanhmuc,
        madanhmuccha,
        1 AS capdo,
        tendanhmuc::TEXT AS duongdan,
        ARRAY[madanhmuc] AS nhanhcha
    FROM danhmucnganh
    WHERE madanhmuccha IS NULL

    UNION ALL

    -- Buoc de quy: noi cac danh muc con truc tiep
    SELECT
        dm.madanhmuc,
        dm.tendanhmuc,
        dm.madanhmuccha,
        c.capdo + 1,
        c.duongdan || ' > ' || dm.tendanhmuc,
        c.nhanhcha || dm.madanhmuc
    FROM danhmucnganh dm
    JOIN caynganh c ON c.madanhmuc = dm.madanhmuccha
    WHERE NOT (dm.madanhmuc = ANY(c.nhanhcha))
),
anhxacon AS (
    -- Moi nut cha bao gom chinh no va tat ca nut con chau trong nhanh
    SELECT
        cha.madanhmuc AS madanhmuc_goc,
        con.madanhmuc AS madanhmuc_con
    FROM caynganh cha
    JOIN caynganh con ON cha.madanhmuc = ANY(con.nhanhcha)
)
SELECT
    c.madanhmuc,
    REPEAT('  ', c.capdo - 1) || c.tendanhmuc AS tendanhmuc_thutle,
    c.capdo,
    c.duongdan,
    COUNT(v.mavieclam) FILTER (WHERE v.trangthai = 'dangtuyen') AS sotindangtuyen_gomcon,
    ROUND(AVG(v.luongtoida) FILTER (WHERE v.trangthai = 'dangtuyen'), 0) AS luongmax_trungbinh
FROM caynganh c
LEFT JOIN anhxacon ax ON ax.madanhmuc_goc = c.madanhmuc
LEFT JOIN vieclam v ON v.madanhmuc = ax.madanhmuc_con
GROUP BY c.madanhmuc, c.tendanhmuc, c.capdo, c.duongdan
ORDER BY c.duongdan;

-- Q14 [Multi-CTE]: Phan tich thoi gian phan hoi dau tien cua nha tuyen dung
-- tinh tu luc ung vien nop don toi khi chuyen sang trang thai ke tiep.
WITH buocdautien AS (
    SELECT
        ls.madonungtuyen,
        MIN(ls.ngaytao) AS thoigianphanhoi
    FROM lichsutrangthai ls
    WHERE ls.trangthaicu IS NOT NULL
    GROUP BY ls.madonungtuyen
),
thoigianxuly AS (
    SELECT
        c.macongty,
        c.tencongty,
        EXTRACT(EPOCH FROM (b.thoigianphanhoi - d.ngaytao)) / 3600.0 AS sogiophanhoi
    FROM donungtuyen d
    JOIN buocdautien b ON b.madonungtuyen = d.madonungtuyen
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    JOIN congty c ON c.macongty = v.macongty
    WHERE b.thoigianphanhoi >= d.ngaytao
)
SELECT
    macongty,
    tencongty,
    COUNT(*) AS sodondaphanhoi,
    ROUND(AVG(sogiophanhoi)::NUMERIC, 2) AS trungbinh_gio_phanhoi,
    ROUND(MAX(sogiophanhoi)::NUMERIC, 2) AS chamnhat_gio
FROM thoigianxuly
GROUP BY macongty, tencongty
ORDER BY trungbinh_gio_phanhoi ASC;

-- Q15 [CTE]: Giam sat suc khoe bang sukienoutbox (Transactional Outbox)
-- theo loai su kien, trang thai va danh sach su kien bi thu lai cao.
WITH thongke_outbox AS (
    SELECT
        loaisukien,
        trangthai,
        COUNT(*) AS sosukien,
        MAX(solanthulai) AS solanthulaimax,
        MAX(ngaytao) AS sukienmoinhat
    FROM sukienoutbox
    GROUP BY loaisukien, trangthai
)
SELECT
    loaisukien,
    trangthai,
    sosukien,
    solanthulaimax,
    sukienmoinhat
FROM thongke_outbox
ORDER BY loaisukien, trangthai;


-- ==============================================================================
-- NHOM E: WINDOW FUNCTIONS & DOI CHIEU TRONG BACKEND (thongkedichvu.java)
-- ==============================================================================

-- Q16 [Doi chieu thongkedichvu.laytopkynang]: Top 10 ky nang duoc yeu cau
-- nhieu nhat kem xep hang RANK() OVER va ty le phan tram SUM() OVER ().
SELECT
    k.tenkynang,
    k.nhomkynang,
    COUNT(vk.mavieclam) AS soluongtin,
    RANK() OVER (ORDER BY COUNT(vk.mavieclam) DESC, k.tenkynang ASC) AS thuhang,
    ROUND(
        COUNT(vk.mavieclam) * 100.0
        / NULLIF(SUM(COUNT(vk.mavieclam)) OVER (), 0),
        2
    ) AS tylephantram
FROM kynang k
JOIN vieclamkynang vk ON k.makynang = vk.makynang
JOIN vieclam v ON vk.mavieclam = v.mavieclam
GROUP BY k.makynang, k.tenkynang, k.nhomkynang
ORDER BY soluongtin DESC, k.tenkynang ASC
LIMIT 10;

-- Q17 [Doi chieu thongkedichvu.laydontheongay]: So don ung tuyen theo ngay,
-- tong tich luy SUM() OVER va bien dong so voi ngay truoc bang LAG().
WITH thongkengay AS (
    SELECT
        DATE(d.ngaytao) AS ngay,
        COUNT(d.madonungtuyen) AS sodon
    FROM donungtuyen d
    GROUP BY DATE(d.ngaytao)
)
SELECT
    TO_CHAR(ngay, 'YYYY-MM-DD') AS ngaychuoi,
    sodon,
    SUM(sodon) OVER (ORDER BY ngay ASC) AS tongtichluy,
    sodon - COALESCE(LAG(sodon) OVER (ORDER BY ngay ASC), 0) AS chenhlech
FROM thongkengay
ORDER BY ngay ASC;

-- Q18 [Doi chieu thongkedichvu.laychuyendoivong]: Pheu chuyen doi 5 vong
-- tuyen dung su dung FIRST_VALUE() OVER va LAG() OVER.
WITH cacvong AS (
    SELECT 1 AS thutu, 'danop' AS mavong, 'Đã nộp hồ sơ' AS tenvong
    UNION ALL SELECT 2, 'daxem', 'Đã xem CV'
    UNION ALL SELECT 3, 'phongvan', 'Phỏng vấn'
    UNION ALL SELECT 4, 'denghi', 'Đề nghị nhận việc'
    UNION ALL SELECT 5, 'trungtuyen', 'Trúng tuyển'
),
lichsudat AS (
    SELECT DISTINCT
        d.madonungtuyen,
        CASE
            WHEN ls.trangthaimoi = 'trungtuyen' OR d.trangthai = 'trungtuyen' THEN 5
            WHEN ls.trangthaimoi = 'denghi' OR d.trangthai = 'denghi' THEN 4
            WHEN ls.trangthaimoi = 'phongvan' OR d.trangthai = 'phongvan' THEN 3
            WHEN ls.trangthaimoi = 'daxem' OR d.trangthai = 'daxem' THEN 2
            ELSE 1
        END AS mucdatduoc
    FROM donungtuyen d
    LEFT JOIN lichsutrangthai ls ON ls.madonungtuyen = d.madonungtuyen
),
mucmax AS (
    SELECT madonungtuyen, MAX(mucdatduoc) AS muctoida
    FROM lichsudat
    GROUP BY madonungtuyen
),
solieuvong AS (
    SELECT
        c.thutu,
        c.mavong,
        c.tenvong,
        COUNT(m.madonungtuyen) AS sodon
    FROM cacvong c
    LEFT JOIN mucmax m ON m.muctoida >= c.thutu
    GROUP BY c.thutu, c.mavong, c.tenvong
)
SELECT
    thutu,
    mavong,
    tenvong,
    sodon,
    ROUND(sodon * 100.0 / NULLIF(FIRST_VALUE(sodon) OVER (ORDER BY thutu ASC), 0), 2) AS tyletong,
    ROUND(sodon * 100.0 / NULLIF(LAG(sodon) OVER (ORDER BY thutu ASC), 0), 2) AS tylebuoctruoc
FROM solieuvong
ORDER BY thutu ASC;

-- Q19 [Window Function]: Xep hang Top 3 tin tuyen dung co muc luong toi da
-- cao nhat tai moi dia diem lam viec bang DENSE_RANK() PARTITION BY diadiem.
WITH xephang_diadiem AS (
    SELECT
        v.diadiem,
        v.mavieclam,
        v.tieude,
        c.tencongty,
        v.luongtoithieu,
        v.luongtoida,
        DENSE_RANK() OVER (
            PARTITION BY v.diadiem
            ORDER BY v.luongtoida DESC, v.luongtoithieu DESC, v.mavieclam ASC
        ) AS hangtrongkhuvuc
    FROM vieclam v
    JOIN congty c ON c.macongty = v.macongty
    WHERE v.trangthai = 'dangtuyen'
)
SELECT *
FROM xephang_diadiem
WHERE hangtrongkhuvuc <= 3
ORDER BY diadiem ASC, hangtrongkhuvuc ASC;

-- Q20 [Window Function]: Theo doi thoi gian cho giua cac lan chuyen trang thai
-- tren tung don ung tuyen bang LAG() PARTITION BY madonungtuyen.
SELECT
    ls.madonungtuyen,
    ls.trangthaicu,
    ls.trangthaimoi,
    ls.ngaytao AS thoigianchuyen,
    ROUND(
        EXTRACT(EPOCH FROM (
            ls.ngaytao - LAG(ls.ngaytao) OVER (
                PARTITION BY ls.madonungtuyen
                ORDER BY ls.ngaytao ASC, ls.malichsu ASC
            )
        )) / 3600.0,
        2
    ) AS sogio_tu_buoctruoc
FROM lichsutrangthai ls
ORDER BY ls.madonungtuyen ASC, ls.ngaytao ASC, ls.malichsu ASC
LIMIT 100;


-- ==============================================================================
-- NHOM F: PHEP CHIA QUAN HE & NOT EXISTS
-- ==============================================================================

-- Q21 [Phep chia quan he bang 2 lan NOT EXISTS]: Tim cac tin dang tuyen yeu cau
-- DONG THOI TAT CA ky nang trong bo chuan Backend ('Java', 'Spring Boot', 'PostgreSQL').
SELECT
    v.mavieclam,
    v.tieude,
    c.tencongty,
    v.diadiem,
    v.luongtoida
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
WHERE v.trangthai = 'dangtuyen'
  AND NOT EXISTS (
      SELECT 1
      FROM kynang k
      WHERE k.tenkynang IN ('Java', 'Spring Boot', 'PostgreSQL')
        AND NOT EXISTS (
            SELECT 1
            FROM vieclamkynang vk
            WHERE vk.mavieclam = v.mavieclam
              AND vk.makynang = k.makynang
        )
  )
ORDER BY v.luongtoida DESC, v.mavieclam ASC;

-- Q22 [Phep chia quan he & NOT EXISTS]:
-- (a) Tim cac ung vien da nop don vao TAT CA tin dang tuyen thuoc cong ty macongty = 1.
SELECT
    u.manguoidung,
    u.hovaten,
    u.email
FROM nguoidung u
JOIN vaitro vt ON vt.mavaitro = u.mavaitro
WHERE vt.tenvaitro = 'ungvien'
  AND EXISTS (
      SELECT 1 FROM vieclam vx
      WHERE vx.macongty = 1 AND vx.trangthai = 'dangtuyen'
  )
  AND NOT EXISTS (
      SELECT 1
      FROM vieclam v
      WHERE v.macongty = 1
        AND v.trangthai = 'dangtuyen'
        AND NOT EXISTS (
            SELECT 1
            FROM donungtuyen d
            WHERE d.mavieclam = v.mavieclam
              AND d.manguoidung = u.manguoidung
        )
  )
ORDER BY u.manguoidung;

-- (b) Tim cac ung vien co tu 3 nam kinh nghiem tro len va chua tung bi tu choi
-- o bat ky don ung tuyen nao (NOT EXISTS).
SELECT
    u.manguoidung,
    u.hovaten,
    hs.chucdanhmongmuon,
    hs.sonamkinhnghiem,
    COUNT(d.madonungtuyen) AS sodondanop
FROM nguoidung u
JOIN hosoungvien hs ON hs.manguoidung = u.manguoidung
JOIN donungtuyen d ON d.manguoidung = u.manguoidung
WHERE hs.sonamkinhnghiem >= 3
  AND NOT EXISTS (
      SELECT 1
      FROM donungtuyen d_tuchoi
      WHERE d_tuchoi.manguoidung = u.manguoidung
        AND d_tuchoi.trangthai = 'tuchoi'
  )
GROUP BY u.manguoidung, u.hovaten, hs.chucdanhmongmuon, hs.sonamkinhnghiem
ORDER BY hs.sonamkinhnghiem DESC, sodondanop DESC
LIMIT 50;
