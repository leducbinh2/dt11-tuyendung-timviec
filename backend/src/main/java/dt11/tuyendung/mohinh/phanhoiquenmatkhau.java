package dt11.tuyendung.mohinh;

import java.time.LocalDateTime;

public class phanhoiquenmatkhau {
    private String thongbao;
    private String email;
    private String tenvaitro;
    private String maxacthuc;
    private LocalDateTime thoigianhethan;
    private int thoigianhieulucgiay;

    public phanhoiquenmatkhau() {
    }

    public phanhoiquenmatkhau(
            String thongbao,
            String email,
            String tenvaitro,
            String maxacthuc,
            LocalDateTime thoigianhethan,
            int thoigianhieulucgiay) {
        this.thongbao = thongbao;
        this.email = email;
        this.tenvaitro = tenvaitro;
        this.maxacthuc = maxacthuc;
        this.thoigianhethan = thoigianhethan;
        this.thoigianhieulucgiay = thoigianhieulucgiay;
    }

    public String laythongbao() { return thongbao; }
    public String layemail() { return email; }
    public String laytenvaitro() { return tenvaitro; }
    public String laymaxacthuc() { return maxacthuc; }
    public LocalDateTime laythoigianhethan() { return thoigianhethan; }
    public int laythoigianhieulucgiay() { return thoigianhieulucgiay; }
}
