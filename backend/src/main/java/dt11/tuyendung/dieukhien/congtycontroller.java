package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.thucthe.nguoidung;
import java.util.List;
import java.util.Map;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/congty")
public class congtycontroller {
    private final nghiepvudichvu nghiepvudichvu;

    public congtycontroller(nghiepvudichvu nghiepvudichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @GetMapping
    public List<Map<String, Object>> laydanhsachcongty() {
        return nghiepvudichvu.laydanhsachcongty(true);
    }

    @GetMapping("/{macongty}")
    public Map<String, Object> laychitietcongty(
            @PathVariable("macongty") Long macongty,
            @AuthenticationPrincipal nguoidung ng) {
        Long manguoidung = ng != null ? ng.laymanguoidung() : null;
        return nghiepvudichvu.laychitietcongty(macongty, manguoidung);
    }
}
