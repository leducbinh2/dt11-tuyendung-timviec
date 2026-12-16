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
