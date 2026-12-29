package dt11.tuyendung.mohinh;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class vieclamchitiet {
    private Long mavieclam;
    private Long macongty;
    private String tencongty;
    private String logo;
    private String diachicongty;
    private Long manguoidang;
    private String tieude;
    private String mota;
    private String yeucau;
    private String quyenloi;
    private Long luongtoithieu;
    private Long luongtoida;
    private String khoangluong;
    private String diadiem;
    private String capbac;
    private String hinhthuclamviec;
    private Integer soluongtuyen;
    private LocalDate hannop;
    private String trangthai;
    private LocalDateTime ngaytao;
    private List<String> danhsachkynang = new ArrayList<>();
    private List<Long> danhsachmakynang = new ArrayList<>();
    private String tieudehighlight;
    private String motahighlight;
    private boolean daluu;

    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }
    public Long laymacongty() { return macongty; }
    public void datmacongty(Long macongty) { this.macongty = macongty; }
    public String laytencongty() { return tencongty; }
    public void dattencongty(String tencongty) { this.tencongty = tencongty; }
    public String laylogo() { return logo; }
    public void datlogo(String logo) { this.logo = logo; }
    public String laydiachicongty() { return diachicongty; }
    public void datdiachicongty(String diachicongty) { this.diachicongty = diachicongty; }
    public Long laymanguoidang() { return manguoidang; }
    public void datmanguoidang(Long manguoidang) { this.manguoidang = manguoidang; }
    public String laytieude() { return tieude; }
    public void dattieude(String tieude) { this.tieude = tieude; }
    public String laymota() { return mota; }
    public void datmota(String mota) { this.mota = mota; }
    public String layyeucau() { return yeucau; }
    public void datyeucau(String yeucau) { this.yeucau = yeucau; }
    public String layquyenloi() { return quyenloi; }
    public void datquyenloi(String quyenloi) { this.quyenloi = quyenloi; }
    public Long layluongtoithieu() { return luongtoithieu; }
    public void datluongtoithieu(Long luongtoithieu) { this.luongtoithieu = luongtoithieu; }
    public Long layluongtoida() { return luongtoida; }
    public void datluongtoida(Long luongtoida) { this.luongtoida = luongtoida; }
    public String laykhoangluong() { return khoangluong; }
    public void datkhoangluong(String khoangluong) { this.khoangluong = khoangluong; }
    public String laydiadiem() { return diadiem; }
    public void datdiadiem(String diadiem) { this.diadiem = diadiem; }
    public String laycapbac() { return capbac; }
    public void datcapbac(String capbac) { this.capbac = capbac; }
    public String layhinhthuclamviec() { return hinhthuclamviec; }
    public void dathinhthuclamviec(String hinhthuclamviec) { this.hinhthuclamviec = hinhthuclamviec; }
    public Integer laysoluongtuyen() { return soluongtuyen; }
    public void datsoluongtuyen(Integer soluongtuyen) { this.soluongtuyen = soluongtuyen; }
    public LocalDate layhannop() { return hannop; }
    public void dathannop(LocalDate hannop) { this.hannop = hannop; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public List<String> laydanhsachkynang() { return danhsachkynang; }
    public void datdanhsachkynang(List<String> danhsachkynang) { this.danhsachkynang = danhsachkynang; }
    public List<Long> laydanhsachmakynang() { return danhsachmakynang; }
    public void datdanhsachmakynang(List<Long> danhsachmakynang) { this.danhsachmakynang = danhsachmakynang; }
    public String laytieudehighlight() { return tieudehighlight; }
    public void dattieudehighlight(String tieudehighlight) { this.tieudehighlight = tieudehighlight; }
    public String laymotahighlight() { return motahighlight; }
    public void datmotahighlight(String motahighlight) { this.motahighlight = motahighlight; }
    public boolean laydaluu() { return daluu; }
    public void datdaluu(boolean daluu) { this.daluu = daluu; }
}
