-- ==============================================================================
-- V7: Stored Procedure giao dich loi co khoa dong FOR UPDATE chong race condition
-- Phu trach: Le Duc Binh (Nhom truong) - Issue #8
-- Gom:
--   1. sp_nopdonungtuyen: nop don co khoa dong vieclam, chup snapshot CV,
--      chong nop trung va ghi dong thoi lichsutrangthai + thongbao.
--   2. sp_capnhattrangthaidon: cap nhat trang thai don co khoa dong theo thu tu
--      co dinh (donungtuyen -> vieclam), chan chot trungtuyen vuot soluongtuyen,
--      tu dong dong tin & ghi sukienoutbox khi tuyen du chi tieu.
-- ==============================================================================

CREATE OR REPLACE PROCEDURE sp_nopdonungtuyen(
    IN p_mavieclam BIGINT,
    IN p_manguoidung BIGINT,
    IN p_mahosocv BIGINT,
    IN p_thugioithieu TEXT DEFAULT NULL,
    INOUT p_madonungtuyen BIGINT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_vl RECORD;
    v_ct_trangthai VARCHAR(30);
    v_uv RECORD;
    v_cv RECORD;
BEGIN
    -- 1. Khoa dong vieclam de chong thay doi trang thai/han nop dong thoi
    SELECT mavieclam, macongty, manguoidang, tieude, trangthai, hannop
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

    IF v_ct_trangthai IS DISTINCT FROM 'daduyet' THEN
        RAISE EXCEPTION 'CONG_TY_CHUA_DUYET: Doanh nghiep chua duoc phe duyet dang tin';
    END IF;

    IF v_vl.trangthai <> 'dangtuyen' THEN
        RAISE EXCEPTION 'TIN_KHONG_MO_TUYEN: Tin tuyen dung hien khong mo nhan ho so';
    END IF;

    IF v_vl.hannop IS NOT NULL AND v_vl.hannop < CURRENT_DATE THEN
        RAISE EXCEPTION 'TIN_HET_HAN_NOP: Tin tuyen dung da qua han nop ho so';
    END IF;

    -- 2. Kiem tra ung vien va quyen so huu ho so CV
    SELECT manguoidung, hovaten, trangthai
    INTO v_uv
    FROM nguoidung
    WHERE manguoidung = p_manguoidung;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_NGUOI_DUNG: Khong tim thay ung vien';
    END IF;

    IF v_uv.trangthai <> 'hoatdong' THEN
        RAISE EXCEPTION 'TAI_KHOAN_BI_KHOA: Tai khoan ung vien dang bi khoa';
    END IF;

    SELECT mahosocv, manguoidung, tieudecv, duongdancv
    INTO v_cv
    FROM hosocv
    WHERE mahosocv = p_mahosocv;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_CV: Khong tim thay ho so CV';
    END IF;

    IF v_cv.manguoidung <> p_manguoidung THEN
        RAISE EXCEPTION 'KHONG_CO_QUYEN_CV: Ho so CV khong thuoc ve ban';
    END IF;

    -- 3. Chong nop trung don (ket hop voi UNIQUE rbduynhatdonungtuyen)
    IF EXISTS (
        SELECT 1
        FROM donungtuyen
        WHERE mavieclam = p_mavieclam AND manguoidung = p_manguoidung
    ) THEN
        RAISE EXCEPTION 'DA_UNG_TUYEN: Ban da ung tuyen vao cong viec nay truoc do';
    END IF;

    -- 4. Chen don ung tuyen voi snapshot tieudecv & duongdancv bat bien
    INSERT INTO donungtuyen (
        mavieclam, manguoidung, mahosocv, tieudecv, duongdancv,
        thugioithieu, trangthai, ngaytao, ngaycapnhat
    ) VALUES (
        p_mavieclam, p_manguoidung, p_mahosocv, v_cv.tieudecv, v_cv.duongdancv,
        p_thugioithieu, 'danop', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
    )
    RETURNING madonungtuyen INTO p_madonungtuyen;

    -- 5. Ghi lich su trang thai ban dau
    INSERT INTO lichsutrangthai (
        madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao
    ) VALUES (
        p_madonungtuyen, NULL, 'danop', 'Ung vien nop ho so truc tuyen', p_manguoidung, CURRENT_TIMESTAMP
    );

    -- 6. Gui thong bao cho nha tuyen dung
    INSERT INTO thongbao (
        manguoidung, tieude, noidung, loai, dadoc, ngaytao
    ) VALUES (
        v_vl.manguoidang,
        'Co ung vien moi nop ho so',
        v_uv.hovaten || ' da ung tuyen vao vi tri ' || v_vl.tieude || '.',
        'ungtuyenmoi',
        FALSE,
        CURRENT_TIMESTAMP
    );
EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'DA_UNG_TUYEN: Ban da ung tuyen vao cong viec nay truoc do';
END;
$$;

CREATE OR REPLACE PROCEDURE sp_capnhattrangthaidon(
    IN p_madonungtuyen BIGINT,
    IN p_manguoicapnhat BIGINT,
    IN p_trangthaimoi VARCHAR,
    IN p_ghichu TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_don RECORD;
    v_vl RECORD;
    v_ct RECORD;
    v_sotrungtuyen INTEGER;
    v_ghichulichtrinh TEXT;
BEGIN
    IF p_trangthaimoi NOT IN ('danop', 'daxem', 'phongvan', 'denghi', 'trungtuyen', 'tuchoi') THEN
        RAISE EXCEPTION 'TRANG_THAI_KHONG_HOP_LE: Trang thai ho so khong hop le';
    END IF;

    -- 1. Khoa dong donungtuyen truoc, sau do khoa vieclam theo thu tu co dinh tranh deadlock
    SELECT madonungtuyen, mavieclam, manguoidung, trangthai
    INTO v_don
    FROM donungtuyen
    WHERE madonungtuyen = p_madonungtuyen
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_DON: Khong tim thay don ung tuyen';
    END IF;

    SELECT mavieclam, macongty, tieude, soluongtuyen, trangthai
    INTO v_vl
    FROM vieclam
    WHERE mavieclam = v_don.mavieclam
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_VIECLAM: Khong tim thay tin tuyen dung';
    END IF;

    SELECT macongty, manguoidung, tencongty
    INTO v_ct
    FROM congty
    WHERE macongty = v_vl.macongty;

    IF v_ct.manguoidung <> p_manguoicapnhat THEN
        RAISE EXCEPTION 'KHONG_CO_QUYEN_DON: Ban khong co quyen duyet ho so cua cong ty khac';
    END IF;

    -- 2. Kiem tra chi tieu soluongtuyen khi chot trung tuyen (chong race condition)
    IF p_trangthaimoi = 'trungtuyen' AND v_don.trangthai <> 'trungtuyen' THEN
        SELECT COUNT(*) INTO v_sotrungtuyen
        FROM donungtuyen
        WHERE mavieclam = v_vl.mavieclam AND trangthai = 'trungtuyen';

        IF v_sotrungtuyen >= v_vl.soluongtuyen THEN
            RAISE EXCEPTION 'VUOT_CHI_TIEU: Vi tri "%" da tuyen du chi tieu (%/% nguoi)',
                v_vl.tieude, v_sotrungtuyen, v_vl.soluongtuyen;
        END IF;
    END IF;

    -- 3. Cap nhat don ung tuyen
    UPDATE donungtuyen
    SET trangthai = p_trangthaimoi,
        ghichunhatuyendung = CASE
            WHEN p_ghichu IS NOT NULL AND BTRIM(p_ghichu) <> '' THEN p_ghichu
            ELSE ghichunhatuyendung
        END,
        ngaycapnhat = CURRENT_TIMESTAMP
    WHERE madonungtuyen = p_madonungtuyen;

    -- 4. Neu vua tuyen du chi tieu thi tu dong dong tin & ghi sukienoutbox dong bo ES
    IF p_trangthaimoi = 'trungtuyen' AND v_don.trangthai <> 'trungtuyen' THEN
        IF (v_sotrungtuyen + 1) >= v_vl.soluongtuyen AND v_vl.trangthai = 'dangtuyen' THEN
            UPDATE vieclam
            SET trangthai = 'dadong',
                ngaycapnhat = CURRENT_TIMESTAMP
            WHERE mavieclam = v_vl.mavieclam;

            INSERT INTO sukienoutbox (
                loaidoituong, madoituong, loaisukien, dulieu, trangthai, solanthulai, ngaytao
            ) VALUES (
                'vieclam', v_vl.mavieclam, 'capnhattrangthai', '{"trangthai":"dadong"}', 'choxuly', 0, CURRENT_TIMESTAMP
            );
        END IF;
    END IF;

    -- 5. Ghi lich su trang thai
    v_ghichulichtrinh := CASE
        WHEN p_ghichu IS NOT NULL AND BTRIM(p_ghichu) <> '' THEN p_ghichu
        ELSE 'Nha tuyen dung cap nhat trang thai sang ' || p_trangthaimoi
    END;

    INSERT INTO lichsutrangthai (
        madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao
    ) VALUES (
        p_madonungtuyen, v_don.trangthai, p_trangthaimoi, v_ghichulichtrinh, p_manguoicapnhat, CURRENT_TIMESTAMP
    );

    -- 6. Thong bao cho ung vien
    INSERT INTO thongbao (
        manguoidung, tieude, noidung, loai, dadoc, ngaytao
    ) VALUES (
        v_don.manguoidung,
        'Cap nhat trang thai ung tuyen tu ' || v_ct.tencongty,
        'Ho so vi tri ' || v_vl.tieude || ' da chuyen sang trang thai: ' || p_trangthaimoi || '.',
        'trangthaidon',
        FALSE,
        CURRENT_TIMESTAMP
    );
END;
$$;
