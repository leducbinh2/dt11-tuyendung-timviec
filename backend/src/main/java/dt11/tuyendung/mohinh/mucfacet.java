package dt11.tuyendung.mohinh;

public class mucfacet {
    private String giatri;
    private long soluong;

    public mucfacet() {}

    public mucfacet(String giatri, long soluong) {
        this.giatri = giatri;
        this.soluong = soluong;
    }

    public String laygiatri() { return giatri; }
    public long laysoluong() { return soluong; }
}
