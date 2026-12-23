package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.thucthe.nguoidung;
import dt11.tuyendung.thucthe.thongbao;
import java.util.List;
import java.util.Map;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/thongbao")
public class thongbaocontroller {
    private final nghiepvudichvu nghiepvudichvu;

    public thongbaocontroller(nghiepvudichvu nghiepvudichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @GetMapping
    public List<thongbao> laythongbao(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laythongbao(ng.laymanguoidung());
    }

    @PutMapping("/dadoc")
    public Map<String, String> danhdaudadoc(@AuthenticationPrincipal nguoidung ng) {
        nghiepvudichvu.danhdaudadoc(ng.laymanguoidung());
        return Map.of("thongbao", "Da danh dau da doc tat ca thong bao");
    }
}
