-- ==============================================================================
-- M3 - Stored Procedure Duyet Tin & Ghi Transactional Outbox (PostgreSQL 16)
-- Phu trach: Bui Duc Thinh (Issue #6)
-- ==============================================================================

CREATE OR REPLACE PROCEDURE sp_duyetvieclamvaoutbox(
    IN p_mavieclam BIGINT,
    IN p_maquantri BIGINT,
    IN p_trangthaimoi VARCHAR,
    IN p_ghichu TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_vaitro VARCHAR(50);
    v_vl RECORD;
    v_ct_trangthai VARCHAR(30);
    v_loaisukien VARCHAR(50);
    v_payload TEXT;
BEGIN
    IF p_trangthaimoi NOT IN ('dangtuyen', 'dadong', 'tuchoi') THEN
        RAISE EXCEPTION 'TRANG_THAI_KHONG_HOP_LE: Chi chap nhan dangtuyen, dadong hoac tuchoi';
    END IF;

    -- 1. Xac minh quyen Quan tri vien
    SELECT vt.tenvaitro INTO v_vaitro
    FROM nguoidung ng
    JOIN vaitro vt ON vt.mavaitro = ng.mavaitro
    WHERE ng.manguoidung = p_maquantri
      AND ng.trangthai = 'hoatdong';

    IF v_vaitro IS DISTINCT FROM 'quantrivien' THEN
        RAISE EXCEPTION 'KHONG_CO_QUYEN_QUAN_TRI: Chi quantrivien dang hoatdong moi duoc duyet tin';
    END IF;

    -- 2. Khoa dong tin tuyen dung va kiem tra trang thai doanh nghiep
    SELECT mavieclam, macongty, manguoidang, tieude, trangthai
    INTO v_vl
    FROM vieclam
    WHERE mavieclam = p_mavieclam
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_VIECLAM: Khong tim thay tin tuyen dung ma %', p_mavieclam;
    END IF;

    SELECT trangthai INTO v_ct_trangthai
    FROM congty
    WHERE macongty = v_vl.macongty;

    IF p_trangthaimoi = 'dangtuyen' AND v_ct_trangthai IS DISTINCT FROM 'daduyet' THEN
        RAISE EXCEPTION 'CONG_TY_CHUA_DUYET: Khong the duyet tin khi cong ty chua o trang thai daduyet';
    END IF;

    -- 3. Cap nhat trang thai tin tuyen dung
    UPDATE vieclam
    SET trangthai = p_trangthaimoi,
        ngaycapnhat = CURRENT_TIMESTAMP
    WHERE mavieclam = p_mavieclam;

    -- 4. Ghi dong bo sukienoutbox trong cung transaction
    v_loaisukien := CASE
        WHEN p_trangthaimoi = 'dangtuyen' THEN 'duyettin'
        ELSE 'capnhattrangthai'
    END;

    v_payload := '{"mavieclam":' || v_vl.mavieclam || ',"trangthai":"' || p_trangthaimoi || '"}';

    INSERT INTO sukienoutbox (
        loaidoituong, madoituong, loaisukien, dulieu, trangthai, solanthulai, ngaytao
    ) VALUES (
        'vieclam', v_vl.mavieclam, v_loaisukien, v_payload, 'choxuly', 0, CURRENT_TIMESTAMP
    );

    -- 5. Thong bao ket qua kiem duyet cho nha tuyen dung
    INSERT INTO thongbao (
        manguoidung, tieude, noidung, loai, dadoc, ngaytao
    ) VALUES (
        v_vl.manguoidang,
        'Ket qua kiem duyet tin tuyen dung',
        'Tin "' || v_vl.tieude || '" da duoc chuyen sang trang thai: ' || p_trangthaimoi
        || CASE WHEN p_ghichu IS NOT NULL AND BTRIM(p_ghichu) <> '' THEN '. Ghi chu: ' || p_ghichu ELSE '.' END,
        'duyettin',
        FALSE,
        CURRENT_TIMESTAMP
    );
END;
$$;
