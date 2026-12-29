package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.mohinh.donungtuyenchitiet;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.mohinh.yeucauhosocv;
import dt11.tuyendung.mohinh.yeucaunopdon;
import dt11.tuyendung.thucthe.hosocv;
import dt11.tuyendung.thucthe.nguoidung;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/ungvien")
public class ungviencontroller {
    private final nghiepvudichvu nghiepvudichvu;

    public ungviencontroller(nghiepvudichvu nghiepvudichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @GetMapping("/hosocv")
    public List<hosocv> laydanhsachcv(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laydanhsachcv(ng.laymanguoidung());
    }

    @PostMapping("/hosocv")
    public hosocv taocv(
            @AuthenticationPrincipal nguoidung ng,
            @Valid @RequestBody yeucauhosocv yc) {
        return nghiepvudichvu.taocv(ng.laymanguoidung(), yc);
    }

    @PutMapping("/hosocv/{mahosocv}/macdinh")
    public hosocv datcvmacdinh(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mahosocv") Long mahosocv) {
        return nghiepvudichvu.datcvmacdinh(ng.laymanguoidung(), mahosocv);
    }

    @DeleteMapping("/hosocv/{mahosocv}")
    public Map<String, String> xoacv(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mahosocv") Long mahosocv) {
        nghiepvudichvu.xoacv(ng.laymanguoidung(), mahosocv);
        return Map.of("thongbao", "Da xoa ho so CV thanh cong");
    }

    @GetMapping("/viecdaluu")
    public List<vieclamchitiet> layviecdaluu(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.layviecdaluu(ng.laymanguoidung());
    }

    @PostMapping("/viecdaluu/{mavieclam}")
    public Map<String, Object> chuyentrangthailuu(
            @AuthenticationPrincipal nguoidung ng,
            @PathVariable("mavieclam") Long mavieclam) {
        return nghiepvudichvu.chuyentrangthailuu(ng.laymanguoidung(), mavieclam);
    }

    @PostMapping("/donungtuyen")
    public donungtuyenchitiet nopdon(
            @AuthenticationPrincipal nguoidung ng,
            @Valid @RequestBody yeucaunopdon yc) {
        return nghiepvudichvu.nopdonungtuyen(ng, yc);
    }

    @GetMapping("/donungtuyen")
    public List<donungtuyenchitiet> laylichsuungtuyen(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laylichsuungtuyen(ng.laymanguoidung());
    }

    @GetMapping("/lichphongvan")
    public List<Map<String, Object>> laylichphongvan(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laylichphongvanungvien(ng.laymanguoidung());
    }
}
