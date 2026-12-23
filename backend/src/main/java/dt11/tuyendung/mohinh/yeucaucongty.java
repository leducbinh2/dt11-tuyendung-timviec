package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotBlank;

public class yeucaucongty {
    @NotBlank(message = "Ten cong ty khong duoc de trong")
    private String tencongty;

    private String masothue;
    private String quymo;
    private String diachi;
    private String thanhpho;
    private String trangweb;
    private String logo;
    private String gioithieu;

    public String laytencongty() { return tencongty; }
    public String laymasothue() { return masothue; }
    public String layquymo() { return quymo; }
    public String laydiachi() { return diachi; }
    public String laythanhpho() { return thanhpho; }
    public String laytrangweb() { return trangweb; }
    public String laylogo() { return logo; }
    public String laygioithieu() { return gioithieu; }
}
