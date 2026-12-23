package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class yeucaudangky {
    @NotBlank(message = "Ho va ten khong duoc de trong")
    private String hovaten;

    @NotBlank(message = "Email khong duoc de trong")
    @Email(message = "Email khong dung dinh dang")
    private String email;

    @NotBlank(message = "Mat khau khong duoc de trong")
    @Size(min = 6, message = "Mat khau toi thieu 6 ky tu")
    private String matkhau;

    private String sodienthoai;
    private String vaitro;
    private String tencongty;
    private String thanhpho;

    public String layhovaten() { return hovaten; }
    public String layemail() { return email; }
    public String laymatkhau() { return matkhau; }
    public String laysodienthoai() { return sodienthoai; }
    public String layvaitro() { return vaitro; }
    public String laytencongty() { return tencongty; }
    public String laythanhpho() { return thanhpho; }
}
