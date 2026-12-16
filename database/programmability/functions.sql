-- ==============================================================================
-- M3 - Danh muc Function Nghiep Vu Co Tham So & Kiem Tra Loi (PostgreSQL 16)
-- Phu trach: Bui Duc Thinh (Issue #6)
-- ==============================================================================

-- 1. Phan loai khoang luong tieng Viet va kiem tra tinh hop le cua tham so
CREATE OR REPLACE FUNCTION fn_tinhkhoangluong(
    p_luongtoithieu BIGINT,
    p_luongtoida BIGINT
)
RETURNS VARCHAR(60)
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
    v_luongtb BIGINT;
BEGIN
    IF p_luongtoithieu IS NULL OR p_luongtoida IS NULL THEN
        RAISE EXCEPTION 'LUONG_RONG: Muc luong toi thieu va toi da khong duoc NULL';
    END IF;

    IF p_luongtoithieu < 0 OR p_luongtoida < 0 OR p_luongtoithieu > p_luongtoida THEN
        RAISE EXCEPTION 'LUONG_KHONG_HOP_LE: Yeu cau 0 <= luongtoithieu (%) <= luongtoida (%)',
            p_luongtoithieu, p_luongtoida;
    END IF;

    IF p_luongtoida = 0 THEN
        RETURN 'Thỏa thuận';
    END IF;

    v_luongtb := (p_luongtoithieu + p_luongtoida) / 2;

    IF v_luongtb < 15000000 THEN
        RETURN 'Dưới 15 triệu';
    ELSIF v_luongtb < 25000000 THEN
        RETURN '15 - 25 triệu';
    ELSIF v_luongtb < 40000000 THEN
        RETURN '25 - 40 triệu';
    ELSE
        RETURN 'Trên 40 triệu';
    END IF;
END;
$$;

-- 2. Tinh ty le % ung vien trung tuyen tren tong so don cua 1 cong ty
CREATE OR REPLACE FUNCTION fn_tyletrungtuyencongty(
    p_macongty BIGINT
)
RETURNS NUMERIC(5, 2)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tontai BOOLEAN;
    v_tongdon BIGINT;
    v_trungtuyen BIGINT;
BEGIN
    IF p_macongty IS NULL THEN
        RAISE EXCEPTION 'MA_CONG_TY_RONG: Vui long truyen macongty hop le';
    END IF;

    SELECT EXISTS (SELECT 1 FROM congty WHERE macongty = p_macongty) INTO v_tontai;
    IF NOT v_tontai THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_CONG_TY: Khong ton tai congty ma %', p_macongty;
    END IF;

    SELECT
        COUNT(d.madonungtuyen),
        COUNT(d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen')
    INTO v_tongdon, v_trungtuyen
    FROM vieclam v
    JOIN donungtuyen d ON d.mavieclam = v.mavieclam
    WHERE v.macongty = p_macongty;

    IF COALESCE(v_tongdon, 0) = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND((v_trungtuyen * 100.0) / v_tongdon, 2);
END;
$$;

-- 3. Dem so thong bao chua doc cua 1 nguoi dung kem kiem tra ton tai
CREATE OR REPLACE FUNCTION fn_demthongbaochuadoc(
    p_manguoidung BIGINT
)
RETURNS BIGINT
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tontai BOOLEAN;
    v_soluong BIGINT;
BEGIN
    IF p_manguoidung IS NULL THEN
        RAISE EXCEPTION 'MA_NGUOI_DUNG_RONG: manguoidung khong duoc NULL';
    END IF;

    SELECT EXISTS (SELECT 1 FROM nguoidung WHERE manguoidung = p_manguoidung) INTO v_tontai;
    IF NOT v_tontai THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_NGUOI_DUNG: Khong ton tai nguoidung ma %', p_manguoidung;
    END IF;

    SELECT COUNT(*)
    INTO v_soluong
    FROM thongbao
    WHERE manguoidung = p_manguoidung
      AND dadoc = FALSE;

    RETURN COALESCE(v_soluong, 0);
END;
$$;
