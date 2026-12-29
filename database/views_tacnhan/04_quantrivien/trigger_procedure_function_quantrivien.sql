-- Tac nhan Quan tri vien (mau: ID = 1 | quantri@jobportal.vn): Function, Procedure & Trigger.

-- 1. Function: thong bao chua doc cua Admin & bang ty le trung tuyen theo tung cong ty
SELECT fn_demthongbaochuadoc(1) AS so_thongbao_chuadoc_admin;

SELECT
    c.macongty,
    c.tencongty,
    c.trangthai,
    fn_tyletrungtuyencongty(c.macongty) AS tyle_trungtuyen_pt
FROM congty c
ORDER BY tyle_trungtuyen_pt DESC, c.macongty ASC
LIMIT 10;

-- 2. Procedure sp_duyetvieclamvaoutbox: Admin duyet tin & ghi sukienoutbox trong cung transaction (chay thu an toan)
BEGIN;
DO $$
DECLARE
    v_vl BIGINT;
BEGIN
    SELECT v.mavieclam INTO v_vl
    FROM vieclam v
    JOIN congty c ON c.macongty = v.macongty
    WHERE c.trangthai = 'daduyet'
    ORDER BY (v.trangthai = 'choduyet') DESC, v.mavieclam DESC
    LIMIT 1;

    CALL sp_duyetvieclamvaoutbox(v_vl, 1, 'dangtuyen', 'Admin duyet tin kiem thu SP');
END;
$$;
SELECT masukien, madoituong AS mavieclam, loaisukien, trangthai, ngaytao
FROM sukienoutbox
ORDER BY masukien DESC
LIMIT 5;
-- Chay ROLLBACK ben duoi de huy du lieu test:
ROLLBACK;

-- 3. Trigger trg_kiemtoan_vieclam & trg_kiemtoan_donungtuyen (AFTER): log JSONB khi Admin duyet/dong/xoa tin
SELECT
    manhatky,
    tenbang,
    mabanghi,
    hanhdong,
    nguoithuchien,
    thoigian,
    dulieucu->>'trangthai' AS trangthai_cu,
    dulieumoi->>'trangthai' AS trangthai_moi,
    COALESCE(dulieumoi->>'tieude', dulieucu->>'tieude') AS tieude_tin
FROM nhatkykiemtoan
ORDER BY manhatky DESC
LIMIT 15;
