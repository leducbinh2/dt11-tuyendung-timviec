package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotBlank;

public class yeucaucapnhattrangthai {
    @NotBlank(message = "Trang thai moi khong duoc de trong")
    private String trangthai;

    private String ghichu;

    public String laytrangthai() { return trangthai; }
    public String layghichu() { return ghichu; }
}
