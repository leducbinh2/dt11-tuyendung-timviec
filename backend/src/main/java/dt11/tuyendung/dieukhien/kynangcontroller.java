package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.thucthe.kynang;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/kynang")
public class kynangcontroller {
    private final nghiepvudichvu nghiepvudichvu;

    public kynangcontroller(nghiepvudichvu nghiepvudichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @GetMapping
    public List<kynang> laydanhsachkynang() {
        return nghiepvudichvu.laytatcakynang();
    }
}
