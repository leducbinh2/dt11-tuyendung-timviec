package dt11.tuyendung.dieukhien;

import dt11.tuyendung.dichvu.nghiepvudichvu;
import dt11.tuyendung.mohinh.phanhoikiemtravaitro;
import dt11.tuyendung.mohinh.phanhoiquenmatkhau;
import dt11.tuyendung.mohinh.phanhoixacthuc;
import dt11.tuyendung.mohinh.yeucaudangky;
import dt11.tuyendung.mohinh.yeucaudangnhap;
import dt11.tuyendung.mohinh.yeucaudatlaimatkhau;
import dt11.tuyendung.mohinh.yeucauquenmatkhau;
import dt11.tuyendung.thucthe.nguoidung;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/xacthuc")
public class xacthuccontroller {
    private final nghiepvudichvu nghiepvudichvu;

    public xacthuccontroller(nghiepvudichvu nghiepvudichvu) {
        this.nghiepvudichvu = nghiepvudichvu;
    }

    @PostMapping("/dangnhap")
    public phanhoixacthuc dangnhap(@Valid @RequestBody yeucaudangnhap yc) {
        return nghiepvudichvu.xulydangnhap(yc);
    }

    @PostMapping("/dangky")
    public phanhoixacthuc dangky(@Valid @RequestBody yeucaudangky yc) {
        return nghiepvudichvu.xulydangky(yc);
    }

    @PostMapping("/quenmatkhau")
    public phanhoiquenmatkhau quenmatkhau(@Valid @RequestBody yeucauquenmatkhau yc) {
        return nghiepvudichvu.xulyyeucauquenmatkhau(yc);
    }

    @PostMapping("/datlaimatkhau")
    public Map<String, String> datlaimatkhau(@Valid @RequestBody yeucaudatlaimatkhau yc) {
        return nghiepvudichvu.xulydatlaimatkhau(yc);
    }

    @GetMapping("/kiemtravaitro")
    public phanhoikiemtravaitro kiemtravaitro(@RequestParam(value = "email", required = false) String email) {
        return nghiepvudichvu.kiemtravaitrotheoemail(email);
    }

    @GetMapping("/toi")
    public phanhoixacthuc laythongtintoi(@AuthenticationPrincipal nguoidung ng) {
        return nghiepvudichvu.laythongtincanhan(ng);
    }
}
