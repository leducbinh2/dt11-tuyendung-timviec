package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public class yeucaudangnhap {
    @NotBlank(message = "Email khong duoc de trong")
    @Email(message = "Email khong dung dinh dang")
    private String email;

    @NotBlank(message = "Mat khau khong duoc de trong")
    private String matkhau;

    public String layemail() { return email; }
    public void datemail(String email) { this.email = email; }
    public String laymatkhau() { return matkhau; }
    public void datmatkhau(String matkhau) { this.matkhau = matkhau; }
}
