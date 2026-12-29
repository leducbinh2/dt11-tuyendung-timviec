package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.dongbooutboxdichvu;
import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.dichvu.thongkedichvu;
import dt11.tuyendung.mohinh.thongkehethong;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.mohinh.yeucaucapnhattrangthai;
import dt11.tuyendung.mohinh.yeucaukynang;
import dt11.tuyendung.thucthe.congty;
import dt11.tuyendung.thucthe.kynang;
import dt11.tuyendung.thucthe.nguoidung;
import dt11.tuyendung.thucthe.sukienoutbox;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/quantri")
public class quantricontroller {
    private final nghiepvudichvu nghiepvudichvu;
    private final thongkedichvu thongkedichvu;
    private final dongbooutboxdichvu dongbooutboxdichvu;

    public quantricontroller(
            nghiepvudichvu nghiepvudichvu,
            thongkedichvu thongkedichvu,
            dongbooutboxdichvu dongbooutboxdichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
        this.thongkedichvu = thongkedichvu;
        this.dongbooutboxdichvu = dongbooutboxdichvu;
    }

    @GetMapping("/thongke")
    public thongkehethong laythongke() {
        return thongkedichvu.laythongke(null);
    }

    @GetMapping("/congty")
    public List<Map<String, Object>> laytatcacongty() {
        return nghiepvudichvu.laydanhsachcongty(false);
    }

    @PatchMapping("/congty/{macongty}/trangthai")
    public congty duyetcongty(
            @PathVariable("macongty") Long macongty,
            @Valid @RequestBody yeucaucapnhattrangthai yc) {
        return nghiepvudichvu.duyetcongty(macongty, yc.laytrangthai());
    }

    @GetMapping("/vieclam")
    public List<vieclamchitiet> laytatcavieclam() {
        return nghiepvudichvu.laytatcavieclamquantri();
    }

    @PatchMapping("/vieclam/{mavieclam}/trangthai")
    public vieclamchitiet duyetvieclam(
            @PathVariable("mavieclam") Long mavieclam,
            @Valid @RequestBody yeucaucapnhattrangthai yc) {
        return nghiepvudichvu.duyetvieclamquantri(mavieclam, yc.laytrangthai());
    }

    @DeleteMapping("/vieclam/{mavieclam}")
    public Map<String, String> xoavieclam(@PathVariable("mavieclam") Long mavieclam) {
        nghiepvudichvu.xoavieclamquantri(mavieclam);
        return Map.of("thongbao", "Da xoa tin tuyen dung khoi he thong");
    }

    @GetMapping("/kynang")
    public List<kynang> laytatcakynang() {
        return nghiepvudichvu.laytatcakynang();
    }

    @PostMapping("/kynang")
    public kynang taokynang(@Valid @RequestBody yeucaukynang yc) {
        return nghiepvudichvu.taokynang(yc);
    }

    @PutMapping("/kynang/{makynang}")
    public kynang suakynang(
            @PathVariable("makynang") Long makynang,
            @Valid @RequestBody yeucaukynang yc) {
        return nghiepvudichvu.suakynang(makynang, yc);
    }

    @DeleteMapping("/kynang/{makynang}")
    public Map<String, String> xoakynang(@PathVariable("makynang") Long makynang) {
        nghiepvudichvu.xoakynang(makynang);
        return Map.of("thongbao", "Da xoa ky nang thanh cong");
    }

    @GetMapping("/nguoidung")
    public List<Map<String, Object>> laytatcanguoidung() {
        return nghiepvudichvu.laytatcanguoidung();
    }

    @PatchMapping("/nguoidung/{manguoidung}/trangthai")
    public Map<String, Object> khoamotaikhoan(
            @AuthenticationPrincipal nguoidung quantri,
            @PathVariable("manguoidung") Long manguoidung,
            @Valid @RequestBody yeucaucapnhattrangthai yc) {
        Long maquantri = quantri != null ? quantri.laymanguoidung() : null;
        return nghiepvudichvu.khoamotaikhoan(manguoidung, yc.laytrangthai(), maquantri);
    }

    @GetMapping("/outbox")
    public List<sukienoutbox> laydanhsachoutbox() {
        return nghiepvudichvu.laydanhsachoutbox();
    }

    @PostMapping("/outbox/dongbo")
    public Map<String, Object> dongbothucong() {
        int sodaxuly = dongbooutboxdichvu.dongbothucong();
        return Map.of("sodaxuly", sodaxuly, "thongbao", "Da dong bo " + sodaxuly + " su kien len Elasticsearch");
    }

    @PostMapping("/outbox/dongbotoanbo")
    public Map<String, Object> dongbotoanbo() {
        int sodaxuly = dongbooutboxdichvu.taolaisukientoanbo();
        return Map.of("sodaxuly", sodaxuly, "thongbao", "Da tao va dong bo " + sodaxuly + " tin tuyen dung len Elasticsearch");
    }
}
