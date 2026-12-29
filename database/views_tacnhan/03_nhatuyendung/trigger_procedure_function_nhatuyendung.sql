-- Tac nhan Nha tuyen dung (mau: FPT Software, macongty = 1, HR ID = 2): Function, Procedure & Trigger.

-- 1. Function: ty le trung tuyen cong ty, thong bao chua doc cua HR & phan loai khoang luong
SELECT
    fn_tyletrungtuyencongty(1) AS tyle_trungtuyen_fpt_pt,
    fn_demthongbaochuadoc(2) AS thongbao_chuadoc_hr_fpt;

SELECT
    mavieclam,
    tieude,
    fn_tinhkhoangluong(luongtoithieu, luongtoida) AS khoang_luong
FROM vieclam
WHERE macongty = 1
ORDER BY mavieclam DESC;

-- 2. Procedure sp_capnhattrangthaidon: HR duyet trang thai don (khoa dong chong vuot chi tieu, chay thu an toan)
BEGIN;
DO $$
DECLARE
    v_madon BIGINT;
BEGIN
    SELECT d.madonungtuyen INTO v_madon
    FROM donungtuyen d
    JOIN vieclam v ON v.mavieclam = d.mavieclam
    WHERE v.macongty = 1
    ORDER BY d.madonungtuyen ASC
    LIMIT 1;

    CALL sp_capnhattrangthaidon(v_madon, 2, 'daxem', 'HR FPT kiem tra qua SP');
END;
$$;
SELECT madonungtuyen, mavieclam, trangthai, ghichunhatuyendung, ngaycapnhat
FROM donungtuyen
ORDER BY ngaycapnhat DESC
LIMIT 5;
-- Chay ROLLBACK ben duoi de huy du lieu test:
ROLLBACK;

-- 3. Trigger trg_kiemtra_nghiepvudon (BEFORE UPDATE): chan chot trung tuyen vuot soluongtuyen
SELECT tgname AS ten_trigger, tgrelid::regclass AS bang, tgenabled AS dang_bat
FROM pg_trigger
WHERE tgrelid IN ('vieclam'::regclass, 'donungtuyen'::regclass)
  AND NOT tgisinternal
ORDER BY bang, ten_trigger;

-- 4. Trigger trg_kiemtoan_vieclam & trg_kiemtoan_donungtuyen (AFTER): xem log JSONB khi HR dang/sua/xoa tin hoac duyet don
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
WHERE tenbang IN ('vieclam', 'donungtuyen')
ORDER BY manhatky DESC
LIMIT 15;
