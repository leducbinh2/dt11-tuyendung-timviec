package dt11.tuyendung.mohinh;

public class phanhoikiemtravaitro {
    private boolean tontai;
    private String tenvaitro;
    private boolean chophepquenmatkhau;

    public phanhoikiemtravaitro(boolean tontai, String tenvaitro, boolean chophepquenmatkhau) {
        this.tontai = tontai;
        this.tenvaitro = tenvaitro;
        this.chophepquenmatkhau = chophepquenmatkhau;
    }

    public boolean laytontai() {
        return tontai;
    }

    public String laytenvaitro() {
        return tenvaitro;
    }

    public boolean laychophepquenmatkhau() {
        return chophepquenmatkhau;
    }
}
