package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.elasticsearchdichvu;
import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.mohinh.ketquatimkiem;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.thucthe.nguoidung;
import java.util.List;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/vieclam")
public class vieclamcontroller {
    private final elasticsearchdichvu elasticsearchdichvu;
    private final nghiepvudichvu nghiepvudichvu;

    public vieclamcontroller(elasticsearchdichvu elasticsearchdichvu, nghiepvudichvu nghiepvudichvu) {
        this.elasticsearchdichvu = elasticsearchdichvu;
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @GetMapping("/timkiem")
    public ketquatimkiem timkiem(
            @RequestParam(value = "tukhoa", required = false) String tukhoa,
            @RequestParam(value = "diadiem", required = false) List<String> diadiem,
            @RequestParam(value = "capbac", required = false) List<String> capbac,
            @RequestParam(value = "khoangluong", required = false) List<String> khoangluong,
            @RequestParam(value = "hinhthuclamviec", required = false) List<String> hinhthuclamviec,
            @RequestParam(value = "kynang", required = false) String kynang,
            @RequestParam(value = "sapxep", defaultValue = "lienquan") String sapxep,
            @RequestParam(value = "trang", defaultValue = "0") int trang,
            @RequestParam(value = "kichco", defaultValue = "9") int kichco,
            @AuthenticationPrincipal nguoidung ng) {
        Long manguoidung = ng != null ? ng.laymanguoidung() : null;
        return elasticsearchdichvu.timkiemvieclam(
                tukhoa, diadiem, capbac, khoangluong, hinhthuclamviec, kynang, sapxep, trang, kichco, manguoidung);
    }

    @GetMapping("/goiy")
    public List<String> goiy(@RequestParam(value = "tukhoa", required = false) String tukhoa) {
        return elasticsearchdichvu.goiytimkiem(tukhoa);
    }

    @GetMapping("/{mavieclam}")
    public vieclamchitiet laychitiet(
            @PathVariable("mavieclam") Long mavieclam,
            @AuthenticationPrincipal nguoidung ng) {
        Long manguoidung = ng != null ? ng.laymanguoidung() : null;
        return nghiepvudichvu.laychitietvieclam(mavieclam, manguoidung);
    }

    @GetMapping("/{mavieclam}/tuongtu")
    public List<vieclamchitiet> layvieclamtuongtu(
            @PathVariable("mavieclam") Long mavieclam,
            @AuthenticationPrincipal nguoidung ng) {
        Long manguoidung = ng != null ? ng.laymanguoidung() : null;
        return elasticsearchdichvu.timvieclamtuongtu(mavieclam, manguoidung);
    }
}
