package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public class yeucauquenmatkhau {
    @NotBlank(message = "Email khong duoc de trong")
    @Email(message = "Email khong dung dinh dang")
    private String email;

    private String vaitro;

    public String layemail() { return email; }
    public void datemail(String email) { this.email = email; }
    public String layvaitro() { return vaitro; }
    public void datvaitro(String vaitro) { this.vaitro = vaitro; }
}
