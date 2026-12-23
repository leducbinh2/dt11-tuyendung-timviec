package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotBlank;

public class yeucauhosocv {
    @NotBlank(message = "Tieu de CV khong duoc de trong")
    private String tieudecv;

    @NotBlank(message = "Duong dan CV khong duoc de trong")
    private String duongdancv;

    private String tomtat;
    private String kynangcanhan;
    private String kinhnghiem;
    private boolean macdinh;

    public String laytieudecv() { return tieudecv; }
    public String layduongdancv() { return duongdancv; }
    public String laytomtat() { return tomtat; }
    public String laykynangcanhan() { return kynangcanhan; }
    public String laykinhnghiem() { return kinhnghiem; }
    public boolean laymacdinh() { return macdinh; }
}
