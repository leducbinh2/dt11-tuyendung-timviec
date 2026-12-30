package dt11.tuyendung.dulieu;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.HashSet;
import java.util.Set;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

/**
 * Bo 16 ca kiem thu tich hop tang CSDL chay tren PostgreSQL 16 that qua Testcontainers.
 * Phu trach: Le Viet Anh (Issue #12 - M4).
 */
@Testcontainers(disabledWithoutDocker = true)
public class kiemthutangdulieu {

    @Container
    static final PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine")
            .withDatabaseName("tuyendungdt11_test")
            .withUsername("postgres")
            .withPassword("postgres_test");

    @BeforeAll
    static void chayMigrationFlyway() {
        Flyway.configure()
                .dataSource(postgres.getJdbcUrl(), postgres.getUsername(), postgres.getPassword())
                .locations("classpath:db/migration")
                .load()
                .migrate();
    }

    private Connection moketnoi() throws SQLException {
        return DriverManager.getConnection(
                postgres.getJdbcUrl(), postgres.getUsername(), postgres.getPassword());
    }

    private long taotinmaucothanhcong(Connection conn, int soluongtuyen, String trangthai) throws SQLException {
        String sql = """
                INSERT INTO vieclam (
                    macongty, manguoidang, madanhmuc, tieude, mota,
                    luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec,
                    soluongtuyen, hannop, trangthai
                ) VALUES (1, 2, 8, ?, 'Mo ta test', 20000000, 35000000, 'Hà Nội', 'middle', 'toanthoigian', ?, CURRENT_DATE + 10, ?)
                RETURNING mavieclam
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "Vi tri Testcontainers " + System.nanoTime());
            ps.setInt(2, soluongtuyen);
            ps.setString(3, trangthai);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getLong(1);
            }
        }
    }

    @Test
    void t01_luocdo17BangDayDuSauFlyway() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE'");
             ResultSet rs = ps.executeQuery()) {
            Set<String> bangs = new HashSet<>();
            while (rs.next()) {
                bangs.add(rs.getString(1));
            }
            String[] batbuoc = {
                "vaitro", "nguoidung", "hosoungvien", "maxacthucmatkhau", "congty",
                "danhmucnganh", "vieclam", "kynang", "vieclamkynang", "hosocv",
                "donungtuyen", "lichsutrangthai", "lichphongvan", "viecdaluu",
                "thongbao", "sukienoutbox", "nhatkykiemtoan"
            };
            for (String b : batbuoc) {
                assertTrue(bangs.contains(b), "Thieu bang bat buoc: " + b);
            }
        }
    }

    @Test
    void t02_viPhamUniqueEmailNguoidung() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO nguoidung (hovaten, email, matkhau, mavaitro) VALUES ('Trung Email', 'ungvien@jobportal.vn', 'hash', 3)")) {
            SQLException ex = assertThrows(SQLException.class, ps::executeUpdate);
            assertEquals("23505", ex.getSQLState());
        }
    }

    @Test
    void t03_viPhamUniqueNopTrungDonUngTuyen() throws SQLException {
        try (Connection conn = moketnoi()) {
            long mavieclam = taotinmaucothanhcong(conn, 2, "dangtuyen");
            try (PreparedStatement ps1 = conn.prepareStatement(
                    "INSERT INTO donungtuyen (mavieclam, manguoidung, mahosocv, tieudecv, duongdancv) VALUES (?, 4, 1, 'CV1', 'url1')");
                 PreparedStatement ps2 = conn.prepareStatement(
                    "INSERT INTO donungtuyen (mavieclam, manguoidung, mahosocv, tieudecv, duongdancv) VALUES (?, 4, 1, 'CV1', 'url1')")) {
                ps1.setLong(1, mavieclam);
                ps1.executeUpdate();
                ps2.setLong(1, mavieclam);
                SQLException ex = assertThrows(SQLException.class, ps2::executeUpdate);
                assertEquals("23505", ex.getSQLState());
            }
        }
    }

    @Test
    void t04_viPhamCheckLuongToiThieuLonHonToiDa() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO vieclam (macongty, manguoidang, tieude, mota, luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec) "
                     + "VALUES (1, 2, 'Luong sai', 'Mo ta', 50000000, 20000000, 'Hà Nội', 'senior', 'toanthoigian')")) {
            SQLException ex = assertThrows(SQLException.class, ps::executeUpdate);
            assertEquals("23514", ex.getSQLState());
        }
    }

    @Test
    void t05_viPhamCheckSoLuongTuyenKhongDuong() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO vieclam (macongty, manguoidang, tieude, mota, diadiem, capbac, hinhthuclamviec, soluongtuyen) "
                     + "VALUES (1, 2, 'So luong 0', 'Mo ta', 'Hà Nội', 'middle', 'toanthoigian', 0)")) {
            SQLException ex = assertThrows(SQLException.class, ps::executeUpdate);
            assertEquals("23514", ex.getSQLState());
        }
    }

    @Test
    void t06_viPhamCheckTrangThaiDonKhongHopLe() throws SQLException {
        try (Connection conn = moketnoi()) {
            long mavieclam = taotinmaucothanhcong(conn, 2, "dangtuyen");
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO donungtuyen (mavieclam, manguoidung, tieudecv, duongdancv, trangthai) VALUES (?, 8, 'CV', 'url', 'trangthailao')")) {
                ps.setLong(1, mavieclam);
                SQLException ex = assertThrows(SQLException.class, ps::executeUpdate);
                assertEquals("23514", ex.getSQLState());
            }
        }
    }

    @Test
    void t07_khoaNgoaiOnDeleteRestrictChanXoaCongtyConTin() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM congty WHERE macongty = 1")) {
            SQLException ex = assertThrows(SQLException.class, ps::executeUpdate);
            assertEquals("23503", ex.getSQLState());
        }
    }

    @Test
    void t08_khoaNgoaiOnDeleteSetNullBaoToanSnapshotCv() throws SQLException {
        try (Connection conn = moketnoi()) {
            long mavieclam = taotinmaucothanhcong(conn, 3, "dangtuyen");
            long mahosocv;
            try (PreparedStatement psCv = conn.prepareStatement(
                    "INSERT INTO hosocv (manguoidung, tieudecv, duongdancv) VALUES (9, 'CV Snapshot Test', 'https://demo/cv-tam.pdf') RETURNING mahosocv")) {
                try (ResultSet rs = psCv.executeQuery()) {
                    rs.next();
                    mahosocv = rs.getLong(1);
                }
            }

            long madon;
            try (CallableStatement cs = conn.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                cs.setLong(1, mavieclam);
                cs.setLong(2, 9L);
                cs.setLong(3, mahosocv);
                cs.setString(4, "Thu gioi thieu test snapshot");
                cs.registerOutParameter(5, Types.BIGINT);
                cs.execute();
                madon = cs.getLong(5);
            }

            try (PreparedStatement delCv = conn.prepareStatement("DELETE FROM hosocv WHERE mahosocv = ?")) {
                delCv.setLong(1, mahosocv);
                delCv.executeUpdate();
            }

            try (PreparedStatement q = conn.prepareStatement(
                    "SELECT mahosocv, tieudecv, duongdancv FROM donungtuyen WHERE madonungtuyen = ?")) {
                q.setLong(1, madon);
                try (ResultSet rs = q.executeQuery()) {
                    assertTrue(rs.next());
                    assertNull(rs.getObject("mahosocv"));
                    assertEquals("CV Snapshot Test", rs.getString("tieudecv"));
                    assertEquals("https://demo/cv-tam.pdf", rs.getString("duongdancv"));
                }
            }
        }
    }

    @Test
    void t09_viewNguoiDungCongKhaiAnMatKhauVaCheSdt() throws SQLException {
        try (Connection conn = moketnoi();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT * FROM v_nguoidungcongkhai WHERE manguoidung = 4")) {
            assertTrue(rs.next());
            int colCount = rs.getMetaData().getColumnCount();
            for (int i = 1; i <= colCount; i++) {
                String col = rs.getMetaData().getColumnName(i).toLowerCase();
                assertTrue(!col.equals("matkhau"), "View khong duoc lo cot matkhau");
            }
            String sdtChe = rs.getString("sodienthoai_che");
            assertNotNull(sdtChe);
            assertTrue(sdtChe.startsWith("*"));
        }
    }

    @Test
    void t10_functionTinhKhoangLuongHopLeVaBaoLoiThamSo() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement psOk = conn.prepareStatement("SELECT fn_tinhkhoangluong(25000000, 40000000)");
             ResultSet rs = psOk.executeQuery()) {
            assertTrue(rs.next());
            assertEquals("25 - 40 triệu", rs.getString(1));
        }

        try (Connection conn = moketnoi();
             PreparedStatement psErr = conn.prepareStatement("SELECT fn_tinhkhoangluong(40000000, 20000000)")) {
            assertThrows(SQLException.class, psErr::executeQuery);
        }
    }

    @Test
    void t11_functionTyLeTrungTuyenCongTy() throws SQLException {
        try (Connection conn = moketnoi();
             PreparedStatement psOk = conn.prepareStatement("SELECT fn_tyletrungtuyencongty(1)");
             ResultSet rs = psOk.executeQuery()) {
            assertTrue(rs.next());
            BigDecimal tyle = rs.getBigDecimal(1);
            assertNotNull(tyle);
            assertTrue(tyle.compareTo(BigDecimal.ZERO) >= 0);
        }

        try (Connection conn = moketnoi();
             PreparedStatement psErr = conn.prepareStatement("SELECT fn_tyletrungtuyencongty(999999)")) {
            assertThrows(SQLException.class, psErr::executeQuery);
        }
    }

    @Test
    void t12_spNopDonUngTuyenChanTinChuaDuyetVaGhiLichSu() throws SQLException {
        try (Connection conn = moketnoi()) {
            long tinChoDuyet = taotinmaucothanhcong(conn, 2, "choduyet");
            try (CallableStatement cs = conn.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                cs.setLong(1, tinChoDuyet);
                cs.setLong(2, 4L);
                cs.setLong(3, 1L);
                cs.setString(4, "Test chan nop vao tin cho duyet");
                cs.registerOutParameter(5, Types.BIGINT);
                SQLException ex = assertThrows(SQLException.class, cs::execute);
                assertTrue(ex.getMessage().contains("TIN_KHONG_MO_TUYEN"));
            }

            long tinMo = taotinmaucothanhcong(conn, 2, "dangtuyen");
            long madon;
            try (CallableStatement cs = conn.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                cs.setLong(1, tinMo);
                cs.setLong(2, 4L);
                cs.setLong(3, 1L);
                cs.setString(4, "Hop le");
                cs.registerOutParameter(5, Types.BIGINT);
                cs.execute();
                madon = cs.getLong(5);
            }
            try (PreparedStatement q = conn.prepareStatement(
                    "SELECT COUNT(*) FROM lichsutrangthai WHERE madonungtuyen = ? AND trangthaimoi = 'danop'")) {
                q.setLong(1, madon);
                try (ResultSet rs = q.executeQuery()) {
                    rs.next();
                    assertEquals(1, rs.getInt(1));
                }
            }
        }
    }

    @Test
    void t13_spCapNhatTrangThaiDonChanVuotChiTieuVaTuDongDongTin() throws SQLException {
        try (Connection conn = moketnoi()) {
            long tinChiTieu1 = taotinmaucothanhcong(conn, 1, "dangtuyen");
            long don1;
            long don2;
            try (CallableStatement cs1 = conn.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                cs1.setLong(1, tinChiTieu1);
                cs1.setLong(2, 4L);
                cs1.setLong(3, 1L);
                cs1.setString(4, "Don 1");
                cs1.registerOutParameter(5, Types.BIGINT);
                cs1.execute();
                don1 = cs1.getLong(5);
            }
            try (CallableStatement cs2 = conn.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                cs2.setLong(1, tinChiTieu1);
                cs2.setLong(2, 8L);
                cs2.setLong(3, 3L);
                cs2.setString(4, "Don 2");
                cs2.registerOutParameter(5, Types.BIGINT);
                cs2.execute();
                don2 = cs2.getLong(5);
            }

            try (CallableStatement upd1 = conn.prepareCall("CALL sp_capnhattrangthaidon(?, ?, ?, ?)")) {
                upd1.setLong(1, don1);
                upd1.setLong(2, 2L);
                upd1.setString(3, "trungtuyen");
                upd1.setString(4, "Chot ung vien 1");
                upd1.execute();
            }

            try (PreparedStatement qVl = conn.prepareStatement("SELECT trangthai FROM vieclam WHERE mavieclam = ?")) {
                qVl.setLong(1, tinChiTieu1);
                try (ResultSet rs = qVl.executeQuery()) {
                    assertTrue(rs.next());
                    assertEquals("dadong", rs.getString(1));
                }
            }

            try (CallableStatement upd2 = conn.prepareCall("CALL sp_capnhattrangthaidon(?, ?, ?, ?)")) {
                upd2.setLong(1, don2);
                upd2.setLong(2, 2L);
                upd2.setString(3, "trungtuyen");
                upd2.setString(4, "Co gang chot vuot chi tieu");
                SQLException ex = assertThrows(SQLException.class, upd2::execute);
                assertTrue(ex.getMessage().contains("VUOT_CHI_TIEU"));
            }
        }
    }

    @Test
    void t14_spDuyetViecLamVaOutboxKiemTraQuyenAdmin() throws SQLException {
        try (Connection conn = moketnoi()) {
            long tin = taotinmaucothanhcong(conn, 2, "choduyet");
            try (CallableStatement csErr = conn.prepareCall("CALL sp_duyetvieclamvaoutbox(?, ?, ?, ?)")) {
                csErr.setLong(1, tin);
                csErr.setLong(2, 4L);
                csErr.setString(3, "dangtuyen");
                csErr.setString(4, "Ung vien thu duyet");
                SQLException ex = assertThrows(SQLException.class, csErr::execute);
                assertTrue(ex.getMessage().contains("KHONG_CO_QUYEN_QUAN_TRI"));
            }

            try (CallableStatement csOk = conn.prepareCall("CALL sp_duyetvieclamvaoutbox(?, ?, ?, ?)")) {
                csOk.setLong(1, tin);
                csOk.setLong(2, 1L);
                csOk.setString(3, "dangtuyen");
                csOk.setString(4, "Admin phe duyet");
                csOk.execute();
            }

            try (PreparedStatement qOut = conn.prepareStatement(
                    "SELECT COUNT(*) FROM sukienoutbox WHERE loaidoituong = 'vieclam' AND madoituong = ? AND loaisukien = 'duyettin'")) {
                qOut.setLong(1, tin);
                try (ResultSet rs = qOut.executeQuery()) {
                    rs.next();
                    assertEquals(1, rs.getInt(1));
                }
            }
        }
    }

    @Test
    void t15_triggerKiemToanGhiNhatKyJsonbKhiThayDoiViecLam() throws SQLException {
        try (Connection conn = moketnoi()) {
            long tin = taotinmaucothanhcong(conn, 2, "dangtuyen");
            try (PreparedStatement upd = conn.prepareStatement(
                    "UPDATE vieclam SET tieude = 'Tieu de da sua kiem toan' WHERE mavieclam = ?")) {
                upd.setLong(1, tin);
                upd.executeUpdate();
            }

            try (PreparedStatement q = conn.prepareStatement(
                    "SELECT COUNT(*) FROM nhatkykiemtoan WHERE tenbang = 'vieclam' AND mabanghi = ? AND hanhdong = 'UPDATE'")) {
                q.setLong(1, tin);
                try (ResultSet rs = q.executeQuery()) {
                    rs.next();
                    assertTrue(rs.getInt(1) >= 1);
                }
            }
        }
    }

    @Test
    void t16_phanQuyenToiThieuVaiTroBaoCaoCamDocBangNhayCam() throws SQLException {
        try (Connection conn = moketnoi()) {
            conn.setAutoCommit(false);
            try (Statement st = conn.createStatement()) {
                st.execute("SET LOCAL ROLE vaitrobaocao");
                try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM v_nguoidungcongkhai")) {
                    assertTrue(rs.next());
                }
                SQLException ex = assertThrows(SQLException.class,
                        () -> st.executeQuery("SELECT COUNT(*) FROM nguoidung"));
                assertEquals("42501", ex.getSQLState());
            } finally {
                conn.rollback();
            }
        }
    }
}
