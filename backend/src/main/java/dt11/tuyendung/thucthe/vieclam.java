package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "vieclam")
public class vieclam {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "mavieclam")
    private Long mavieclam;

    @Column(name = "macongty", nullable = false)
    private Long macongty;

    @Column(name = "manguoidang", nullable = false)
    private Long manguoidang;

    @Column(name = "tieude", nullable = false, length = 255)
    private String tieude;

    @Column(name = "mota", nullable = false, columnDefinition = "TEXT")
    private String mota;

    @Column(name = "yeucau", columnDefinition = "TEXT")
    private String yeucau;

    @Column(name = "quyenloi", columnDefinition = "TEXT")
    private String quyenloi;

    @Column(name = "luongtoithieu", nullable = false)
    private Long luongtoithieu = 0L;

    @Column(name = "luongtoida", nullable = false)
    private Long luongtoida = 0L;

    @Column(name = "diadiem", nullable = false, length = 100)
    private String diadiem;

    @Column(name = "capbac", nullable = false, length = 50)
    private String capbac;

    @Column(name = "hinhthuclamviec", nullable = false, length = 50)
    private String hinhthuclamviec;

    @Column(name = "soluongtuyen", nullable = false)
    private Integer soluongtuyen = 1;

    @Column(name = "hannop")
    private LocalDate hannop;

    @Column(name = "trangthai", nullable = false, length = 30)
    private String trangthai = "choduyet";

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    @Column(name = "ngaycapnhat", nullable = false)
    private LocalDateTime ngaycapnhat = LocalDateTime.now();

    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }
    public Long laymacongty() { return macongty; }
    public void datmacongty(Long macongty) { this.macongty = macongty; }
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
    public LocalDateTime layngaycapnhat() { return ngaycapnhat; }
    public void datngaycapnhat(LocalDateTime ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
}
