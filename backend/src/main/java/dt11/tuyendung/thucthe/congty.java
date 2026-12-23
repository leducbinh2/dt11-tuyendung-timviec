package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "congty")
public class congty {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "macongty")
    private Long macongty;

    @Column(name = "manguoidung", nullable = false)
    private Long manguoidung;

    @Column(name = "tencongty", nullable = false, length = 200)
    private String tencongty;

    @Column(name = "masothue", length = 50)
    private String masothue;

    @Column(name = "quymo", length = 100)
    private String quymo;

    @Column(name = "diachi", length = 255)
    private String diachi;

    @Column(name = "thanhpho", length = 100)
    private String thanhpho;

    @Column(name = "trangweb", length = 255)
    private String trangweb;

    @Column(name = "logo", length = 500)
    private String logo;

    @Column(name = "gioithieu", columnDefinition = "TEXT")
    private String gioithieu;

    @Column(name = "trangthai", nullable = false, length = 30)
    private String trangthai = "choduyet";

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    @Column(name = "ngaycapnhat", nullable = false)
    private LocalDateTime ngaycapnhat = LocalDateTime.now();

    public Long laymacongty() { return macongty; }
    public void datmacongty(Long macongty) { this.macongty = macongty; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String laytencongty() { return tencongty; }
    public void dattencongty(String tencongty) { this.tencongty = tencongty; }
    public String laymasothue() { return masothue; }
    public void datmasothue(String masothue) { this.masothue = masothue; }
    public String layquymo() { return quymo; }
    public void datquymo(String quymo) { this.quymo = quymo; }
    public String laydiachi() { return diachi; }
    public void datdiachi(String diachi) { this.diachi = diachi; }
    public String laythanhpho() { return thanhpho; }
    public void datthanhpho(String thanhpho) { this.thanhpho = thanhpho; }
    public String laytrangweb() { return trangweb; }
    public void dattrangweb(String trangweb) { this.trangweb = trangweb; }
    public String laylogo() { return logo; }
    public void datlogo(String logo) { this.logo = logo; }
    public String laygioithieu() { return gioithieu; }
    public void datgioithieu(String gioithieu) { this.gioithieu = gioithieu; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public LocalDateTime layngaycapnhat() { return ngaycapnhat; }
    public void datngaycapnhat(LocalDateTime ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
}
