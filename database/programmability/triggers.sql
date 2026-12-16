-- ==============================================================================
-- M3 - Trigger Kiem Tra Nghiep Vu & Kiem Toan JSONB (PostgreSQL 16)
-- Phu trach: Bui Duc Thinh (Issue #6)
-- ==============================================================================

-- 1. Trigger kiem tra quy tac nghiep vu phuc tap ma CHECK khong dien dat duoc
--    a) Khi INSERT don moi (tru du lieu mo phong [HieuNang]): tin phai 'dangtuyen' & con han nop
--    b) Khi INSERT/UPDATE sang 'trungtuyen': tong so trungtuyen khong vuot vieclam.soluongtuyen
CREATE OR REPLACE FUNCTION fn_trg_kiemtra_nghiepvudon()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_vl RECORD;
    v_sotrungtuyen INTEGER;
BEGIN
    SELECT mavieclam, tieude, trangthai, hannop, soluongtuyen
    INTO v_vl
    FROM vieclam
    WHERE mavieclam = NEW.mavieclam;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'KHONG_TIM_THAY_VIECLAM: Khong ton tai vieclam ma %', NEW.mavieclam;
    END IF;

    IF TG_OP = 'INSERT' AND v_vl.tieude NOT LIKE '[HieuNang]%' THEN
        IF v_vl.trangthai <> 'dangtuyen' THEN
            RAISE EXCEPTION 'TIN_KHONG_MO_TUYEN: Chi duoc nop don vao tin co trangthai dangtuyen';
        END IF;

        IF v_vl.hannop IS NOT NULL AND v_vl.hannop < CURRENT_DATE THEN
            RAISE EXCEPTION 'TIN_HET_HAN_NOP: Tin tuyen dung da qua han nop %', v_vl.hannop;
        END IF;
    END IF;

    IF NEW.trangthai = 'trungtuyen'
       AND (TG_OP = 'INSERT' OR OLD.trangthai IS DISTINCT FROM 'trungtuyen') THEN
        SELECT COUNT(*) INTO v_sotrungtuyen
        FROM donungtuyen
        WHERE mavieclam = NEW.mavieclam
          AND trangthai = 'trungtuyen'
          AND madonungtuyen <> COALESCE(NEW.madonungtuyen, -1);

        IF v_sotrungtuyen >= v_vl.soluongtuyen THEN
            RAISE EXCEPTION 'VUOT_CHI_TIEU: So ung vien trungtuyen (%) dat gioi han soluongtuyen (%) cua tin %',
                v_sotrungtuyen, v_vl.soluongtuyen, NEW.mavieclam;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_kiemtra_nghiepvudon ON donungtuyen;
CREATE TRIGGER trg_kiemtra_nghiepvudon
    BEFORE INSERT OR UPDATE ON donungtuyen
    FOR EACH ROW
    EXECUTE FUNCTION fn_trg_kiemtra_nghiepvudon();

-- 2. Trigger kiem toan ghi nhat ky JSONB tu dong vao bang nhatkykiemtoan
CREATE OR REPLACE FUNCTION fn_trg_kiemtoan_hethong()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_mabanghi BIGINT;
    v_cu JSONB := NULL;
    v_moi JSONB := NULL;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        v_cu := TO_JSONB(OLD);
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        v_moi := TO_JSONB(NEW);
    END IF;

    IF TG_TABLE_NAME = 'vieclam' THEN
        v_mabanghi := COALESCE(NEW.mavieclam, OLD.mavieclam);
    ELSIF TG_TABLE_NAME = 'donungtuyen' THEN
        v_mabanghi := COALESCE(NEW.madonungtuyen, OLD.madonungtuyen);
    ELSE
        v_mabanghi := 0;
    END IF;

    INSERT INTO nhatkykiemtoan (
        tenbang, mabanghi, hanhdong, dulieucu, dulieumoi, nguoithuchien, thoigian
    ) VALUES (
        TG_TABLE_NAME, v_mabanghi, TG_OP, v_cu, v_moi, CURRENT_USER, CURRENT_TIMESTAMP
    );

    RETURN COALESCE(NEW, OLD);
END;
$$;

DROP TRIGGER IF EXISTS trg_kiemtoan_vieclam ON vieclam;
CREATE TRIGGER trg_kiemtoan_vieclam
    AFTER INSERT OR UPDATE OR DELETE ON vieclam
    FOR EACH ROW
    EXECUTE FUNCTION fn_trg_kiemtoan_hethong();

DROP TRIGGER IF EXISTS trg_kiemtoan_donungtuyen ON donungtuyen;
CREATE TRIGGER trg_kiemtoan_donungtuyen
    AFTER INSERT OR UPDATE OR DELETE ON donungtuyen
    FOR EACH ROW
    EXECUTE FUNCTION fn_trg_kiemtoan_hethong();
