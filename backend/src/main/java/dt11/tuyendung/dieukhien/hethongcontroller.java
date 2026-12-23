package dt11.tuyendung.dieukhien;

import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/hethong")
public class hethongcontroller {
    @GetMapping("/suckhoe")
    public Map<String, String> kiemtrasuckhoe() {
        return Map.of("trangthai", "hoatdong", "hethong", "tuyendungdt11");
    }
}
