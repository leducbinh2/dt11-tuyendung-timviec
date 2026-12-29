package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotBlank;

public class yeucaukynang {
    @NotBlank(message = "Ten ky nang khong duoc de trong")
    private String tenkynang;

    private String nhomkynang;

    public String laytenkynang() { return tenkynang; }
    public String laynhomkynang() { return nhomkynang; }
}
