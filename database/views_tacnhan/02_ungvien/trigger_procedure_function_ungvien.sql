-- Tac nhan Ung vien (mau: ID = 4 | ungvien@jobportal.vn): Function, Procedure & Trigger.

-- 1. Function: dem thong bao chua doc & phan loai khoang luong
SELECT fn_demthongbaochuadoc(4) AS so_thongbao_chuadoc;

SELECT
    mavieclam,
    tieude,
    fn_tinhkhoangluong(luongtoithieu, luongtoida) AS khoang_luong
FROM vieclam
WHERE trangthai = 'dangtuyen'
ORDER BY luongtoida DESC
LIMIT 10;

-- 2. Procedure sp_nopdonungtuyen: nop don co khoa dong FOR UPDATE & chup Snapshot CV (chay thu an toan)
BEGIN;
DO $$
DECLARE
    v_vl BIGINT;
    v_don BIGINT;
BEGIN
    SELECT v.mavieclam INTO v_vl
    FROM vieclam v
    JOIN congty c ON c.macongty = v.macongty
    WHERE v.trangthai = 'dangtuyen'
      AND c.trangthai = 'daduyet'
      AND (v.hannop IS NULL OR v.hannop >= CURRENT_DATE)
      AND NOT EXISTS (
          SELECT 1 FROM donungtuyen d
          WHERE d.mavieclam = v.mavieclam AND d.manguoidung = 4
      )
    LIMIT 1;

    CALL sp_nopdonungtuyen(v_vl, 4, 1, 'Test nop don qua SP', v_don);
END;
$$;
SELECT madonungtuyen, mavieclam, tieudecv, trangthai, ngaytao
FROM donungtuyen
WHERE manguoidung = 4
ORDER BY madonungtuyen DESC
LIMIT 5;
-- Chay ROLLBACK ben duoi de huy du lieu test:
ROLLBACK;

-- 3. Trigger trg_kiemtra_nghiepvudon (BEFORE INSERT): chan nop don vao tin chua mo tuyen (tin 24 'choduyet')
BEGIN;
INSERT INTO donungtuyen (mavieclam, manguoidung, mahosocv, tieudecv, duongdancv, trangthai)
VALUES (24, 4, 1, 'CV test trigger', 'https://example.com/cv.pdf', 'danop');
-- Chay ROLLBACK ngay sau khi thay bao loi TIN_KHONG_MO_TUYEN:
ROLLBACK;

-- 4. Trigger trg_kiemtoan_donungtuyen (AFTER INSERT): xem log JSONB tu dong ghi khi ung vien nop don
SELECT
    manhatky,
    tenbang,
    mabanghi AS madonungtuyen,
    hanhdong,
    thoigian,
    dulieumoi->>'trangthai' AS trangthai_moi,
    dulieumoi->>'tieudecv' AS cv_snapshot
FROM nhatkykiemtoan
WHERE tenbang = 'donungtuyen'
  AND hanhdong = 'INSERT'
ORDER BY manhatky DESC
LIMIT 10;
