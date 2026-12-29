package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "hosocv")
public class hosocv {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "mahosocv")
    private Long mahosocv;

    @Column(name = "manguoidung", nullable = false)
    private Long manguoidung;

    @Column(name = "tieudecv", nullable = false, length = 200)
    private String tieudecv;

    @Column(name = "duongdancv", nullable = false, length = 500)
    private String duongdancv;

    @Column(name = "tomtat", columnDefinition = "TEXT")
    private String tomtat;

    @Column(name = "kynangcanhan", columnDefinition = "TEXT")
    private String kynangcanhan;

    @Column(name = "kinhnghiem", columnDefinition = "TEXT")
    private String kinhnghiem;

    @Column(name = "macdinh", nullable = false)
    private Boolean macdinh = false;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymahosocv() { return mahosocv; }
    public void datmahosocv(Long mahosocv) { this.mahosocv = mahosocv; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String laytieudecv() { return tieudecv; }
    public void dattieudecv(String tieudecv) { this.tieudecv = tieudecv; }
    public String layduongdancv() { return duongdancv; }
    public void datduongdancv(String duongdancv) { this.duongdancv = duongdancv; }
    public String laytomtat() { return tomtat; }
    public void dattomtat(String tomtat) { this.tomtat = tomtat; }
    public String laykynangcanhan() { return kynangcanhan; }
    public void datkynangcanhan(String kynangcanhan) { this.kynangcanhan = kynangcanhan; }
    public String laykinhnghiem() { return kinhnghiem; }
    public void datkinhnghiem(String kinhnghiem) { this.kinhnghiem = kinhnghiem; }
    public Boolean laymacdinh() { return macdinh; }
    public void datmacdinh(Boolean macdinh) { this.macdinh = macdinh; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
