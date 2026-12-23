package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDateTime;

public class yeucaulichphongvan {
    @NotNull(message = "Thoi gian phong van khong duoc de trong")
    private LocalDateTime thoigian;

    private String diadiem;
    private String hinhthuc = "tructuyen";
    private String duongdanphonghop;
    private String ghichu;

    public LocalDateTime laythoigian() { return thoigian; }
    public String laydiadiem() { return diadiem; }
    public String layhinhthuc() { return hinhthuc; }
    public String layduongdanphonghop() { return duongdanphonghop; }
    public String layghichu() { return ghichu; }
}
