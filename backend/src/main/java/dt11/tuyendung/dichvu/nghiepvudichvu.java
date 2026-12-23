package dt11.tuyendung.dichvu;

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
import dt11.tuyendung.mohinh.donungtuyenchitiet;
import dt11.tuyendung.mohinh.phanhoikiemtravaitro;
import dt11.tuyendung.mohinh.phanhoiquenmatkhau;
import dt11.tuyendung.mohinh.phanhoixacthuc;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.mohinh.yeucaucapnhattrangthai;
import dt11.tuyendung.mohinh.yeucaucongty;
import dt11.tuyendung.mohinh.yeucaudangky;
import dt11.tuyendung.mohinh.yeucaudangnhap;
import dt11.tuyendung.mohinh.yeucaudatlaimatkhau;
import dt11.tuyendung.mohinh.yeucauhosocv;
import dt11.tuyendung.mohinh.yeucaukynang;
import dt11.tuyendung.mohinh.yeucaulichphongvan;
import dt11.tuyendung.mohinh.yeucaunopdon;
import dt11.tuyendung.mohinh.yeucauquenmatkhau;
import dt11.tuyendung.mohinh.yeucauvieclam;
import dt11.tuyendung.thucthe.congty;
import dt11.tuyendung.thucthe.donungtuyen;
import dt11.tuyendung.thucthe.hosocv;
import dt11.tuyendung.thucthe.khoaviecdaluu;
import dt11.tuyendung.thucthe.kynang;
import dt11.tuyendung.thucthe.lichphongvan;
import dt11.tuyendung.thucthe.lichsutrangthai;
import dt11.tuyendung.thucthe.maxacthucmatkhau;
import dt11.tuyendung.thucthe.nguoidung;
import dt11.tuyendung.thucthe.sukienoutbox;
import dt11.tuyendung.thucthe.thongbao;
import dt11.tuyendung.thucthe.vaitro;
import dt11.tuyendung.thucthe.viecdaluu;
import dt11.tuyendung.thucthe.vieclam;
import dt11.tuyendung.thucthe.vieclamkynang;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.sql.CallableStatement;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.hibernate.Session;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class nghiepvudichvu {
    private static final SecureRandom bongaunhien = new SecureRandom();
    private static final int thoigianhieulucphut = 10;
    private static final int solannhapsaitoida = 5;

    private final nguoidungkho nguoidungkho;
    private final vaitrokho vaitrokho;
    private final congtykho congtykho;
    private final vieclamkho vieclamkho;
    private final kynangkho kynangkho;
    private final vieclamkynangkho vieclamkynangkho;
    private final hosocvkho hosocvkho;
    private final donungtuyenkho donungtuyenkho;
    private final lichsutrangthaikho lichsutrangthaikho;
    private final lichphongvankho lichphongvankho;
    private final viecdaluukho viecdaluukho;
    private final thongbaokho thongbaokho;
    private final sukienoutboxkho sukienoutboxkho;
    private final maxacthucmatkhaukho maxacthucmatkhaukho;
    private final PasswordEncoder mahoamatkhau;
    private final dichvujwt dichvujwt;
    private final hotrovieclamdichvu hotrovieclamdichvu;
    private final dongbooutboxdichvu dongbooutboxdichvu;

    @PersistenceContext
    private EntityManager quanlythucthe;

    public nghiepvudichvu(
            nguoidungkho nguoidungkho,
            vaitrokho vaitrokho,
            congtykho congtykho,
            vieclamkho vieclamkho,
            kynangkho kynangkho,
            vieclamkynangkho vieclamkynangkho,
            hosocvkho hosocvkho,
            donungtuyenkho donungtuyenkho,
            lichsutrangthaikho lichsutrangthaikho,
            lichphongvankho lichphongvankho,
            viecdaluukho viecdaluukho,
            thongbaokho thongbaokho,
            sukienoutboxkho sukienoutboxkho,
            maxacthucmatkhaukho maxacthucmatkhaukho,
            PasswordEncoder mahoamatkhau,
            dichvujwt dichvujwt,
            hotrovieclamdichvu hotrovieclamdichvu,
            dongbooutboxdichvu dongbooutboxdichvu) {
        this.nguoidungkho = nguoidungkho;
        this.vaitrokho = vaitrokho;
        this.congtykho = congtykho;
        this.vieclamkho = vieclamkho;
        this.kynangkho = kynangkho;
        this.vieclamkynangkho = vieclamkynangkho;
        this.hosocvkho = hosocvkho;
        this.donungtuyenkho = donungtuyenkho;
        this.lichsutrangthaikho = lichsutrangthaikho;
        this.lichphongvankho = lichphongvankho;
        this.viecdaluukho = viecdaluukho;
        this.thongbaokho = thongbaokho;
        this.sukienoutboxkho = sukienoutboxkho;
        this.maxacthucmatkhaukho = maxacthucmatkhaukho;
        this.mahoamatkhau = mahoamatkhau;
        this.dichvujwt = dichvujwt;
        this.hotrovieclamdichvu = hotrovieclamdichvu;
        this.dongbooutboxdichvu = dongbooutboxdichvu;
    }

    public phanhoixacthuc xulydangnhap(yeucaudangnhap yc) {
        nguoidung ng = nguoidungkho.timtheoemail(yc.layemail().trim())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.UNAUTHORIZED, "Email hoac mat khau khong dung"));
        if (!"hoatdong".equals(ng.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Tai khoan da bi khoa, vui long lien he quan tri vien");
        }
        if (!mahoamatkhau.matches(yc.laymatkhau(), ng.laymatkhau())) {
            throw new ngoailehethong(HttpStatus.UNAUTHORIZED, "Email hoac mat khau khong dung");
        }
        vaitro vt = vaitrokho.findById(ng.laymavaitro())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.INTERNAL_SERVER_ERROR, "Khong tim thay vai tro"));
        congty ct = congtykho.timtheomanguoidung(ng.laymanguoidung()).orElse(null);
        String token = dichvujwt.taotoken(ng.laymanguoidung(), ng.layemail(), vt.laytenvaitro());
        return new phanhoixacthuc(
                token,
                ng.laymanguoidung(),
                ng.layhovaten(),
                ng.layemail(),
                vt.laytenvaitro(),
                ct != null ? ct.laymacongty() : null,
                ng.laytrangthai());
    }

    @Transactional
    public phanhoixacthuc xulydangky(yeucaudangky yc) {
        if (nguoidungkho.timtheoemail(yc.layemail()).isPresent()) {
            throw new ngoailehethong(HttpStatus.CONFLICT, "Email nay da duoc su dung");
        }
        String tenvaitro = "nhatuyendung".equals(yc.layvaitro()) ? "nhatuyendung" : "ungvien";
        vaitro vt = vaitrokho.timtheotenvaitro(tenvaitro)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.BAD_REQUEST, "Vai tro khong hop le"));

        nguoidung ng = new nguoidung();
        ng.dathovaten(yc.layhovaten().trim());
        ng.datemail(yc.layemail().trim().toLowerCase());
        ng.datmatkhau(mahoamatkhau.encode(yc.laymatkhau()));
        ng.datsodienthoai(yc.laysodienthoai());
        ng.datmavaitro(vt.laymavaitro());
        ng.dattrangthai("hoatdong");
        ng.datngaytao(LocalDateTime.now());
        ng.datngaycapnhat(LocalDateTime.now());
        ng = nguoidungkho.save(ng);

        Long macongty = null;
        if ("nhatuyendung".equals(tenvaitro)) {
            congty ct = new congty();
            ct.datmanguoidung(ng.laymanguoidung());
            String tenct = (yc.laytencongty() != null && !yc.laytencongty().isBlank())
                    ? yc.laytencongty().trim()
                    : "Cong ty cua " + ng.layhovaten();
            ct.dattencongty(tenct);
            ct.datthanhpho(yc.laythanhpho() != null && !yc.laythanhpho().isBlank() ? yc.laythanhpho() : "Ha Noi");
            ct.dattrangthai("choduyet");
            ct.datlogo("https://ui-avatars.com/api/?name=" + URLEncoder.encode(tenct, StandardCharsets.UTF_8) + "&background=059669&color=fff&bold=true");
            ct = congtykho.save(ct);
            macongty = ct.laymacongty();
        }

        String token = dichvujwt.taotoken(ng.laymanguoidung(), ng.layemail(), tenvaitro);
        return new phanhoixacthuc(token, ng.laymanguoidung(), ng.layhovaten(), ng.layemail(), tenvaitro, macongty, ng.laytrangthai());
    }

    @Transactional
    public phanhoiquenmatkhau xulyyeucauquenmatkhau(yeucauquenmatkhau yc) {
        String vaitrochon = yc.layvaitro() != null ? yc.layvaitro().trim().toLowerCase() : "";
        if (!vaitrochon.isEmpty() && !"ungvien".equals(vaitrochon) && !"nhatuyendung".equals(vaitrochon)) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Chuc nang quen mat khau chi ap dung cho tai khoan Ung vien va HR");
        }
        String emailchuan = yc.layemail().trim().toLowerCase();
        nguoidung ng = nguoidungkho.timtheoemail(emailchuan)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tai khoan voi email nay"));
        vaitro vt = vaitrokho.findById(ng.laymavaitro())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.INTERNAL_SERVER_ERROR, "Khong tim thay vai tro"));
        String tenvaitro = vt.laytenvaitro();
        if (!"ungvien".equals(tenvaitro) && !"nhatuyendung".equals(tenvaitro)) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Chuc nang quen mat khau chi ap dung cho tai khoan Ung vien va HR");
        }
        if (!"hoatdong".equals(ng.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Tai khoan da bi khoa, vui long lien he quan tri vien");
        }

        maxacthucmatkhaukho.vohieuhoatatca(ng.laymanguoidung());

        String maotp = String.format("%06d", bongaunhien.nextInt(1_000_000));
        LocalDateTime baygio = LocalDateTime.now();
        LocalDateTime hethan = baygio.plusMinutes(thoigianhieulucphut);

        maxacthucmatkhau ban = new maxacthucmatkhau();
        ban.datmanguoidung(ng.laymanguoidung());
        ban.datmaxacthuc(mahoamatkhau.encode(maotp));
        ban.datthoigianhethan(hethan);
        ban.datdasudung(false);
        ban.datsolannhapsai(0);
        ban.datngaytao(baygio);
        maxacthucmatkhaukho.save(ban);

        thongbao tb = new thongbao();
        tb.datmanguoidung(ng.laymanguoidung());
        tb.dattieude("Yeu cau khoi phuc mat khau");
        tb.datnoidung("He thong da tao ma xac thuc dat lai mat khau cho tai khoan cua ban. Ma co hieu luc trong 10 phut.");
        tb.datloai("baomat");
        tb.datdadoc(false);
        tb.datngaytao(baygio);
        thongbaokho.save(tb);

        return new phanhoiquenmatkhau(
                "Da tao ma xac thuc dat lai mat khau thanh cong",
                ng.layemail(),
                tenvaitro,
                maotp,
                hethan,
                thoigianhieulucphut * 60);
    }

    @Transactional(noRollbackFor = ngoailehethong.class)
    public Map<String, String> xulydatlaimatkhau(yeucaudatlaimatkhau yc) {
        String emailchuan = yc.layemail().trim().toLowerCase();
        nguoidung ng = nguoidungkho.timtheoemail(emailchuan)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tai khoan voi email nay"));
        vaitro vt = vaitrokho.findById(ng.laymavaitro())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.INTERNAL_SERVER_ERROR, "Khong tim thay vai tro"));
        String tenvaitro = vt.laytenvaitro();
        if (!"ungvien".equals(tenvaitro) && !"nhatuyendung".equals(tenvaitro)) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Chuc nang quen mat khau chi ap dung cho tai khoan Ung vien va HR");
        }
        if (!"hoatdong".equals(ng.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Tai khoan da bi khoa, vui long lien he quan tri vien");
        }

        List<maxacthucmatkhau> dsm = maxacthucmatkhaukho.timconhieuluc(ng.laymanguoidung());
        if (dsm.isEmpty()) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Ma xac thuc khong ton tai hoac da duoc su dung");
        }

        maxacthucmatkhau ban = dsm.get(0);
        LocalDateTime baygio = LocalDateTime.now();
        if (ban.laythoigianhethan().isBefore(baygio)) {
            ban.datdasudung(true);
            maxacthucmatkhaukho.save(ban);
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Ma xac thuc da het han, vui long yeu cau ma moi");
        }

        if (!mahoamatkhau.matches(yc.laymaxacthuc().trim(), ban.laymaxacthuc())) {
            int solan = (ban.laysolannhapsai() != null ? ban.laysolannhapsai() : 0) + 1;
            ban.datsolannhapsai(solan);
            if (solan >= solannhapsaitoida) {
                ban.datdasudung(true);
                maxacthucmatkhaukho.save(ban);
                throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Ban da nhap sai ma xac thuc qua 5 lan, vui long yeu cau ma moi");
            }
            maxacthucmatkhaukho.save(ban);
            int conlai = solannhapsaitoida - solan;
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Ma xac thuc khong chinh xac (con " + conlai + " lan thu)");
        }

        ban.datdasudung(true);
        maxacthucmatkhaukho.save(ban);

        ng.datmatkhau(mahoamatkhau.encode(yc.laymatkhaumoi()));
        ng.datngaycapnhat(baygio);
        nguoidungkho.save(ng);

        thongbao tb = new thongbao();
        tb.datmanguoidung(ng.laymanguoidung());
        tb.dattieude("Dat lai mat khau thanh cong");
        tb.datnoidung("Mat khau tai khoan cua ban vua duoc thay doi thanh cong.");
        tb.datloai("baomat");
        tb.datdadoc(false);
        tb.datngaytao(baygio);
        thongbaokho.save(tb);

        return Map.of("thongbao", "Dat lai mat khau thanh cong, vui long dang nhap bang mat khau moi");
    }

    public phanhoikiemtravaitro kiemtravaitrotheoemail(String email) {
        if (email == null || email.trim().isEmpty() || !email.contains("@")) {
            return new phanhoikiemtravaitro(false, null, false);
        }
        String emailchuan = email.trim().toLowerCase();
        nguoidung ng = nguoidungkho.timtheoemail(emailchuan).orElse(null);
        if (ng == null) {
            return new phanhoikiemtravaitro(false, null, false);
        }
        vaitro vt = vaitrokho.findById(ng.laymavaitro()).orElse(null);
        if (vt == null) {
            return new phanhoikiemtravaitro(false, null, false);
        }
        String tenvaitro = vt.laytenvaitro();
        boolean chophep = "ungvien".equals(tenvaitro) || "nhatuyendung".equals(tenvaitro);
        return new phanhoikiemtravaitro(true, tenvaitro, chophep);
    }

    public phanhoixacthuc laythongtincanhan(nguoidung ng) {
        vaitro vt = vaitrokho.findById(ng.laymavaitro())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay vai tro"));
        congty ct = congtykho.timtheomanguoidung(ng.laymanguoidung()).orElse(null);
        return new phanhoixacthuc(null, ng.laymanguoidung(), ng.layhovaten(), ng.layemail(), vt.laytenvaitro(),
                ct != null ? ct.laymacongty() : null, ng.laytrangthai());
    }

    public vieclamchitiet laychitietvieclam(Long mavieclam, Long manguoidung) {
        vieclam vl = vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        return hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung);
    }

    public List<Map<String, Object>> laydanhsachcongty(boolean chitraduyet) {
        List<congty> ds = chitraduyet ? congtykho.timtheotrangthai("daduyet") : congtykho.laytatcasapxep();
        List<Map<String, Object>> kq = new ArrayList<>();
        for (congty ct : ds) {
            Map<String, Object> muc = new LinkedHashMap<>();
            muc.put("macongty", ct.laymacongty());
            muc.put("manguoidung", ct.laymanguoidung());
            muc.put("tencongty", ct.laytencongty());
            muc.put("masothue", ct.laymasothue());
            muc.put("quymo", ct.layquymo());
            muc.put("diachi", ct.laydiachi());
            muc.put("thanhpho", ct.laythanhpho());
            muc.put("trangweb", ct.laytrangweb());
            muc.put("logo", ct.laylogo());
            muc.put("gioithieu", ct.laygioithieu());
            muc.put("trangthai", ct.laytrangthai());
            muc.put("ngaytao", ct.layngaytao());
            muc.put("soviecdangtuyen", vieclamkho.timtheomacongtyvatrangthai(ct.laymacongty(), "dangtuyen").size());
            kq.add(muc);
        }
        return kq;
    }

    public Map<String, Object> laychitietcongty(Long macongty, Long manguoidung) {
        congty ct = congtykho.findById(macongty)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay cong ty"));
        List<vieclam> dsvl = vieclamkho.timtheomacongtyvatrangthai(macongty, "dangtuyen");
        List<vieclamchitiet> dsct = new ArrayList<>();
        for (vieclam vl : dsvl) {
            dsct.add(hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung));
        }
        Map<String, Object> kq = new LinkedHashMap<>();
        kq.put("congty", ct);
        kq.put("danhsachvieclam", dsct);
        return kq;
    }

    // --- UNG VIEN ---

    public List<hosocv> laydanhsachcv(Long manguoidung) {
        return hosocvkho.timtheomanguoidung(manguoidung);
    }

    @Transactional
    public hosocv taocv(Long manguoidung, yeucauhosocv yc) {
        List<hosocv> hienco = hosocvkho.timtheomanguoidung(manguoidung);
        boolean datmacdinh = yc.laymacdinh() || hienco.isEmpty();
        if (datmacdinh) {
            hosocvkho.bochonmacdinh(manguoidung);
        }
        hosocv cv = new hosocv();
        cv.datmanguoidung(manguoidung);
        cv.dattieudecv(yc.laytieudecv().trim());
        cv.datduongdancv(yc.layduongdancv().trim());
        cv.dattomtat(yc.laytomtat());
        cv.datkynangcanhan(yc.laykynangcanhan());
        cv.datkinhnghiem(yc.laykinhnghiem());
        cv.datmacdinh(datmacdinh);
        cv.datngaytao(LocalDateTime.now());
        return hosocvkho.save(cv);
    }

    @Transactional
    public hosocv datcvmacdinh(Long manguoidung, Long mahosocv) {
        hosocv cv = hosocvkho.findById(mahosocv)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay ho so CV"));
        if (!cv.laymanguoidung().equals(manguoidung)) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Khong co quyen chinh sua CV nay");
        }
        hosocvkho.bochonmacdinh(manguoidung);
        cv.datmacdinh(true);
        return hosocvkho.save(cv);
    }

    @Transactional
    public void xoacv(Long manguoidung, Long mahosocv) {
        hosocv cv = hosocvkho.findById(mahosocv)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay ho so CV"));
        if (!cv.laymanguoidung().equals(manguoidung)) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Khong co quyen xoa CV nay");
        }
        hosocvkho.delete(cv);
    }

    public List<vieclamchitiet> layviecdaluu(Long manguoidung) {
        List<viecdaluu> ds = viecdaluukho.timtheomanguoidung(manguoidung);
        List<vieclamchitiet> kq = new ArrayList<>();
        for (viecdaluu item : ds) {
            vieclamkho.findById(item.laykhoa().laymavieclam()).ifPresent(vl ->
                    kq.add(hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung)));
        }
        return kq;
    }

    @Transactional
    public Map<String, Object> chuyentrangthailuu(Long manguoidung, Long mavieclam) {
        vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        khoaviecdaluu khoa = new khoaviecdaluu(manguoidung, mavieclam);
        boolean daluu;
        if (viecdaluukho.existsById(khoa)) {
            viecdaluukho.deleteById(khoa);
            daluu = false;
        } else {
            viecdaluukho.save(new viecdaluu(manguoidung, mavieclam));
            daluu = true;
        }
        return Map.of("mavieclam", mavieclam, "daluu", daluu);
    }

    @Transactional
    public donungtuyenchitiet nopdonungtuyen(nguoidung ungvien, yeucaunopdon yc) {
        if (quanlythucthe != null) {
            try {
                Long madon = quanlythucthe.unwrap(Session.class).doReturningWork(ketnoi -> {
                    try (CallableStatement cs = ketnoi.prepareCall("CALL sp_nopdonungtuyen(?, ?, ?, ?, ?)")) {
                        cs.setLong(1, yc.laymavieclam());
                        cs.setLong(2, ungvien.laymanguoidung());
                        cs.setLong(3, yc.laymahosocv());
                        if (yc.laythugioithieu() != null) {
                            cs.setString(4, yc.laythugioithieu());
                        } else {
                            cs.setNull(4, Types.VARCHAR);
                        }
                        cs.setNull(5, Types.BIGINT);
                        cs.registerOutParameter(5, Types.BIGINT);
                        cs.execute();
                        return cs.getLong(5);
                    }
                });
                quanlythucthe.clear();
                donungtuyen don = donungtuyenkho.findById(madon)
                        .orElseThrow(() -> new ngoailehethong(HttpStatus.INTERNAL_SERVER_ERROR, "Khong doc duoc don ung tuyen vua tao"));
                return chuyendoidonchitiet(don);
            } catch (RuntimeException ex) {
                SQLException sqlex = timloisql(ex);
                if (sqlex != null) {
                    throw chuyendoiloisp(sqlex);
                }
                throw ex;
            }
        }

        vieclam vl = vieclamkho.findById(yc.laymavieclam())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!"dangtuyen".equals(vl.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Tin tuyen dung hien khong mo nhan ho so");
        }
        if (donungtuyenkho.timtheovieclamvanguoidung(yc.laymavieclam(), ungvien.laymanguoidung()).isPresent()) {
            throw new ngoailehethong(HttpStatus.CONFLICT, "Ban da ung tuyen vao cong viec nay truoc do");
        }
        hosocv cv = hosocvkho.findById(yc.laymahosocv())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay ho so CV"));
        if (!cv.laymanguoidung().equals(ungvien.laymanguoidung())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ho so CV khong thuoc ve ban");
        }

        donungtuyen don = new donungtuyen();
        don.datmavieclam(vl.laymavieclam());
        don.datmanguoidung(ungvien.laymanguoidung());
        don.datmahosocv(cv.laymahosocv());
        don.dattieudecv(cv.laytieudecv());
        don.datduongdancv(cv.layduongdancv());
        don.datthugioithieu(yc.laythugioithieu());
        don.dattrangthai("danop");
        don.datngaytao(LocalDateTime.now());
        don.datngaycapnhat(LocalDateTime.now());
        don = donungtuyenkho.save(don);

        lichsutrangthai ls = new lichsutrangthai();
        ls.datmadonungtuyen(don.laymadonungtuyen());
        ls.dattrangthaicu(null);
        ls.dattrangthaimoi("danop");
        ls.datghichu("Ung vien nop ho so truc tuyen");
        ls.datnguoicapnhat(ungvien.laymanguoidung());
        ls.datngaytao(LocalDateTime.now());
        lichsutrangthaikho.save(ls);

        thongbao tb = new thongbao();
        tb.datmanguoidung(vl.laymanguoidang());
        tb.dattieude("Co ung vien moi nop ho so");
        tb.datnoidung(ungvien.layhovaten() + " da ung tuyen vao vi tri " + vl.laytieude() + ".");
        tb.datloai("ungtuyenmoi");
        tb.datdadoc(false);
        tb.datngaytao(LocalDateTime.now());
        thongbaokho.save(tb);

        return chuyendoidonchitiet(don);
    }

    public List<donungtuyenchitiet> laylichsuungtuyen(Long manguoidung) {
        List<donungtuyen> ds = donungtuyenkho.timtheomanguoidung(manguoidung);
        List<donungtuyenchitiet> kq = new ArrayList<>();
        for (donungtuyen d : ds) {
            kq.add(chuyendoidonchitiet(d));
        }
        return kq;
    }

    public List<Map<String, Object>> laylichphongvanungvien(Long manguoidung) {
        List<lichphongvan> ds = lichphongvankho.timtheoungvien(manguoidung);
        return ganthongtinphongvan(ds);
    }

    // --- NHA TUYEN DUNG ---

    public congty laycongtycuanhatuyendung(Long manguoidung) {
        return congtykho.timtheomanguoidung(manguoidung)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Tai khoan chua co ho so cong ty"));
    }

    @Transactional
    public congty capnhatcongty(Long manguoidung, yeucaucongty yc) {
        congty ct = congtykho.timtheomanguoidung(manguoidung).orElseGet(() -> {
            congty moi = new congty();
            moi.datmanguoidung(manguoidung);
            moi.dattrangthai("choduyet");
            return moi;
        });
        ct.dattencongty(yc.laytencongty().trim());
        ct.datmasothue(yc.laymasothue());
        ct.datquymo(yc.layquymo());
        ct.datdiachi(yc.laydiachi());
        ct.datthanhpho(yc.laythanhpho());
        ct.dattrangweb(yc.laytrangweb());
        if (yc.laylogo() != null && !yc.laylogo().isBlank()) {
            ct.datlogo(yc.laylogo());
        }
        ct.datgioithieu(yc.laygioithieu());
        ct.datngaycapnhat(LocalDateTime.now());
        return congtykho.save(ct);
    }

    public List<vieclamchitiet> layvieclamcuacongty(Long manguoidung) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        List<vieclam> ds = vieclamkho.timtheomacongty(ct.laymacongty());
        List<vieclamchitiet> kq = new ArrayList<>();
        for (vieclam vl : ds) {
            kq.add(hotrovieclamdichvu.chuyendoichitiet(vl, null));
        }
        return kq;
    }

    @Transactional
    public vieclamchitiet taovieclam(Long manguoidung, yeucauvieclam yc) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        if (!"daduyet".equals(ct.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Cong ty can duoc quan tri vien duyet truoc khi dang tin");
        }
        kiemtraluonghople(yc.layluongtoithieu(), yc.layluongtoida());

        vieclam vl = new vieclam();
        vl.datmacongty(ct.laymacongty());
        vl.datmanguoidang(manguoidung);
        ganthongtinvieclam(vl, yc);
        vl.dattrangthai("dangtuyen");
        vl.datngaytao(LocalDateTime.now());
        vl.datngaycapnhat(LocalDateTime.now());
        vl = vieclamkho.save(vl);

        luukynangvieclam(vl.laymavieclam(), yc.laydanhsachmakynang());
        dongbooutboxdichvu.ghisukienoutbox(vl.laymavieclam(), "taomoi", "{\"tieude\":\"" + lamsachchuoi(vl.laytieude()) + "\"}");
        return hotrovieclamdichvu.chuyendoichitiet(vl, null);
    }

    @Transactional
    public vieclamchitiet suavieclam(Long manguoidung, Long mavieclam, yeucauvieclam yc) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        vieclam vl = vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!vl.laymacongty().equals(ct.laymacongty())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ban khong co quyen sua tin cua cong ty khac");
        }
        kiemtraluonghople(yc.layluongtoithieu(), yc.layluongtoida());
        ganthongtinvieclam(vl, yc);
        vl.datngaycapnhat(LocalDateTime.now());
        vl = vieclamkho.save(vl);

        luukynangvieclam(vl.laymavieclam(), yc.laydanhsachmakynang());
        dongbooutboxdichvu.ghisukienoutbox(vl.laymavieclam(), "capnhat", "{\"tieude\":\"" + lamsachchuoi(vl.laytieude()) + "\"}");
        return hotrovieclamdichvu.chuyendoichitiet(vl, null);
    }

    @Transactional
    public vieclamchitiet doitrangthaivieclamnhatuyendung(Long manguoidung, Long mavieclam, String trangthaimoi) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        vieclam vl = vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!vl.laymacongty().equals(ct.laymacongty())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ban khong co quyen thay doi tin nay");
        }
        if (!List.of("dangtuyen", "dadong").contains(trangthaimoi)) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Trang thai chi co the la dangtuyen hoac dadong");
        }
        vl.dattrangthai(trangthaimoi);
        vl.datngaycapnhat(LocalDateTime.now());
        vl = vieclamkho.save(vl);
        dongbooutboxdichvu.ghisukienoutbox(vl.laymavieclam(), "capnhattrangthai", "{\"trangthai\":\"" + trangthaimoi + "\"}");
        return hotrovieclamdichvu.chuyendoichitiet(vl, null);
    }

    @Transactional
    public void xoavieclamnhatuyendung(Long manguoidung, Long mavieclam) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        vieclam vl = vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!vl.laymacongty().equals(ct.laymacongty())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ban khong co quyen xoa tin nay");
        }
        vieclamkho.delete(vl);
        dongbooutboxdichvu.ghisukienoutbox(mavieclam, "xoa", "{\"mavieclam\":" + mavieclam + "}");
    }

    public List<donungtuyenchitiet> laydonungtuyencuacongty(Long manguoidung) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        List<donungtuyen> ds = donungtuyenkho.timtheomacongty(ct.laymacongty());
        List<donungtuyenchitiet> kq = new ArrayList<>();
        for (donungtuyen d : ds) {
            kq.add(chuyendoidonchitiet(d));
        }
        return kq;
    }

    @Transactional
    public donungtuyenchitiet capnhattrangthaidon(Long manguoidung, Long madonungtuyen, yeucaucapnhattrangthai yc) {
        if (quanlythucthe != null) {
            try {
                quanlythucthe.unwrap(Session.class).doWork(ketnoi -> {
                    try (CallableStatement cs = ketnoi.prepareCall("CALL sp_capnhattrangthaidon(?, ?, ?, ?)")) {
                        cs.setLong(1, madonungtuyen);
                        cs.setLong(2, manguoidung);
                        cs.setString(3, yc.laytrangthai());
                        if (yc.layghichu() != null && !yc.layghichu().isBlank()) {
                            cs.setString(4, yc.layghichu());
                        } else {
                            cs.setNull(4, Types.VARCHAR);
                        }
                        cs.execute();
                    }
                });
                quanlythucthe.clear();
                donungtuyen don = donungtuyenkho.findById(madonungtuyen)
                        .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay don ung tuyen"));
                return chuyendoidonchitiet(don);
            } catch (RuntimeException ex) {
                SQLException sqlex = timloisql(ex);
                if (sqlex != null) {
                    throw chuyendoiloisp(sqlex);
                }
                throw ex;
            }
        }

        congty ct = laycongtycuanhatuyendung(manguoidung);
        donungtuyen don = donungtuyenkho.findById(madonungtuyen)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay don ung tuyen"));
        vieclam vl = vieclamkho.findById(don.laymavieclam())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!vl.laymacongty().equals(ct.laymacongty())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ban khong co quyen duyet ho so cua cong ty khac");
        }
        List<String> hople = List.of("danop", "daxem", "phongvan", "denghi", "trungtuyen", "tuchoi");
        if (!hople.contains(yc.laytrangthai())) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Trang thai ho so khong hop le");
        }

        String trangthaicu = don.laytrangthai();
        don.dattrangthai(yc.laytrangthai());
        if (yc.layghichu() != null && !yc.layghichu().isBlank()) {
            don.datghichunhatuyendung(yc.layghichu());
        }
        don.datngaycapnhat(LocalDateTime.now());
        don = donungtuyenkho.save(don);

        lichsutrangthai ls = new lichsutrangthai();
        ls.datmadonungtuyen(don.laymadonungtuyen());
        ls.dattrangthaicu(trangthaicu);
        ls.dattrangthaimoi(yc.laytrangthai());
        ls.datghichu(yc.layghichu() != null && !yc.layghichu().isBlank()
                ? yc.layghichu()
                : "Nha tuyen dung cap nhat trang thai sang " + yc.laytrangthai());
        ls.datnguoicapnhat(manguoidung);
        ls.datngaytao(LocalDateTime.now());
        lichsutrangthaikho.save(ls);

        thongbao tb = new thongbao();
        tb.datmanguoidung(don.laymanguoidung());
        tb.dattieude("Cap nhat trang thai ung tuyen tu " + ct.laytencongty());
        tb.datnoidung("Ho so vi tri " + vl.laytieude() + " da chuyen sang trang thai: " + yc.laytrangthai() + ".");
        tb.datloai("trangthaidon");
        tb.datdadoc(false);
        tb.datngaytao(LocalDateTime.now());
        thongbaokho.save(tb);

        return chuyendoidonchitiet(don);
    }

    @Transactional
    public lichphongvan datlichphongvan(Long manguoidung, Long madonungtuyen, yeucaulichphongvan yc) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        donungtuyen don = donungtuyenkho.findById(madonungtuyen)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay don ung tuyen"));
        vieclam vl = vieclamkho.findById(don.laymavieclam())
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!vl.laymacongty().equals(ct.laymacongty())) {
            throw new ngoailehethong(HttpStatus.FORBIDDEN, "Ban khong co quyen dat lich cho ho so nay");
        }

        lichphongvan lpv = new lichphongvan();
        lpv.datmadonungtuyen(madonungtuyen);
        lpv.datthoigian(yc.laythoigian());
        lpv.datdiadiem(yc.laydiadiem());
        lpv.dathinhthuc(yc.layhinhthuc() != null ? yc.layhinhthuc() : "tructuyen");
        lpv.datduongdanphonghop(yc.layduongdanphonghop());
        lpv.datghichu(yc.layghichu());
        lpv.dattrangthai("dalenlich");
        lpv.datngaytao(LocalDateTime.now());
        lpv = lichphongvankho.save(lpv);

        if (!"phongvan".equals(don.laytrangthai())) {
            String cu = don.laytrangthai();
            don.dattrangthai("phongvan");
            don.datngaycapnhat(LocalDateTime.now());
            donungtuyenkho.save(don);

            lichsutrangthai ls = new lichsutrangthai();
            ls.datmadonungtuyen(madonungtuyen);
            ls.dattrangthaicu(cu);
            ls.dattrangthaimoi("phongvan");
            ls.datghichu("Dat lich phong van luc " + yc.laythoigian());
            ls.datnguoicapnhat(manguoidung);
            ls.datngaytao(LocalDateTime.now());
            lichsutrangthaikho.save(ls);
        }

        thongbao tb = new thongbao();
        tb.datmanguoidung(don.laymanguoidung());
        tb.dattieude("Lich phong van moi tu " + ct.laytencongty());
        tb.datnoidung("Ban co lich phong van cho vi tri " + vl.laytieude() + " vao luc " + yc.laythoigian() + ".");
        tb.datloai("phongvan");
        tb.datdadoc(false);
        tb.datngaytao(LocalDateTime.now());
        thongbaokho.save(tb);

        return lpv;
    }

    public List<Map<String, Object>> laylichphongvancongty(Long manguoidung) {
        congty ct = laycongtycuanhatuyendung(manguoidung);
        return ganthongtinphongvan(lichphongvankho.timtheocongty(ct.laymacongty()));
    }

    // --- THONG BAO CHUNG ---

    public List<thongbao> laythongbao(Long manguoidung) {
        return thongbaokho.timtheomanguoidung(manguoidung);
    }

    @Transactional
    public void danhdaudadoc(Long manguoidung) {
        thongbaokho.danhdaudadoctatca(manguoidung);
    }

    // --- QUAN TRI VIEN ---

    @Transactional
    public congty duyetcongty(Long macongty, String trangthai) {
        congty ct = congtykho.findById(macongty)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay cong ty"));
        if (!List.of("daduyet", "tuchoi", "choduyet").contains(trangthai)) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Trang thai cong ty khong hop le");
        }
        ct.dattrangthai(trangthai);
        ct.datngaycapnhat(LocalDateTime.now());
        ct = congtykho.save(ct);

        thongbao tb = new thongbao();
        tb.datmanguoidung(ct.laymanguoidung());
        tb.dattieude("Cap nhat trang thai ho so cong ty");
        tb.datnoidung("Ho so cong ty " + ct.laytencongty() + " da duoc chuyen sang trang thai: " + trangthai + ".");
        tb.datloai("hethong");
        tb.datdadoc(false);
        tb.datngaytao(LocalDateTime.now());
        thongbaokho.save(tb);

        return ct;
    }

    public List<vieclamchitiet> laytatcavieclamquantri() {
        List<vieclam> ds = vieclamkho.laytatcasapxep();
        List<vieclamchitiet> kq = new ArrayList<>();
        for (vieclam vl : ds) {
            kq.add(hotrovieclamdichvu.chuyendoichitiet(vl, null));
        }
        return kq;
    }

    @Transactional
    public vieclamchitiet duyetvieclamquantri(Long mavieclam, String trangthai) {
        vieclam vl = vieclamkho.findById(mavieclam)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung"));
        if (!List.of("dangtuyen", "choduyet", "tuchoi", "dadong").contains(trangthai)) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Trang thai tin khong hop le");
        }
        vl.dattrangthai(trangthai);
        vl.datngaycapnhat(LocalDateTime.now());
        vl = vieclamkho.save(vl);
        dongbooutboxdichvu.ghisukienoutbox(vl.laymavieclam(), "duyettin", "{\"trangthai\":\"" + trangthai + "\"}");

        thongbao tb = new thongbao();
        tb.datmanguoidung(vl.laymanguoidang());
        tb.dattieude("Cap nhat trang thai tin tuyen dung");
        tb.datnoidung("Tin tuyen dung " + vl.laytieude() + " da duoc quan tri vien chuyen sang trang thai: " + trangthai + ".");
        tb.datloai("hethong");
        tb.datdadoc(false);
        tb.datngaytao(LocalDateTime.now());
        thongbaokho.save(tb);

        return hotrovieclamdichvu.chuyendoichitiet(vl, null);
    }

    @Transactional
    public void xoavieclamquantri(Long mavieclam) {
        if (!vieclamkho.existsById(mavieclam)) {
            throw new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay tin tuyen dung");
        }
        vieclamkho.deleteById(mavieclam);
        dongbooutboxdichvu.ghisukienoutbox(mavieclam, "xoa", "{\"mavieclam\":" + mavieclam + "}");
    }

    public List<kynang> laytatcakynang() {
        return kynangkho.laytatcasapxep();
    }

    @Transactional
    public kynang taokynang(yeucaukynang yc) {
        if (kynangkho.timtheotenkynang(yc.laytenkynang().trim()).isPresent()) {
            throw new ngoailehethong(HttpStatus.CONFLICT, "Ky nang da ton tai");
        }
        kynang kn = new kynang();
        kn.dattenkynang(yc.laytenkynang().trim());
        kn.datnhomkynang(yc.laynhomkynang() != null && !yc.laynhomkynang().isBlank() ? yc.laynhomkynang().trim() : "Khac");
        kn.datngaytao(LocalDateTime.now());
        return kynangkho.save(kn);
    }

    @Transactional
    public kynang suakynang(Long makynang, yeucaukynang yc) {
        kynang kn = kynangkho.findById(makynang)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay ky nang"));
        String tenmoi = yc.laytenkynang().trim();
        kynangkho.timtheotenkynang(tenmoi).ifPresent(trung -> {
            if (!trung.laymakynang().equals(makynang)) {
                throw new ngoailehethong(HttpStatus.CONFLICT, "Ten ky nang da ton tai");
            }
        });
        kn.dattenkynang(tenmoi);
        kn.datnhomkynang(yc.laynhomkynang() != null && !yc.laynhomkynang().isBlank() ? yc.laynhomkynang().trim() : "Khac");
        return kynangkho.save(kn);
    }

    @Transactional
    public void xoakynang(Long makynang) {
        if (!kynangkho.existsById(makynang)) {
            throw new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay ky nang");
        }
        kynangkho.deleteById(makynang);
    }

    public List<Map<String, Object>> laytatcanguoidung() {
        List<nguoidung> ds = nguoidungkho.laytatcasapxep();
        List<Map<String, Object>> kq = new ArrayList<>();
        for (nguoidung ng : ds) {
            vaitro vt = vaitrokho.findById(ng.laymavaitro()).orElse(null);
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("manguoidung", ng.laymanguoidung());
            m.put("hovaten", ng.layhovaten());
            m.put("email", ng.layemail());
            m.put("sodienthoai", ng.laysodienthoai());
            m.put("mavaitro", ng.laymavaitro());
            m.put("tenvaitro", vt != null ? vt.laytenvaitro() : "");
            m.put("trangthai", ng.laytrangthai());
            m.put("ngaytao", ng.layngaytao());
            kq.add(m);
        }
        return kq;
    }

    @Transactional
    public Map<String, Object> khoamotaikhoan(Long manguoidung, String trangthai, Long maquantrihientai) {
        if (maquantrihientai != null && maquantrihientai.equals(manguoidung) && "bikhoa".equals(trangthai)) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Khong the tu khoa tai khoan quan tri dang dang nhap");
        }
        nguoidung ng = nguoidungkho.findById(manguoidung)
                .orElseThrow(() -> new ngoailehethong(HttpStatus.NOT_FOUND, "Khong tim thay nguoi dung"));
        if (!List.of("hoatdong", "bikhoa").contains(trangthai)) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Trang thai tai khoan khong hop le");
        }
        ng.dattrangthai(trangthai);
        ng.datngaycapnhat(LocalDateTime.now());
        nguoidungkho.save(ng);
        return Map.of("manguoidung", ng.laymanguoidung(), "trangthai", ng.laytrangthai());
    }

    public List<sukienoutbox> laydanhsachoutbox() {
        return sukienoutboxkho.laytatcasapxep();
    }

    // --- HELPERS ---

    private void kiemtraluonghople(Long toithieu, Long toida) {
        long min = toithieu != null ? toithieu : 0L;
        long max = toida != null ? toida : 0L;
        if (min < 0 || max < 0 || min > max) {
            throw new ngoailehethong(HttpStatus.BAD_REQUEST, "Muc luong toi thieu phai >= 0 va <= muc luong toi da");
        }
    }

    private void ganthongtinvieclam(vieclam vl, yeucauvieclam yc) {
        vl.dattieude(yc.laytieude().trim());
        vl.datmota(yc.laymota().trim());
        vl.datyeucau(yc.layyeucau());
        vl.datquyenloi(yc.layquyenloi());
        vl.datluongtoithieu(yc.layluongtoithieu() != null ? yc.layluongtoithieu() : 0L);
        vl.datluongtoida(yc.layluongtoida() != null ? yc.layluongtoida() : 0L);
        vl.datdiadiem(yc.laydiadiem().trim());
        vl.datcapbac(yc.laycapbac().trim());
        vl.dathinhthuclamviec(yc.layhinhthuclamviec().trim());
        vl.datsoluongtuyen(yc.laysoluongtuyen() != null ? yc.laysoluongtuyen() : 1);
        vl.dathannop(yc.layhannop());
    }

    private void luukynangvieclam(Long mavieclam, List<Long> danhsachmakynang) {
        vieclamkynangkho.xoatheomavieclam(mavieclam);
        if (danhsachmakynang != null) {
            for (Long makn : danhsachmakynang) {
                if (kynangkho.existsById(makn)) {
                    vieclamkynangkho.save(new vieclamkynang(mavieclam, makn));
                }
            }
        }
    }

    private donungtuyenchitiet chuyendoidonchitiet(donungtuyen d) {
        donungtuyenchitiet dto = new donungtuyenchitiet();
        dto.datmadonungtuyen(d.laymadonungtuyen());
        dto.datmavieclam(d.laymavieclam());
        dto.datmanguoidung(d.laymanguoidung());
        dto.datmahosocv(d.laymahosocv());
        dto.dattieudecv(d.laytieudecv());
        dto.datduongdancv(d.layduongdancv());
        dto.datthugioithieu(d.laythugioithieu());
        dto.dattrangthai(d.laytrangthai());
        dto.datghichunhatuyendung(d.layghichunhatuyendung());
        dto.datngaytao(d.layngaytao());
        dto.datngaycapnhat(d.layngaycapnhat());

        vieclam vl = vieclamkho.findById(d.laymavieclam()).orElse(null);
        if (vl != null) {
            dto.dattieudevieclam(vl.laytieude());
            dto.datdiadiem(vl.laydiadiem());
            congty ct = congtykho.findById(vl.laymacongty()).orElse(null);
            if (ct != null) {
                dto.dattencongty(ct.laytencongty());
            }
        }

        nguoidung uv = nguoidungkho.findById(d.laymanguoidung()).orElse(null);
        if (uv != null) {
            dto.dattenungvien(uv.layhovaten());
            dto.datemailungvien(uv.layemail());
            dto.datsodienthoaiungvien(uv.laysodienthoai());
        }

        dto.datlichsu(lichsutrangthaikho.timtheomadon(d.laymadonungtuyen()));
        dto.datdanhsachphongvan(lichphongvankho.timtheomadon(d.laymadonungtuyen()));
        return dto;
    }

    private List<Map<String, Object>> ganthongtinphongvan(List<lichphongvan> ds) {
        List<Map<String, Object>> kq = new ArrayList<>();
        for (lichphongvan l : ds) {
            donungtuyen d = donungtuyenkho.findById(l.laymadonungtuyen()).orElse(null);
            vieclam vl = d != null ? vieclamkho.findById(d.laymavieclam()).orElse(null) : null;
            congty ct = vl != null ? congtykho.findById(vl.laymacongty()).orElse(null) : null;
            nguoidung uv = d != null ? nguoidungkho.findById(d.laymanguoidung()).orElse(null) : null;

            Map<String, Object> m = new LinkedHashMap<>();
            m.put("malichphongvan", l.laymalichphongvan());
            m.put("madonungtuyen", l.laymadonungtuyen());
            m.put("thoigian", l.laythoigian());
            m.put("diadiem", l.laydiadiem());
            m.put("hinhthuc", l.layhinhthuc());
            m.put("duongdanphonghop", l.layduongdanphonghop());
            m.put("ghichu", l.layghichu());
            m.put("trangthai", l.laytrangthai());
            m.put("tieudevieclam", vl != null ? vl.laytieude() : "");
            m.put("tencongty", ct != null ? ct.laytencongty() : "");
            m.put("tenungvien", uv != null ? uv.layhovaten() : "");
            m.put("emailungvien", uv != null ? uv.layemail() : "");
            kq.add(m);
        }
        return kq;
    }

    private SQLException timloisql(Throwable ex) {
        Throwable hienTai = ex;
        while (hienTai != null) {
            if (hienTai instanceof SQLException sqlEx) {
                return sqlEx;
            }
            hienTai = hienTai.getCause();
        }
        return null;
    }

    private ngoailehethong chuyendoiloisp(SQLException ex) {
        String thongdiep = ex.getMessage() != null ? ex.getMessage() : "Loi thu tuc co so du lieu";
        String thongdiepgon = thongdiep.replaceFirst("(?s)^ERROR:\\s*", "");
        int vitriWhere = thongdiepgon.indexOf("\n  Where:");
        if (vitriWhere > 0) {
            thongdiepgon = thongdiepgon.substring(0, vitriWhere).trim();
        }

        if ("23505".equals(ex.getSQLState())
                || thongdiepgon.contains("DA_UNG_TUYEN")
                || thongdiepgon.contains("rbduynhatdonungtuyen")) {
            return new ngoailehethong(HttpStatus.CONFLICT, "Ban da ung tuyen vao cong viec nay truoc do");
        }
        if (thongdiepgon.contains("VUOT_CHI_TIEU")) {
            return new ngoailehethong(HttpStatus.CONFLICT, thongdiepgon.replace("VUOT_CHI_TIEU: ", ""));
        }
        if (thongdiepgon.contains("KHONG_TIM_THAY_")) {
            return new ngoailehethong(HttpStatus.NOT_FOUND, thongdiepgon.replaceFirst("^[A-Z0-9_]+:\\s*", ""));
        }
        if (thongdiepgon.contains("KHONG_CO_QUYEN_") || thongdiepgon.contains("TAI_KHOAN_BI_KHOA")) {
            return new ngoailehethong(HttpStatus.FORBIDDEN, thongdiepgon.replaceFirst("^[A-Z0-9_]+:\\s*", ""));
        }
        return new ngoailehethong(HttpStatus.BAD_REQUEST, thongdiepgon.replaceFirst("^[A-Z0-9_]+:\\s*", ""));
    }

    private String lamsachchuoi(String s) {
        return s == null ? "" : s.replace("\"", "").replace("\\", "");
    }
}
