package dt11.tuyendung.mohinh;

import java.util.ArrayList;
import java.util.List;

public class ketquatimkiem {
    private List<vieclamchitiet> danhsachvieclam = new ArrayList<>();
    private long tongso;
    private int trang;
    private int kichco;
    private List<mucfacet> bophandiadiem = new ArrayList<>();
    private List<mucfacet> bophancapbac = new ArrayList<>();
    private List<mucfacet> bophankhoangluong = new ArrayList<>();
    private List<mucfacet> bophanhinhthuclamviec = new ArrayList<>();

    public List<vieclamchitiet> laydanhsachvieclam() { return danhsachvieclam; }
    public void datdanhsachvieclam(List<vieclamchitiet> danhsachvieclam) { this.danhsachvieclam = danhsachvieclam; }
    public long laytongso() { return tongso; }
    public void dattongso(long tongso) { this.tongso = tongso; }
    public int laytrang() { return trang; }
    public void dattrang(int trang) { this.trang = trang; }
    public int laykichco() { return kichco; }
    public void datkichco(int kichco) { this.kichco = kichco; }
    public List<mucfacet> laybophandiadiem() { return bophandiadiem; }
    public void datbophandiadiem(List<mucfacet> bophandiadiem) { this.bophandiadiem = bophandiadiem; }
    public List<mucfacet> laybophancapbac() { return bophancapbac; }
    public void datbophancapbac(List<mucfacet> bophancapbac) { this.bophancapbac = bophancapbac; }
    public List<mucfacet> laybophankhoangluong() { return bophankhoangluong; }
    public void datbophankhoangluong(List<mucfacet> bophankhoangluong) { this.bophankhoangluong = bophankhoangluong; }
    public List<mucfacet> laybophanhinhthuclamviec() { return bophanhinhthuclamviec; }
    public void datbophanhinhthuclamviec(List<mucfacet> bophanhinhthuclamviec) { this.bophanhinhthuclamviec = bophanhinhthuclamviec; }
}
