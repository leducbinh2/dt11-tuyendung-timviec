package dt11.tuyendung.mohinh;

public class phanhoixacthuc {
    private String matoken;
    private Long manguoidung;
    private String hovaten;
    private String email;
    private String tenvaitro;
    private Long macongty;
    private String trangthai;

    public phanhoixacthuc() {}

    public phanhoixacthuc(String matoken, Long manguoidung, String hovaten, String email, String tenvaitro, Long macongty, String trangthai) {
        this.matoken = matoken;
        this.manguoidung = manguoidung;
        this.hovaten = hovaten;
        this.email = email;
        this.tenvaitro = tenvaitro;
        this.macongty = macongty;
        this.trangthai = trangthai;
    }

    public String laymatoken() { return matoken; }
    public Long laymanguoidung() { return manguoidung; }
    public String layhovaten() { return hovaten; }
    public String layemail() { return email; }
    public String laytenvaitro() { return tenvaitro; }
    public Long laymacongty() { return macongty; }
    public String laytrangthai() { return trangthai; }
}
