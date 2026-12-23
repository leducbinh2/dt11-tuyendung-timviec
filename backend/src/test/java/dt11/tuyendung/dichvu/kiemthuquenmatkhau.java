package dt11.tuyendung.dichvu;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import dt11.tuyendung.baomat.dichvujwt;
import dt11.tuyendung.cauhinh.ngoailehethong;
import dt11.tuyendung.kho.congtykho;
import dt11.tuyendung.kho.donungtuyenkho;
import dt11.tuyendung.kho.hosocvkho;
import dt11.tuyendung.kho.kynangkho;
import dt11.tuyendung.kho.lichphongvankho;
import dt11.tuyendung.kho.lichsutrangthaikho;
import dt11.tuyendung.kho.maxacthucmatkhaukho;
import dt11.tuyendung.kho.nguoidungkho;
import dt11.tuyendung.kho.sukienoutboxkho;
import dt11.tuyendung.kho.thongbaokho;
import dt11.tuyendung.kho.vaitrokho;
import dt11.tuyendung.kho.viecdaluukho;
import dt11.tuyendung.kho.vieclamkho;
import dt11.tuyendung.kho.vieclamkynangkho;
import dt11.tuyendung.mohinh.phanhoikiemtravaitro;
import dt11.tuyendung.mohinh.phanhoiquenmatkhau;
import dt11.tuyendung.mohinh.yeucaudatlaimatkhau;
import dt11.tuyendung.mohinh.yeucauquenmatkhau;
import dt11.tuyendung.thucthe.maxacthucmatkhau;
import dt11.tuyendung.thucthe.nguoidung;
import dt11.tuyendung.thucthe.vaitro;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

public class kiemthuquenmatkhau {
    private nguoidungkho nguoidungkho;
    private vaitrokho vaitrokho;
    private thongbaokho thongbaokho;
    private maxacthucmatkhaukho maxacthucmatkhaukho;
    private PasswordEncoder mahoamatkhau;
    private nghiepvudichvu dichvu;

    @BeforeEach
    void khoitao() {
        nguoidungkho = mock(nguoidungkho.class);
        vaitrokho = mock(vaitrokho.class);
        thongbaokho = mock(thongbaokho.class);
        maxacthucmatkhaukho = mock(maxacthucmatkhaukho.class);
        mahoamatkhau = new BCryptPasswordEncoder();

        dichvu = new nghiepvudichvu(
                nguoidungkho,
                vaitrokho,
                mock(congtykho.class),
                mock(vieclamkho.class),
                mock(kynangkho.class),
                mock(vieclamkynangkho.class),
                mock(hosocvkho.class),
                mock(donungtuyenkho.class),
                mock(lichsutrangthaikho.class),
                mock(lichphongvankho.class),
                mock(viecdaluukho.class),
                thongbaokho,
                mock(sukienoutboxkho.class),
                maxacthucmatkhaukho,
                mahoamatkhau,
                mock(dichvujwt.class),
                mock(hotrovieclamdichvu.class),
                mock(dongbooutboxdichvu.class));
    }

    private nguoidung taonguoidung(Long ma, String email, Long mavaitro, String trangthai) {
        nguoidung ng = new nguoidung();
        ng.datmanguoidung(ma);
        ng.dathovaten("Nguoi dung thu nghiem");
        ng.datemail(email);
        ng.datmatkhau(mahoamatkhau.encode("Password@123"));
        ng.datmavaitro(mavaitro);
        ng.dattrangthai(trangthai);
        return ng;
    }

    private vaitro taovaitro(Long ma, String ten) {
        vaitro vt = new vaitro();
        vt.datmavaitro(ma);
        vt.dattenvaitro(ten);
        return vt;
    }

    @Test
    void quenmatkhau_ungvien_thanhcong() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("  UNGVIEN@jobportal.vn ");
        yc.datvaitro("ungvien");

        phanhoiquenmatkhau kq = dichvu.xulyyeucauquenmatkhau(yc);

        assertEquals("ungvien@jobportal.vn", kq.layemail());
        assertEquals("ungvien", kq.laytenvaitro());
        assertNotNull(kq.laymaxacthuc());
        assertTrue(kq.laymaxacthuc().matches("\\d{6}"));
        assertEquals(600, kq.laythoigianhieulucgiay());

        verify(maxacthucmatkhaukho).vohieuhoatatca(3L);
        ArgumentCaptor<maxacthucmatkhau> luu = ArgumentCaptor.forClass(maxacthucmatkhau.class);
        verify(maxacthucmatkhaukho).save(luu.capture());
        assertTrue(mahoamatkhau.matches(kq.laymaxacthuc(), luu.getValue().laymaxacthuc()));
        assertFalse(luu.getValue().laydasudung());
        verify(thongbaokho).save(any());
    }

    @Test
    void quenmatkhau_nhatuyendung_hr_thanhcong() {
        nguoidung hr = taonguoidung(2L, "hrfpt@jobportal.vn", 2L, "hoatdong");
        when(nguoidungkho.timtheoemail("hrfpt@jobportal.vn")).thenReturn(Optional.of(hr));
        when(vaitrokho.findById(2L)).thenReturn(Optional.of(taovaitro(2L, "nhatuyendung")));

        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("hrfpt@jobportal.vn");
        yc.datvaitro("nhatuyendung");

        phanhoiquenmatkhau kq = dichvu.xulyyeucauquenmatkhau(yc);

        assertEquals("hrfpt@jobportal.vn", kq.layemail());
        assertEquals("nhatuyendung", kq.laytenvaitro());
        assertTrue(kq.laymaxacthuc().matches("\\d{6}"));
        verify(maxacthucmatkhaukho).save(any());
    }

    @Test
    void quenmatkhau_quantrivien_bituchoi_403() {
        nguoidung admin = taonguoidung(1L, "quantri@jobportal.vn", 1L, "hoatdong");
        when(nguoidungkho.timtheoemail("quantri@jobportal.vn")).thenReturn(Optional.of(admin));
        when(vaitrokho.findById(1L)).thenReturn(Optional.of(taovaitro(1L, "quantrivien")));

        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("quantri@jobportal.vn");
        yc.datvaitro("ungvien");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulyyeucauquenmatkhau(yc));
        assertEquals(HttpStatus.FORBIDDEN, loi.laymatrangthai());
        verify(maxacthucmatkhaukho, never()).save(any());
    }

    @Test
    void quenmatkhau_truyenvaitroquantrivien_bituchoi_403() {
        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datvaitro("quantrivien");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulyyeucauquenmatkhau(yc));
        assertEquals(HttpStatus.FORBIDDEN, loi.laymatrangthai());
        verify(nguoidungkho, never()).timtheoemail(any());
    }

    @Test
    void quenmatkhau_taikhoanbikhoa_bituchoi_403() {
        nguoidung uv = taonguoidung(4L, "khoa@jobportal.vn", 3L, "bikhoa");
        when(nguoidungkho.timtheoemail("khoa@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("khoa@jobportal.vn");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulyyeucauquenmatkhau(yc));
        assertEquals(HttpStatus.FORBIDDEN, loi.laymatrangthai());
    }

    @Test
    void quenmatkhau_emailkhongtontai_404() {
        when(nguoidungkho.timtheoemail("khongco@jobportal.vn")).thenReturn(Optional.empty());

        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("khongco@jobportal.vn");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulyyeucauquenmatkhau(yc));
        assertEquals(HttpStatus.NOT_FOUND, loi.laymatrangthai());
    }

    @Test
    void datlaimatkhau_thanhcong_capnhatmatkhau() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        maxacthucmatkhau ban = new maxacthucmatkhau();
        ban.datmamaxacthuc(10L);
        ban.datmanguoidung(3L);
        ban.datmaxacthuc(mahoamatkhau.encode("123456"));
        ban.datthoigianhethan(LocalDateTime.now().plusMinutes(5));
        ban.datdasudung(false);
        ban.datsolannhapsai(0);
        when(maxacthucmatkhaukho.timconhieuluc(3L)).thenReturn(List.of(ban));

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datmaxacthuc("123456");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        Map<String, String> kq = dichvu.xulydatlaimatkhau(yc);

        assertNotNull(kq.get("thongbao"));
        assertTrue(ban.laydasudung());
        assertTrue(mahoamatkhau.matches("MatKhauMoi@2026", uv.laymatkhau()));
        verify(nguoidungkho).save(uv);
        verify(thongbaokho).save(any());
    }

    @Test
    void datlaimatkhau_quantrivien_bituchoi_403() {
        nguoidung admin = taonguoidung(1L, "quantri@jobportal.vn", 1L, "hoatdong");
        when(nguoidungkho.timtheoemail("quantri@jobportal.vn")).thenReturn(Optional.of(admin));
        when(vaitrokho.findById(1L)).thenReturn(Optional.of(taovaitro(1L, "quantrivien")));

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("quantri@jobportal.vn");
        yc.datmaxacthuc("123456");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulydatlaimatkhau(yc));
        assertEquals(HttpStatus.FORBIDDEN, loi.laymatrangthai());
        verify(nguoidungkho, never()).save(any());
    }

    @Test
    void datlaimatkhau_nhapsai5lan_vohieuhoama() {
        nguoidung hr = taonguoidung(2L, "hrfpt@jobportal.vn", 2L, "hoatdong");
        when(nguoidungkho.timtheoemail("hrfpt@jobportal.vn")).thenReturn(Optional.of(hr));
        when(vaitrokho.findById(2L)).thenReturn(Optional.of(taovaitro(2L, "nhatuyendung")));

        maxacthucmatkhau ban = new maxacthucmatkhau();
        ban.datmanguoidung(2L);
        ban.datmaxacthuc(mahoamatkhau.encode("654321"));
        ban.datthoigianhethan(LocalDateTime.now().plusMinutes(5));
        ban.datdasudung(false);
        ban.datsolannhapsai(4);
        when(maxacthucmatkhaukho.timconhieuluc(2L)).thenReturn(List.of(ban));

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("hrfpt@jobportal.vn");
        yc.datmaxacthuc("000000");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulydatlaimatkhau(yc));
        assertEquals(HttpStatus.BAD_REQUEST, loi.laymatrangthai());
        assertEquals(5, ban.laysolannhapsai());
        assertTrue(ban.laydasudung());
        verify(nguoidungkho, never()).save(any());
    }

    @Test
    void datlaimatkhau_mahethan_400() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        maxacthucmatkhau ban = new maxacthucmatkhau();
        ban.datmanguoidung(3L);
        ban.datmaxacthuc(mahoamatkhau.encode("123456"));
        ban.datthoigianhethan(LocalDateTime.now().minusMinutes(1));
        ban.datdasudung(false);
        when(maxacthucmatkhaukho.timconhieuluc(3L)).thenReturn(List.of(ban));

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datmaxacthuc("123456");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulydatlaimatkhau(yc));
        assertEquals(HttpStatus.BAD_REQUEST, loi.laymatrangthai());
        assertTrue(ban.laydasudung());
    }

    @Test
    void quenmatkhau_truyenvaitrokhonghople_bituchoi_403() {
        yeucauquenmatkhau yc = new yeucauquenmatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datvaitro("khach");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulyyeucauquenmatkhau(yc));
        assertEquals(HttpStatus.FORBIDDEN, loi.laymatrangthai());
        verify(nguoidungkho, never()).timtheoemail(any());
    }

    @Test
    void datlaimatkhau_nhapsai1lan_tangsolannhapsai_vabaosolanconlai() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        maxacthucmatkhau ban = new maxacthucmatkhau();
        ban.datmanguoidung(3L);
        ban.datmaxacthuc(mahoamatkhau.encode("654321"));
        ban.datthoigianhethan(LocalDateTime.now().plusMinutes(5));
        ban.datdasudung(false);
        ban.datsolannhapsai(1);
        when(maxacthucmatkhaukho.timconhieuluc(3L)).thenReturn(List.of(ban));

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datmaxacthuc("000000");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulydatlaimatkhau(yc));
        assertEquals(HttpStatus.BAD_REQUEST, loi.laymatrangthai());
        assertEquals(2, ban.laysolannhapsai());
        assertFalse(ban.laydasudung());
        assertTrue(loi.getMessage().contains("con 3 lan thu"));
        verify(maxacthucmatkhaukho).save(ban);
    }

    @Test
    void datlaimatkhau_khongcoma_400() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));
        when(maxacthucmatkhaukho.timconhieuluc(3L)).thenReturn(List.of());

        yeucaudatlaimatkhau yc = new yeucaudatlaimatkhau();
        yc.datemail("ungvien@jobportal.vn");
        yc.datmaxacthuc("123456");
        yc.datmatkhaumoi("MatKhauMoi@2026");

        ngoailehethong loi = assertThrows(ngoailehethong.class, () -> dichvu.xulydatlaimatkhau(yc));
        assertEquals(HttpStatus.BAD_REQUEST, loi.laymatrangthai());
    }

    @Test
    void kiemtravaitro_quantrivien_khongchophepquenmatkhau() {
        nguoidung admin = taonguoidung(1L, "quantri@jobportal.vn", 1L, "hoatdong");
        when(nguoidungkho.timtheoemail("quantri@jobportal.vn")).thenReturn(Optional.of(admin));
        when(vaitrokho.findById(1L)).thenReturn(Optional.of(taovaitro(1L, "quantrivien")));

        phanhoikiemtravaitro kq = dichvu.kiemtravaitrotheoemail("  QUANTRI@jobportal.vn ");

        assertTrue(kq.laytontai());
        assertEquals("quantrivien", kq.laytenvaitro());
        assertFalse(kq.laychophepquenmatkhau());
    }

    @Test
    void kiemtravaitro_nhatuyendung_chophepquenmatkhau() {
        nguoidung hr = taonguoidung(2L, "hrfpt@jobportal.vn", 2L, "hoatdong");
        when(nguoidungkho.timtheoemail("hrfpt@jobportal.vn")).thenReturn(Optional.of(hr));
        when(vaitrokho.findById(2L)).thenReturn(Optional.of(taovaitro(2L, "nhatuyendung")));

        phanhoikiemtravaitro kq = dichvu.kiemtravaitrotheoemail("hrfpt@jobportal.vn");

        assertTrue(kq.laytontai());
        assertEquals("nhatuyendung", kq.laytenvaitro());
        assertTrue(kq.laychophepquenmatkhau());
    }

    @Test
    void kiemtravaitro_ungvien_chophepquenmatkhau() {
        nguoidung uv = taonguoidung(3L, "ungvien@jobportal.vn", 3L, "hoatdong");
        when(nguoidungkho.timtheoemail("ungvien@jobportal.vn")).thenReturn(Optional.of(uv));
        when(vaitrokho.findById(3L)).thenReturn(Optional.of(taovaitro(3L, "ungvien")));

        phanhoikiemtravaitro kq = dichvu.kiemtravaitrotheoemail("ungvien@jobportal.vn");

        assertTrue(kq.laytontai());
        assertEquals("ungvien", kq.laytenvaitro());
        assertTrue(kq.laychophepquenmatkhau());
    }

    @Test
    void kiemtravaitro_khongtontaihoacrong_travefalse() {
        when(nguoidungkho.timtheoemail("khongco@jobportal.vn")).thenReturn(Optional.empty());

        phanhoikiemtravaitro kq1 = dichvu.kiemtravaitrotheoemail("khongco@jobportal.vn");
        assertFalse(kq1.laytontai());
        assertNull(kq1.laytenvaitro());
        assertFalse(kq1.laychophepquenmatkhau());

        phanhoikiemtravaitro kq2 = dichvu.kiemtravaitrotheoemail("   ");
        assertFalse(kq2.laytontai());
        assertNull(kq2.laytenvaitro());
        assertFalse(kq2.laychophepquenmatkhau());
    }
}
