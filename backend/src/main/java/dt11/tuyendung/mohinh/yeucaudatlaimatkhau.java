package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class yeucaudatlaimatkhau {
    @NotBlank(message = "Email khong duoc de trong")
    @Email(message = "Email khong dung dinh dang")
    private String email;

    @NotBlank(message = "Ma xac thuc khong duoc de trong")
    private String maxacthuc;

    @NotBlank(message = "Mat khau moi khong duoc de trong")
    @Size(min = 6, max = 100, message = "Mat khau moi phai tu 6 den 100 ky tu")
    private String matkhaumoi;

    public String layemail() { return email; }
    public void datemail(String email) { this.email = email; }
    public String laymaxacthuc() { return maxacthuc; }
    public void datmaxacthuc(String maxacthuc) { this.maxacthuc = maxacthuc; }
    public String laymatkhaumoi() { return matkhaumoi; }
    public void datmatkhaumoi(String matkhaumoi) { this.matkhaumoi = matkhaumoi; }
}
