-- ==============================================================================
-- M4 - Bo 8 Truy Van SQL Kiem Chung Toan Ven CSDL Sau Sao Luu & Phuc Hoi
-- De tai: DT11* - He thong Tuyen dung & Tim kiem Viec lam Cong nghe (PostgreSQL 16)
-- Phu trach: Le Viet Anh (Issue #12 - M4)
--
-- Muc dich:
--   Chay ngay truoc khi sao luu (pg_dump) va ngay sau khi phuc hoi (pg_restore)
--   de doi chieu 100% do toan ven cua luoc do, du lieu, sequence, doi tuong
--   lap trinh CSDL, chi muc, phan quyen va rang buoc nghiep vu.
--   (Chi chua cau lenh SELECT an toan - khong lam thay doi du lieu san co.)
-- ==============================================================================


-- ==============================================================================
-- VA01: Kiem ke du 17 bang vat ly chuan 3NF trong schema public
-- ==============================================================================
WITH danhsach_chuan (tenbang) AS (
    VALUES
        ('vaitro'), ('nguoidung'), ('hosoungvien'), ('maxacthucmatkhau'),
        ('congty'), ('danhmucnganh'), ('vieclam'), ('kynang'),
        ('vieclamkynang'), ('hosocv'), ('donungtuyen'), ('lichsutrangthai'),
        ('lichphongvan'), ('viecdaluu'), ('thongbao'), ('sukienoutbox'),
        ('nhatkykiemtoan')
)
SELECT
    dc.tenbang,
    CASE WHEN t.table_name IS NOT NULL THEN 'TON_TAI' ELSE 'THIEU_BANG' END AS trangthai
FROM danhsach_chuan dc
LEFT JOIN information_schema.tables t
    ON t.table_schema = 'public'
   AND t.table_type = 'BASE TABLE'
   AND t.table_name = dc.tenbang
ORDER BY dc.tenbang;


-- ==============================================================================
-- VA02: Chup anh so luong ban ghi toan bo 17 bang de doi chieu Truoc / Sau phuc hoi
-- ==============================================================================
SELECT 'congty' AS tenbang, COUNT(*) AS sobanghi FROM congty
UNION ALL SELECT 'danhmucnganh', COUNT(*) FROM danhmucnganh
UNION ALL SELECT 'donungtuyen', COUNT(*) FROM donungtuyen
UNION ALL SELECT 'hosocv', COUNT(*) FROM hosocv
UNION ALL SELECT 'hosoungvien', COUNT(*) FROM hosoungvien
UNION ALL SELECT 'kynang', COUNT(*) FROM kynang
UNION ALL SELECT 'lichphongvan', COUNT(*) FROM lichphongvan
UNION ALL SELECT 'lichsutrangthai', COUNT(*) FROM lichsutrangthai
UNION ALL SELECT 'maxacthucmatkhau', COUNT(*) FROM maxacthucmatkhau
UNION ALL SELECT 'nguoidung', COUNT(*) FROM nguoidung
UNION ALL SELECT 'nhatkykiemtoan', COUNT(*) FROM nhatkykiemtoan
UNION ALL SELECT 'sukienoutbox', COUNT(*) FROM sukienoutbox
UNION ALL SELECT 'thongbao', COUNT(*) FROM thongbao
UNION ALL SELECT 'vaitro', COUNT(*) FROM vaitro
UNION ALL SELECT 'viecdaluu', COUNT(*) FROM viecdaluu
UNION ALL SELECT 'vieclam', COUNT(*) FROM vieclam
UNION ALL SELECT 'vieclamkynang', COUNT(*) FROM vieclamkynang
ORDER BY tenbang;


-- ==============================================================================
-- VA03: Kiem tra lich su Flyway Migration (V1 -> V9) da phuc hoi thanh cong
-- ==============================================================================
SELECT
    installed_rank,
    version,
    description,
    script,
    installed_on,
    success
FROM flyway_schema_history
ORDER BY installed_rank ASC;


-- ==============================================================================
-- VA04: Kiem tra doi tuong lap trinh CSDL (View, Function, Procedure, Trigger)
-- ==============================================================================
SELECT 'VIEW'::TEXT AS loai, table_name::TEXT AS tendoituong, 'public'::TEXT AS bangapdung
FROM information_schema.views
WHERE table_schema = 'public'

UNION ALL

SELECT
    (CASE p.prokind WHEN 'p' THEN 'PROCEDURE' ELSE 'FUNCTION' END)::TEXT AS loai,
    (p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')')::TEXT AS tendoituong,
    'public'::TEXT AS bangapdung
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.prokind IN ('f', 'p')

UNION ALL

SELECT
    'TRIGGER'::TEXT AS loai,
    t.tgname::TEXT AS tendoituong,
    c.relname::TEXT AS bangapdung
FROM pg_trigger t
JOIN pg_class c ON c.oid = t.tgrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND NOT t.tgisinternal
ORDER BY loai, tendoituong;


-- ==============================================================================
-- VA05: Kiem tra danh sach chi muc (bao gom Partial & Covering INCLUDE) va dung luong
-- ==============================================================================
SELECT
    i.tablename AS tenbang,
    i.indexname AS tenchimuc,
    pg_size_pretty(pg_relation_size(quote_ident(i.schemaname) || '.' || quote_ident(i.indexname))) AS dungluong,
    CASE
        WHEN i.indexdef ILIKE '%INCLUDE%' THEN 'Covering Index'
        WHEN i.indexdef ILIKE '%WHERE%' THEN 'Partial Index'
        ELSE 'B-Tree Standard'
    END AS loaichimuc
FROM pg_indexes i
WHERE i.schemaname = 'public'
  AND i.tablename <> 'flyway_schema_history'
ORDER BY i.tablename, i.indexname;


-- ==============================================================================
-- VA06: Kiem chung 3 vai tro phan quyen toi thieu & chan doc bang nhay cam
-- ==============================================================================
SELECT
    r.rolname AS tenvaitro,
    r.rolsuper AS lasuperuser,
    r.rolcanlogin AS duocdangnhap,
    r.rolcreatedb AS duoctaodb,
    has_table_privilege(r.rolname, 'public.v_nguoidungcongkhai', 'SELECT') AS doc_view_congkhai,
    has_table_privilege(r.rolname, 'public.nguoidung', 'SELECT') AS doc_bang_nguoidung,
    has_table_privilege(r.rolname, 'public.maxacthucmatkhau', 'SELECT') AS doc_bang_otp,
    has_table_privilege(r.rolname, 'public.nhatkykiemtoan', 'DELETE') AS xoa_nhatkykiemtoan
FROM pg_roles r
WHERE r.rolname IN ('vaitroungdung', 'vaitrobaocao', 'vaitrokiemtoan')
ORDER BY r.rolname;


-- ==============================================================================
-- VA07: Kiem tra dong bo SEQUENCE voi MAX(PK) sau pg_restore (tranh loi trung khoa)
-- ==============================================================================
WITH giatri_max AS (
    SELECT 'vaitro_mavaitro_seq' AS tenseq, COALESCE(MAX(mavaitro), 0) AS max_id FROM vaitro
    UNION ALL SELECT 'nguoidung_manguoidung_seq', COALESCE(MAX(manguoidung), 0) FROM nguoidung
    UNION ALL SELECT 'maxacthucmatkhau_mamaxacthuc_seq', COALESCE(MAX(mamaxacthuc), 0) FROM maxacthucmatkhau
    UNION ALL SELECT 'congty_macongty_seq', COALESCE(MAX(macongty), 0) FROM congty
    UNION ALL SELECT 'danhmucnganh_madanhmuc_seq', COALESCE(MAX(madanhmuc), 0) FROM danhmucnganh
    UNION ALL SELECT 'vieclam_mavieclam_seq', COALESCE(MAX(mavieclam), 0) FROM vieclam
    UNION ALL SELECT 'kynang_makynang_seq', COALESCE(MAX(makynang), 0) FROM kynang
    UNION ALL SELECT 'hosocv_mahosocv_seq', COALESCE(MAX(mahosocv), 0) FROM hosocv
    UNION ALL SELECT 'donungtuyen_madonungtuyen_seq', COALESCE(MAX(madonungtuyen), 0) FROM donungtuyen
    UNION ALL SELECT 'lichsutrangthai_malichsu_seq', COALESCE(MAX(malichsu), 0) FROM lichsutrangthai
    UNION ALL SELECT 'lichphongvan_malichphongvan_seq', COALESCE(MAX(malichphongvan), 0) FROM lichphongvan
    UNION ALL SELECT 'thongbao_mathongbao_seq', COALESCE(MAX(mathongbao), 0) FROM thongbao
    UNION ALL SELECT 'sukienoutbox_masukien_seq', COALESCE(MAX(masukien), 0) FROM sukienoutbox
    UNION ALL SELECT 'nhatkykiemtoan_manhatky_seq', COALESCE(MAX(manhatky), 0) FROM nhatkykiemtoan
)
SELECT
    m.tenseq,
    m.max_id,
    COALESCE(s.last_value, 0) AS seq_hientai,
    CASE
        WHEN COALESCE(s.last_value, 0) >= m.max_id THEN 'DONG_BO_OK'
        ELSE 'CAN_CHAY_SETVAL'
    END AS trangthai_seq
FROM giatri_max m
LEFT JOIN pg_sequences s
    ON s.schemaname = 'public'
   AND s.sequencename = m.tenseq
ORDER BY m.tenseq;


-- ==============================================================================
-- VA08: Kiem tra tinh nhat quan nghiep vu & hang doi Outbox can dong bo lai ES
-- ==============================================================================
SELECT
    'don_thieu_snapshot_cv' AS hangmuckiemtra,
    COUNT(*) AS sobanghi_batthuong
FROM donungtuyen
WHERE tieudecv IS NULL OR BTRIM(tieudecv) = ''
   OR duongdancv IS NULL OR BTRIM(duongdancv) = ''

UNION ALL

SELECT
    'tin_vuot_chi_tieu_trungtuyen' AS hangmuckiemtra,
    COUNT(*) AS sobanghi_batthuong
FROM (
    SELECT v.mavieclam
    FROM vieclam v
    JOIN donungtuyen d ON d.mavieclam = v.mavieclam AND d.trangthai = 'trungtuyen'
    GROUP BY v.mavieclam, v.soluongtuyen
    HAVING COUNT(d.madonungtuyen) > v.soluongtuyen
) AS vipham

UNION ALL

SELECT
    'outbox_choxuly_hoac_loi' AS hangmuckiemtra,
    COUNT(*) AS sobanghi_batthuong
FROM sukienoutbox
WHERE trangthai IN ('choxuly', 'loi');
