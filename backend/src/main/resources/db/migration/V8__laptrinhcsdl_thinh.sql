-- ==============================================================================
-- V8: Lap trinh CSDL (View, Function, SP, Trigger kiem toan JSONB) & Phan quyen
-- Phu trach: Bui Duc Thinh (Issue #6 - M3)
-- ==============================================================================

-- ==============================================================================
-- M3 - Danh muc View Bao Mat & Tong Hop (PostgreSQL 16)
-- Phu trach: Bui Duc Thinh (Issue #6)
-- ==============================================================================

-- 1. View an mat khau va che bot so dien thoai nhay cam phuc vu phan quyen
CREATE OR REPLACE VIEW v_nguoidungcongkhai AS
SELECT
    ng.manguoidung,
    ng.hovaten,
    ng.email,
    CASE
        WHEN ng.sodienthoai IS NULL OR LENGTH(ng.sodienthoai) < 4 THEN NULL
        ELSE REPEAT('*', GREATEST(LENGTH(ng.sodienthoai) - 3, 1)) || RIGHT(ng.sodienthoai, 3)
    END AS sodienthoai_che,
    vt.tenvaitro,
    ng.trangthai,
    hs.chucdanhmongmuon,
    hs.sonamkinhnghiem,
    hs.trangthaitimviec,
    ng.ngaytao
FROM nguoidung ng
JOIN vaitro vt ON vt.mavaitro = ng.mavaitro
LEFT JOIN hosoungvien hs ON hs.manguoidung = ng.manguoidung;

-- 2. View tin dang tuyen hop le cua cac doanh nghiep da duoc duyet
CREATE OR REPLACE VIEW v_vieclamdangtuyen AS
SELECT
    v.mavieclam,
    v.tieude,
    c.macongty,
    c.tencongty,
    c.thanhpho AS thanhphocongty,
    dm.madanhmuc,
    dm.tendanhmuc,
    v.diadiem,
    v.capbac,
    v.hinhthuclamviec,
    v.luongtoithieu,
    v.luongtoida,
    v.soluongtuyen,
    v.hannop,
    v.ngaytao,
    COALESCE(STRING_AGG(DISTINCT k.tenkynang, ', ' ORDER BY k.tenkynang), '') AS danhsachkynang,
    COUNT(DISTINCT d.madonungtuyen) AS sodonungtuyen
FROM vieclam v
JOIN congty c ON c.macongty = v.macongty
LEFT JOIN danhmucnganh dm ON dm.madanhmuc = v.madanhmuc
LEFT JOIN vieclamkynang vk ON vk.mavieclam = v.mavieclam
LEFT JOIN kynang k ON k.makynang = vk.makynang
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
WHERE v.trangthai = 'dangtuyen'
  AND c.trangthai = 'daduyet'
GROUP BY
    v.mavieclam, v.tieude, c.macongty, c.tencongty, c.thanhpho,
    dm.madanhmuc, dm.tendanhmuc, v.diadiem, v.capbac,
    v.hinhthuclamviec, v.luongtoithieu, v.luongtoida,
    v.soluongtuyen, v.hannop, v.ngaytao;

-- 3. View thong ke hieu suat tuyen dung theo doanh nghiep
CREATE OR REPLACE VIEW v_thongkecongty AS
SELECT
    c.macongty,
    c.tencongty,
    c.trangthai AS trangthaicongty,
    COUNT(DISTINCT v.mavieclam) AS tongtin,
    COUNT(DISTINCT v.mavieclam) FILTER (WHERE v.trangthai = 'dangtuyen') AS tindangtuyen,
    COUNT(DISTINCT d.madonungtuyen) AS tongdon,
    COUNT(DISTINCT lp.malichphongvan) AS tongbuoiphongvan,
    COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') AS sotrungtuyen,
    ROUND(
        COUNT(DISTINCT d.madonungtuyen) FILTER (WHERE d.trangthai = 'trungtuyen') * 100.0
        / NULLIF(COUNT(DISTINCT d.madonungtuyen), 0),
        2
    ) AS tyletrungtuyen_phantram
FROM congty c
LEFT JOIN vieclam v ON v.macongty = c.macongty
LEFT JOIN donungtuyen d ON d.mavieclam = v.mavieclam
LEFT JOIN lichphongvan lp ON lp.madonungtuyen = d.madonungtuyen
GROUP BY c.macongty, c.tencongty, c.trangthai;

-- 4. View giam sat hang doi Transactional Outbox
CREATE OR REPLACE VIEW v_outboxgiamsat AS
SELECT
    loaidoituong,
    loaisukien,
    trangthai,
    COUNT(*) AS sosukien,
    MAX(solanthulai) AS solanthulaitoida,
    MIN(ngaytao) AS sukiencunhat,
    MAX(ngaytao) AS sukienmoinhat
FROM sukienoutbox
GROUP BY loaidoituong, loaisukien, trangthai;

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

-- ==============================================================================
-- M3 - Phan Quyen PostgreSQL Theo Nguyen Tac Quyen Toi Thieu (Least Privilege)
-- Phu trach: Bui Duc Thinh (Issue #6)
--
-- Gom 3 vai tro phan tach ro nhiem vu, khong dung superuser postgres cho ung dung:
--   1. vaitroungdung : Tai khoan backend doc/ghi du lieu nghiep vu & goi SP
--   2. vaitrobaocao  : Tai khoan chi doc bao cao qua View da an mat khau
--                      (KHONG co quyen SELECT truc tiep tren nguoidung / maxacthucmatkhau)
--   3. vaitrokiemtoan: Tai khoan doc nhat ky kiem toan, lich su trang thai & outbox
-- ==============================================================================

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'vaitroungdung') THEN
        CREATE ROLE vaitroungdung NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'vaitrobaocao') THEN
        CREATE ROLE vaitrobaocao NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'vaitrokiemtoan') THEN
        CREATE ROLE vaitrokiemtoan NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
    END IF;
END;
$$;

-- Thu hoi quyen mac dinh tren schema public tu PUBLIC neu can thiet
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO vaitroungdung, vaitrobaocao, vaitrokiemtoan;

-- ------------------------------------------------------------------------------
-- 1. Quyen cho vaitroungdung (Backend API: CRUD nghiep vu, su dung sequence, SP)
-- ------------------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO vaitroungdung;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO vaitroungdung;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO vaitroungdung;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO vaitroungdung;
-- Khong cho phep ung dung xoa/sua lich su kiem toan da ghi
REVOKE UPDATE, DELETE ON nhatkykiemtoan FROM vaitroungdung;

-- ------------------------------------------------------------------------------
-- 2. Quyen cho vaitrobaocao (Chi doc qua View an thong tin nhay cam & bang danh muc)
-- ------------------------------------------------------------------------------
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM vaitrobaocao;
GRANT SELECT ON v_nguoidungcongkhai, v_vieclamdangtuyen, v_thongkecongty, v_outboxgiamsat TO vaitrobaocao;
GRANT SELECT ON vaitro, danhmucnganh, kynang, congty, vieclam, vieclamkynang, donungtuyen TO vaitrobaocao;
GRANT EXECUTE ON FUNCTION fn_tinhkhoangluong(BIGINT, BIGINT) TO vaitrobaocao;
GRANT EXECUTE ON FUNCTION fn_tyletrungtuyencongty(BIGINT) TO vaitrobaocao;
-- Bao dam cam tuyet doi truy cap bang chua matkhau va ma OTP
REVOKE ALL ON nguoidung, maxacthucmatkhau, hosocv FROM vaitrobaocao;

-- ------------------------------------------------------------------------------
-- 3. Quyen cho vaitrokiemtoan (Chi doc nhat ky kiem toan, lich su & outbox)
-- ------------------------------------------------------------------------------
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM vaitrokiemtoan;
GRANT SELECT ON nhatkykiemtoan, lichsutrangthai, sukienoutbox, v_nguoidungcongkhai, v_outboxgiamsat TO vaitrokiemtoan;

-- ==============================================================================
-- Huong dan tao tai khoan dang nhap thuc te (khong luu mat khau cung trong Git):
--   CREATE USER dt11_app WITH PASSWORD '<MAT_KHAU_APP_TU_ENV>' IN ROLE vaitroungdung;
--   CREATE USER dt11_report WITH PASSWORD '<MAT_KHAU_BAO_CAO_TU_ENV>' IN ROLE vaitrobaocao;
--   CREATE USER dt11_audit WITH PASSWORD '<MAT_KHAU_KIEM_TOAN_TU_ENV>' IN ROLE vaitrokiemtoan;
-- ==============================================================================

