-- Tac nhan Khach: chi co Function phan loai khoang luong (khong co Trigger/Procedure).

-- 1. Function fn_tinhkhoangluong: phan loai khoang luong cac tin dang tuyen
SELECT
    mavieclam,
    tieude,
    luongtoithieu,
    luongtoida,
    fn_tinhkhoangluong(luongtoithieu, luongtoida) AS khoang_luong
FROM vieclam
WHERE trangthai = 'dangtuyen'
ORDER BY luongtoida DESC
LIMIT 15;

-- Test nhanh Function voi 1 khoang luong bat ky
SELECT fn_tinhkhoangluong(20000000, 35000000) AS khoang_luong;
