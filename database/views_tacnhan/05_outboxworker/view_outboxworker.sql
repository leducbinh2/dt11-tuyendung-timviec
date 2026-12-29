-- ==============================================================================
-- TAC NHAN 5 (HE THONG NEN): OUTBOX WORKER (SYS01 - dongbooutboxdichvu, 3 giay/lan)
-- Muc dich:
--   Kiem chung toan bo trang thai Worker nen tu dong quet sukienoutbox ('choxuly'),
--   day len Elasticsearch 8.15 (?refresh=wait_for) va cap nhat sang 'daxuly' hoac 'loi' (5 lan thu).
-- ==============================================================================


-- ==============================================================================
-- PHAN A: DINH NGHIA CAC VIEW CHO TAC NHAN HE THONG OUTBOX WORKER
-- ==============================================================================

-- 1. View tong hop hieu suat xu ly cua Outbox Worker theo loai su kien va trang thai
CREATE OR REPLACE VIEW v_sys_outbox_tonghop AS
SELECT
    loaidoituong,
    loaisukien,
    trangthai,
    COUNT(*) AS tong_su_kien,
    MAX(solanthulai) AS so_lan_thu_lai_max,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ngayxuly - ngaytao)))
        FILTER (WHERE ngayxuly IS NOT NULL)::NUMERIC,
        2
    ) AS do_tre_dong_bo_tb_giay,
    MIN(ngaytao) AS sukien_cu_nhat,
    MAX(ngaytao) AS sukien_moi_nhat
FROM sukienoutbox
GROUP BY loaidoituong, loaisukien, trangthai;

-- 2. View chi tiet lich su dong bo tung su kien kem do tre dong bo (giay)
CREATE OR REPLACE VIEW v_sys_outbox_lichsu_dongbo AS
SELECT
    s.masukien,
    s.loaidoituong,
    s.madoituong AS mavieclam,
    COALESCE(v.tieude, '[Tin da bi xoa]') AS tieude_vieclam,
    c.tencongty,
    s.loaisukien,
    s.trangthai,
    s.solanthulai,
    s.thongbaoloi,
    s.ngaytao,
    s.ngayxuly,
    CASE
        WHEN s.ngayxuly IS NOT NULL
        THEN ROUND(EXTRACT(EPOCH FROM (s.ngayxuly - s.ngaytao))::NUMERIC, 2)
        ELSE NULL
    END AS do_tre_giay
FROM sukienoutbox s
LEFT JOIN vieclam v ON s.loaidoituong = 'vieclam' AND v.mavieclam = s.madoituong
LEFT JOIN congty c ON c.macongty = v.macongty;


-- ==============================================================================
-- PHAN B: CAC CAU LENH SELECT KIEM CHUNG WORKER DONG BO 3 GIAY
-- ==============================================================================

-- [Kiem chung 1: Bang tong hop suc khoe hang doi Outbox (bao nhieu choxuly / daxuly / loi)]
SELECT *
FROM v_sys_outbox_tonghop
ORDER BY loaidoituong, loaisukien, trangthai;

-- [Kiem chung 2: 20 su kien moi nhat vua duoc Worker dong bo len Elasticsearch]
SELECT *
FROM v_sys_outbox_lichsu_dongbo
ORDER BY masukien DESC
LIMIT 20;
