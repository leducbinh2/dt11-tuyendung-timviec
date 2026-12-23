package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.NotNull;

public class yeucaunopdon {
    @NotNull(message = "Ma viec lam khong duoc de trong")
    private Long mavieclam;

    @NotNull(message = "Ma ho so CV khong duoc de trong")
    private Long mahosocv;

    private String thugioithieu;

    public Long laymavieclam() { return mavieclam; }
    public Long laymahosocv() { return mahosocv; }
    public String laythugioithieu() { return thugioithieu; }
}
