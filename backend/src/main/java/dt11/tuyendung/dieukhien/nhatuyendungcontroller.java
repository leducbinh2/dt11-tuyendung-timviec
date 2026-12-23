package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.dichvu.thongkedichvu;
import dt11.tuyendung.mohinh.donungtuyenchitiet;
import dt11.tuyendung.mohinh.thongkehethong;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.mohinh.yeucaucapnhattrangthai;
import dt11.tuyendung.mohinh.yeucaucongty;
import dt11.tuyendung.mohinh.yeucaulichphongvan;
import dt11.tuyendung.mohinh.yeucauvieclam;
import dt11.tuyendung.thucthe.congty;
import dt11.tuyendung.thucthe.lichphongvan;
import dt11.tuyendung.thucthe.nguoidung;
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
@RequestMapping("/api/nhatuyendung")
public class nhatuyendungcontroller {
    private final nghiepvudichvu nghiepvudichvu;
    private final thongkedichvu thongkedichvu;

    public nhatuyendungcontroller(nghiepvudichvu nghiepvudichvu, thongkedichvu thongkedichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
        this.thongkedichvu = thongkedichvu;
    }

    @GetMapping("/congty")
    public congty laycongty(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laycongtycuanhatuyendung(ng.laymanguoidung());
    }

    @PutMapping("/congty")
    public congty capnhatcongty(
            @AuthenticationPrincipal nguoidung ng,
            @Valid @RequestBody yeucaucongty yc) {
        return nghiepvudichvu.capnhatcongty(ng.laymanguoidung(), yc);
    }

    @GetMapping("/vieclam")
    public List<vieclamchitiet> laydanhsachvieclam(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.layvieclamcuacongty(ng.laymanguoidung());
    }

    @PostMapping("/vieclam")
    public vieclamchitiet taovieclam(
            @AuthenticationPrincipal nguoidung ng,
            @Valid @RequestBody yeucauvieclam yc) {
        return nghiepvudichvu.taovieclam(ng.laymanguoidung(), yc);
    }

    @PutMapping("/vieclam/{mavieclam}")
    public vieclamchitiet suavieclam(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mavieclam") Long mavieclam,
            @Valid @RequestBody yeucauvieclam yc) {
        return nghiepvudichvu.suavieclam(ng.laymanguoidung(), mavieclam, yc);
    }

    @PatchMapping("/vieclam/{mavieclam}/trangthai")
    public vieclamchitiet doitrangthaivieclam(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mavieclam") Long mavieclam,
            @Valid @RequestBody yeucaucapnhattrangthai yc) {
        return nghiepvudichvu.doitrangthaivieclamnhatuyendung(ng.laymanguoidung(), mavieclam, yc.laytrangthai());
    }

    @DeleteMapping("/vieclam/{mavieclam}")
    public Map<String, String> xoavieclam(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mavieclam") Long mavieclam) {
        nghiepvudichvu.xoavieclamnhatuyendung(ng.laymanguoidung(), mavieclam);
        return Map.of("thongbao", "Da xoa tin tuyen dung thanh cong");
    }

    @GetMapping("/donungtuyen")
    public List<donungtuyenchitiet> laydanhsachdon(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laydonungtuyencuacongty(ng.laymanguoidung());
    }

    @PatchMapping("/donungtuyen/{madonungtuyen}/trangthai")
    public donungtuyenchitiet capnhattrangthaidon(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("madonungtuyen") Long madonungtuyen,
            @Valid @RequestBody yeucaucapnhattrangthai yc) {
        return nghiepvudichvu.capnhattrangthaidon(ng.laymanguoidung(), madonungtuyen, yc);
    }

    @PostMapping("/donungtuyen/{madonungtuyen}/lichphongvan")
    public lichphongvan datlichphongvan(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("madonungtuyen") Long madonungtuyen,
            @Valid @RequestBody yeucaulichphongvan yc) {
        return nghiepvudichvu.datlichphongvan(ng.laymanguoidung(), madonungtuyen, yc);
    }

    @GetMapping("/lichphongvan")
    public List<Map<String, Object>> laylichphongvan(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laylichphongvancongty(ng.laymanguoidung());
    }

    @GetMapping("/thongke")
    public thongkehethong laythongke(@AuthenticationPrincipal nguoidung ng) {
        congty ct = nghiepvudichvu.laycongtycuanhatuyendung(ng.laymanguoidung());
        return thongkedichvu.laythongke(ct.laymacongty());
    }
}
