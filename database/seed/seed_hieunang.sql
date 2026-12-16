-- ==============================================================================
-- M3 - Script Sinh Du Lieu Mau Phuc Vu Do Hieu Nang & Truy Van (PostgreSQL 16)
-- De tai: DT11* - He thong Tuyen dung & Tim kiem Viec lam Cong nghe
-- Phu trach: Vu Khanh Vy (Issue #7)
--
-- Dac diem:
--   1. Chay lai duoc nhieu lan (Idempotent): don sach du lieu nhan tao tu lan
--      chay truoc nhung GIU NGUYEN du lieu co so tu V2/V5/V6.
--   2. Du lieu tieng Viet gia lap hoan toan, khong chua thong tin ca nhan that.
--   3. Tuan thu toan bo PK, FK, UNIQUE, NOT NULL va CHECK cua V1-V6.
--   4. Quy mo sinh moi:
--        - 500 ung vien (nguoidung + hosoungvien + hosocv)
--        - 300 tin tuyen dung (vieclam) + ~900 lien ket vieclamkynang
--        - 12.000 don ung tuyen (vuot nguong >= 10.000 dong)
--        - ~26.000 dong lichsutrangthai + 3.500 lichphongvan + 3.000 viecdaluu
--        - 120.000 thong bao (vuot nguong >= 100.000 dong)
-- ==============================================================================

BEGIN;

-- 0. Dong bo sequence truoc khi chen de tranh xung dot khoa chinh voi V2/V5/V6
SELECT setval('nguoidung_manguoidung_seq', COALESCE((SELECT MAX(manguoidung) FROM nguoidung), 1));
SELECT setval('congty_macongty_seq', COALESCE((SELECT MAX(macongty) FROM congty), 1));
SELECT setval('vieclam_mavieclam_seq', COALESCE((SELECT MAX(mavieclam) FROM vieclam), 1));
SELECT setval('hosocv_mahosocv_seq', COALESCE((SELECT MAX(mahosocv) FROM hosocv), 1));
SELECT setval('donungtuyen_madonungtuyen_seq', COALESCE((SELECT MAX(madonungtuyen) FROM donungtuyen), 1));
SELECT setval('lichsutrangthai_malichsu_seq', COALESCE((SELECT MAX(malichsu) FROM lichsutrangthai), 1));
SELECT setval('lichphongvan_malichphongvan_seq', COALESCE((SELECT MAX(malichphongvan) FROM lichphongvan), 1));
SELECT setval('thongbao_mathongbao_seq', COALESCE((SELECT MAX(mathongbao) FROM thongbao), 1));

-- 1. Don sach du lieu sinh nhan tao cua lan chay truoc (Idempotent cleanup)
DELETE FROM thongbao
WHERE tieude LIKE '[HieuNang]%';

DELETE FROM vieclam
WHERE tieude LIKE '[HieuNang]%';

DELETE FROM nguoidung
WHERE email LIKE 'seed_uv_%@demo.dt11jobs.vn';

-- 2. Sinh 500 tai khoan ung vien gia lap tieng Viet
WITH ho AS (
    SELECT ARRAY[
        'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng',
        'Huỳnh', 'Phan', 'Vũ', 'Đặng', 'Bùi'
    ] AS ds
),
dem AS (
    SELECT ARRAY[
        'Minh', 'Quốc', 'Gia', 'Thanh', 'Thảo',
        'Ngọc', 'Đức', 'Anh', 'Khánh', 'Hải'
    ] AS ds
),
ten AS (
    SELECT ARRAY[
        'An', 'Bảo', 'Châu', 'Dũng', 'Hà',
        'Huy', 'Linh', 'Long', 'Nam', 'Trang'
    ] AS ds
)
INSERT INTO nguoidung (hovaten, email, matkhau, sodienthoai, mavaitro, trangthai, ngaytao, ngaycapnhat)
SELECT
    ho.ds[1 + ((i - 1) % 10)] || ' ' || dem.ds[1 + (((i - 1) / 10) % 10)] || ' ' || ten.ds[1 + (((i - 1) / 100) % 10)],
    'seed_uv_' || LPAD(i::TEXT, 4, '0') || '@demo.dt11jobs.vn',
    '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba',
    '098' || LPAD((1000000 + i)::TEXT, 7, '0'),
    3,
    CASE WHEN i % 25 = 0 THEN 'bikhoa' ELSE 'hoatdong' END,
    CURRENT_TIMESTAMP - ((30 + (i % 150)) || ' days')::INTERVAL,
    CURRENT_TIMESTAMP - ((i % 30) || ' days')::INTERVAL
FROM generate_series(1, 500) AS gs(i)
CROSS JOIN ho
CROSS JOIN dem
CROSS JOIN ten;

-- 3. Sinh 500 ho so mo rong ung vien (quan he 1-1 voi nguoidung)
WITH uv AS (
    SELECT
        manguoidung,
        ROW_NUMBER() OVER (ORDER BY manguoidung) AS idx
    FROM nguoidung
    WHERE email LIKE 'seed_uv_%@demo.dt11jobs.vn'
),
chucdanh AS (
    SELECT ARRAY[
        'Lập trình viên Java Backend',
        'Kỹ sư Frontend React TypeScript',
        'Kỹ sư Dữ liệu & PostgreSQL',
        'Kỹ sư DevOps Kubernetes',
        'Lập trình viên Fullstack Spring & React',
        'Kỹ sư Tìm kiếm Elasticsearch'
    ] AS ds
),
trangthai_tv AS (
    SELECT ARRAY['sansang', 'dangtimhieu', 'tamngung'] AS ds
)
INSERT INTO hosoungvien (
    manguoidung, chucdanhmongmuon, sonamkinhnghiem,
    mucluongmongmuon, trangthaitimviec, gioithieubanthan, ngaycapnhat
)
SELECT
    uv.manguoidung,
    chucdanh.ds[1 + ((uv.idx - 1) % 6)],
    (uv.idx % 8),
    12000000 + ((uv.idx % 12) * 3000000),
    trangthai_tv.ds[1 + ((uv.idx - 1) % 3)],
    'Hồ sơ ứng viên mô phỏng phục vụ kiểm thử hiệu năng và truy vấn phân tích trên hệ thống DT11Jobs.',
    CURRENT_TIMESTAMP - ((uv.idx % 20) || ' days')::INTERVAL
FROM uv
CROSS JOIN chucdanh
CROSS JOIN trangthai_tv;

-- 4. Sinh 500 ho so CV mac dinh tuong ung cho 500 ung vien gia lap
WITH uv AS (
    SELECT
        manguoidung,
        hovaten,
        ROW_NUMBER() OVER (ORDER BY manguoidung) AS idx
    FROM nguoidung
    WHERE email LIKE 'seed_uv_%@demo.dt11jobs.vn'
)
INSERT INTO hosocv (
    manguoidung, tieudecv, duongdancv, tomtat,
    kynangcanhan, kinhnghiem, macdinh, ngaytao
)
SELECT
    uv.manguoidung,
    'CV Chuyên môn CNTT #' || uv.idx || ' - ' || uv.hovaten,
    'https://storage.jobportal.vn/cv/demo/seed-cv-' || LPAD(uv.idx::TEXT, 4, '0') || '.pdf',
    'Kỹ sư phần mềm có nền tảng vững về CSDL quan hệ PostgreSQL, Java Spring Boot và React TypeScript.',
    CASE (uv.idx % 4)
        WHEN 0 THEN 'Java, Spring Boot, PostgreSQL, Docker'
        WHEN 1 THEN 'React, TypeScript, Tailwind CSS, Git'
        WHEN 2 THEN 'PostgreSQL, Elasticsearch, Python, SQL'
        ELSE 'Node.js, TypeScript, AWS, Kubernetes'
    END,
    'Tham gia các dự án thương mại điện tử, tài chính số và hệ thống tuyển dụng trực tuyến.',
    TRUE,
    CURRENT_TIMESTAMP - ((10 + (uv.idx % 60)) || ' days')::INTERVAL
FROM uv;

-- 5. Sinh 300 tin tuyen dung gia lap cho cac cong ty da duyet
WITH cty AS (
    SELECT
        macongty,
        manguoidung AS manguoidang,
        ROW_NUMBER() OVER (ORDER BY macongty) AS rn,
        COUNT(*) OVER () AS tongcty
    FROM congty
    WHERE trangthai = 'daduyet'
),
dm AS (
    SELECT
        madanhmuc,
        ROW_NUMBER() OVER (ORDER BY madanhmuc) AS rn,
        COUNT(*) OVER () AS tongdm
    FROM danhmucnganh
    WHERE madanhmuccha IS NOT NULL
),
vitri AS (
    SELECT ARRAY[
        'Lập trình viên Java Spring Boot',
        'Kỹ sư Frontend React TypeScript',
        'Kỹ sư Dữ liệu PostgreSQL',
        'Kỹ sư Tìm kiếm Elasticsearch',
        'Lập trình viên Fullstack Web',
        'Kỹ sư DevOps Docker Kubernetes',
        'Chuyên viên Phân tích Nghiệp vụ IT',
        'Kỹ sư An toàn thông tin & Cloud'
    ] AS ds
),
diadiem_ds AS (
    SELECT ARRAY['Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Hải Phòng', 'Cần Thơ'] AS ds
),
capbac_ds AS (
    SELECT ARRAY['thuctapsinh', 'fresher', 'junior', 'middle', 'senior', 'truongnhom'] AS ds
),
hinhthuc_ds AS (
    SELECT ARRAY['toanthoigian', 'banthoigian', 'tuxa', 'ketnoi'] AS ds
)
INSERT INTO vieclam (
    macongty, manguoidang, madanhmuc, tieude, mota, yeucau, quyenloi,
    luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec,
    soluongtuyen, hannop, trangthai, ngaytao, ngaycapnhat
)
SELECT
    cty.macongty,
    cty.manguoidang,
    dm.madanhmuc,
    '[HieuNang] ' || vitri.ds[1 + ((j - 1) % 8)] || ' - Đợt #' || LPAD(j::TEXT, 3, '0'),
    'Phát triển và tối ưu các dịch vụ lõi sử dụng PostgreSQL 16, Elasticsearch 8.15 và kiến trúc hướng sự kiện.',
    'Nắm vững SQL, chuẩn hóa CSDL, tối ưu chỉ mục và kỹ năng làm việc nhóm qua Git.',
    'Lương tháng 13, bảo hiểm sức khỏe toàn diện và cơ hội đào tạo chuyên sâu.',
    (10 + ((j - 1) % 10) * 3) * 1000000::BIGINT,
    (18 + ((j - 1) % 10) * 4) * 1000000::BIGINT,
    diadiem_ds.ds[1 + ((j - 1) % 5)],
    capbac_ds.ds[1 + ((j - 1) % 6)],
    hinhthuc_ds.ds[1 + ((j - 1) % 4)],
    10,
    (CURRENT_DATE + (15 + (j % 45))),
    CASE
        WHEN j % 20 = 0 THEN 'choduyet'
        WHEN j % 7 = 0 THEN 'dadong'
        ELSE 'dangtuyen'
    END,
    CURRENT_TIMESTAMP - ((j % 90) || ' days')::INTERVAL,
    CURRENT_TIMESTAMP - ((j % 15) || ' days')::INTERVAL
FROM generate_series(1, 300) AS gs(j)
JOIN cty ON cty.rn = 1 + ((gs.j - 1) % cty.tongcty)
LEFT JOIN dm ON dm.rn = 1 + ((gs.j - 1) % dm.tongdm)
CROSS JOIN vitri
CROSS JOIN diadiem_ds
CROSS JOIN capbac_ds
CROSS JOIN hinhthuc_ds;

-- Gan 3 ky nang cho moi tin tuyen dung gia lap (~900 ban ghi vieclamkynang)
WITH vl AS (
    SELECT
        mavieclam,
        ROW_NUMBER() OVER (ORDER BY mavieclam) AS vl_idx
    FROM vieclam
    WHERE tieude LIKE '[HieuNang]%'
),
kn AS (
    SELECT
        makynang,
        ROW_NUMBER() OVER (ORDER BY makynang) AS rn,
        COUNT(*) OVER () AS tongkn
    FROM kynang
)
INSERT INTO vieclamkynang (mavieclam, makynang)
SELECT
    vl.mavieclam,
    kn.makynang
FROM vl
CROSS JOIN generate_series(0, 2) AS off(k)
JOIN kn ON kn.rn = 1 + (((vl.vl_idx - 1) * 3 + off.k) % kn.tongkn)
ON CONFLICT DO NOTHING;

-- 6. Sinh 12.000 don ung tuyen (500 ung vien x 24 tin khac nhau = 12.000 dong)
-- Moi (mavieclam, manguoidung) la duy nhat; toi da 2 don 'trungtuyen' / tin (<= soluongtuyen = 10)
WITH uv AS (
    SELECT
        n.manguoidung,
        cv.mahosocv,
        cv.tieudecv,
        cv.duongdancv,
        (ROW_NUMBER() OVER (ORDER BY n.manguoidung) - 1) AS uv_idx
    FROM nguoidung n
    JOIN hosocv cv ON cv.manguoidung = n.manguoidung AND cv.macdinh = TRUE
    WHERE n.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
),
vl AS (
    SELECT
        mavieclam,
        (ROW_NUMBER() OVER (ORDER BY mavieclam) - 1) AS vl_idx
    FROM vieclam
    WHERE tieude LIKE '[HieuNang]%'
),
cap_ungtuyen AS (
    SELECT
        vl.mavieclam,
        uv.manguoidung,
        uv.mahosocv,
        uv.tieudecv,
        uv.duongdancv,
        uv.uv_idx,
        k.k,
        CASE
            WHEN k.k = 0 THEN 'trungtuyen'
            WHEN k.k IN (1, 2) THEN 'denghi'
            WHEN k.k IN (3, 4, 5, 6) THEN 'phongvan'
            WHEN k.k IN (7, 8, 9, 10, 11) THEN 'daxem'
            WHEN k.k IN (12, 13, 14) THEN 'tuchoi'
            ELSE 'danop'
        END AS trangthai_moi,
        CURRENT_TIMESTAMP - (((1 + ((uv.uv_idx + k.k) % 60)))::TEXT || ' days')::INTERVAL AS ngaynop
    FROM uv
    CROSS JOIN generate_series(0, 23) AS k(k)
    JOIN vl ON vl.vl_idx = ((uv.uv_idx * 7 + k.k) % 300)
)
INSERT INTO donungtuyen (
    mavieclam, manguoidung, mahosocv, tieudecv, duongdancv,
    thugioithieu, trangthai, ghichunhatuyendung, ngaytao, ngaycapnhat
)
SELECT
    mavieclam,
    manguoidung,
    mahosocv,
    tieudecv,
    duongdancv,
    'Thư ứng tuyển tự động sinh cho kịch bản kiểm thử hiệu năng khối lượng lớn trên DT11Jobs.',
    trangthai_moi,
    CASE
        WHEN trangthai_moi = 'trungtuyen' THEN 'Đạt yêu cầu chuyên môn vòng phỏng vấn kỹ thuật.'
        WHEN trangthai_moi = 'tuchoi' THEN 'Hồ sơ chưa phù hợp với định hướng hiện tại của dự án.'
        ELSE NULL
    END,
    ngaynop,
    ngaynop + INTERVAL '2 days'
FROM cap_ungtuyen;

-- 7. Sinh lich su trang thai cho 12.000 don ung tuyen gia lap (bao gom du cac buoc chuyen)
WITH don AS (
    SELECT
        d.madonungtuyen,
        d.trangthai,
        d.ngaytao,
        v.manguoidang
    FROM donungtuyen d
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    JOIN nguoidung u ON u.manguoidung = d.manguoidung
    WHERE u.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
)
-- Buoc 1: Khoi tao 'danop' cho tat ca 12.000 don
INSERT INTO lichsutrangthai (madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao)
SELECT
    madonungtuyen, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', NULL, ngaytao
FROM don;

-- Buoc 2: 'danop' -> 'daxem'
WITH don AS (
    SELECT d.madonungtuyen, d.trangthai, d.ngaytao, v.manguoidang
    FROM donungtuyen d
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    JOIN nguoidung u ON u.manguoidung = d.manguoidung
    WHERE u.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
      AND d.trangthai IN ('daxem', 'phongvan', 'denghi', 'trungtuyen', 'tuchoi')
)
INSERT INTO lichsutrangthai (madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao)
SELECT
    madonungtuyen, 'danop', 'daxem', 'Nhà tuyển dụng đã xem CV snapshot', manguoidang, ngaytao + INTERVAL '6 hours'
FROM don;

-- Buoc 3: 'daxem' -> 'phongvan'
WITH don AS (
    SELECT d.madonungtuyen, d.trangthai, d.ngaytao, v.manguoidang
    FROM donungtuyen d
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    JOIN nguoidung u ON u.manguoidung = d.manguoidung
    WHERE u.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
      AND d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')
)
INSERT INTO lichsutrangthai (madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao)
SELECT
    madonungtuyen, 'daxem', 'phongvan', 'Mời ứng viên tham gia phỏng vấn chuyên môn', manguoidang, ngaytao + INTERVAL '1 day'
FROM don;

-- Buoc 4: 'phongvan' -> 'denghi' / 'trungtuyen' hoac 'daxem' -> 'tuchoi'
WITH don AS (
    SELECT d.madonungtuyen, d.trangthai, d.ngaytao, v.manguoidang
    FROM donungtuyen d
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    JOIN nguoidung u ON u.manguoidung = d.manguoidung
    WHERE u.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
      AND d.trangthai IN ('denghi', 'trungtuyen', 'tuchoi')
)
INSERT INTO lichsutrangthai (madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao)
SELECT
    madonungtuyen,
    CASE WHEN trangthai = 'tuchoi' THEN 'daxem' ELSE 'phongvan' END,
    trangthai,
    CASE
        WHEN trangthai = 'trungtuyen' THEN 'Chốt ứng viên trúng tuyển chính thức'
        WHEN trangthai = 'denghi' THEN 'Gửi thư đề nghị nhận việc'
        ELSE 'Đóng hồ sơ ở vòng sàng lọc'
    END,
    manguoidang,
    ngaytao + INTERVAL '2 days'
FROM don;

-- 8. Sinh lich phong van (~3.500 dong) cho cac don dat vong phongvan / denghi / trungtuyen
WITH don_pv AS (
    SELECT
        d.madonungtuyen,
        d.trangthai,
        d.ngaytao,
        ROW_NUMBER() OVER (ORDER BY d.madonungtuyen) AS rn
    FROM donungtuyen d
    JOIN nguoidung u ON u.manguoidung = d.manguoidung
    WHERE u.email LIKE 'seed_uv_%@demo.dt11jobs.vn'
      AND d.trangthai IN ('phongvan', 'denghi', 'trungtuyen')
)
INSERT INTO lichphongvan (
    madonungtuyen, thoigian, diadiem, hinhthuc, duongdanphonghop, ghichu, trangthai, ngaytao
)
SELECT
    madonungtuyen,
    ngaytao + INTERVAL '3 days',
    CASE WHEN rn % 3 = 0 THEN 'Văn phòng Công nghệ Tầng 8, Hà Nội' ELSE 'Phòng họp trực tuyến Google Meet' END,
    CASE WHEN rn % 3 = 0 THEN 'tructiep' ELSE 'tructuyen' END,
    CASE WHEN rn % 3 = 0 THEN NULL ELSE 'https://meet.google.com/dt11-demo-' || LPAD(rn::TEXT, 4, '0') END,
    'Phỏng vấn đánh giá kiến thức SQL, thuật toán và thiết kế hệ thống.',
    CASE
        WHEN trangthai IN ('denghi', 'trungtuyen') THEN 'dahoanthanh'
        WHEN rn % 10 = 0 THEN 'dahuy'
        ELSE 'dalenlich'
    END,
    ngaytao + INTERVAL '1 day'
FROM don_pv;

-- 9. Sinh 3.000 ban ghi viecdaluu (500 ung vien x 6 tin)
WITH uv AS (
    SELECT
        manguoidung,
        (ROW_NUMBER() OVER (ORDER BY manguoidung) - 1) AS uv_idx
    FROM nguoidung
    WHERE email LIKE 'seed_uv_%@demo.dt11jobs.vn'
),
vl AS (
    SELECT
        mavieclam,
        (ROW_NUMBER() OVER (ORDER BY mavieclam) - 1) AS vl_idx
    FROM vieclam
    WHERE tieude LIKE '[HieuNang]%'
)
INSERT INTO viecdaluu (manguoidung, mavieclam, ngaytao)
SELECT
    uv.manguoidung,
    vl.mavieclam,
    CURRENT_TIMESTAMP - ((k.k % 20) || ' days')::INTERVAL
FROM uv
CROSS JOIN generate_series(24, 29) AS k(k)
JOIN vl ON vl.vl_idx = ((uv.uv_idx * 7 + k.k) % 300)
ON CONFLICT DO NOTHING;

-- 10. Sinh 120.000 thong bao (vuot nguong >= 100.000 dong phuc vu do hieu nang chi muc)
WITH uv AS (
    SELECT
        manguoidung,
        (ROW_NUMBER() OVER (ORDER BY manguoidung) - 1) AS uv_idx
    FROM nguoidung
    WHERE email LIKE 'seed_uv_%@demo.dt11jobs.vn'
),
loai_tb AS (
    SELECT ARRAY['ungtuyen', 'phongvan', 'hethong', 'duyettin'] AS ds
)
INSERT INTO thongbao (manguoidung, tieude, noidung, loai, dadoc, ngaytao)
SELECT
    uv.manguoidung,
    '[HieuNang] Thông báo hệ thống #' || gs.n,
    'Thông báo mô phỏng số #' || gs.n || ' phục vụ đo hiệu năng chỉ mục composite (manguoidung, dadoc) trên PostgreSQL 16.',
    loai_tb.ds[1 + ((gs.n - 1) % 4)],
    (gs.n % 3 <> 0),
    CURRENT_TIMESTAMP - (((gs.n % 180)::TEXT || ' days'))::INTERVAL - (((gs.n % 1440)::TEXT || ' minutes'))::INTERVAL
FROM generate_series(1, 120000) AS gs(n)
JOIN uv ON uv.uv_idx = ((gs.n - 1) % 500)
CROSS JOIN loai_tb;

-- 11. Dong bo lai toan bo sequence va cap nhat thong ke Planner
SELECT setval('nguoidung_manguoidung_seq', COALESCE((SELECT MAX(manguoidung) FROM nguoidung), 1));
SELECT setval('vieclam_mavieclam_seq', COALESCE((SELECT MAX(mavieclam) FROM vieclam), 1));
SELECT setval('hosocv_mahosocv_seq', COALESCE((SELECT MAX(mahosocv) FROM hosocv), 1));
SELECT setval('donungtuyen_madonungtuyen_seq', COALESCE((SELECT MAX(madonungtuyen) FROM donungtuyen), 1));
SELECT setval('lichsutrangthai_malichsu_seq', COALESCE((SELECT MAX(malichsu) FROM lichsutrangthai), 1));
SELECT setval('lichphongvan_malichphongvan_seq', COALESCE((SELECT MAX(malichphongvan) FROM lichphongvan), 1));
SELECT setval('thongbao_mathongbao_seq', COALESCE((SELECT MAX(mathongbao) FROM thongbao), 1));

ANALYZE;

COMMIT;

-- Kiem tra so luong ban ghi sau khi nap du lieu hieu nang
SELECT 'nguoidung' AS tenbang, COUNT(*) AS sobanghi FROM nguoidung
UNION ALL SELECT 'hosoungvien', COUNT(*) FROM hosoungvien
UNION ALL SELECT 'hosocv', COUNT(*) FROM hosocv
UNION ALL SELECT 'vieclam', COUNT(*) FROM vieclam
UNION ALL SELECT 'vieclamkynang', COUNT(*) FROM vieclamkynang
UNION ALL SELECT 'donungtuyen', COUNT(*) FROM donungtuyen
UNION ALL SELECT 'lichsutrangthai', COUNT(*) FROM lichsutrangthai
UNION ALL SELECT 'lichphongvan', COUNT(*) FROM lichphongvan
UNION ALL SELECT 'viecdaluu', COUNT(*) FROM viecdaluu
UNION ALL SELECT 'thongbao', COUNT(*) FROM thongbao
ORDER BY tenbang;
