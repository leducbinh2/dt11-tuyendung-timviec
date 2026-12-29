package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "thongbao")
public class thongbao {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "mathongbao")
    private Long mathongbao;

    @Column(name = "manguoidung", nullable = false)
    private Long manguoidung;

    @Column(name = "tieude", nullable = false, length = 200)
    private String tieude;

    @Column(name = "noidung", nullable = false, columnDefinition = "TEXT")
    private String noidung;

    @Column(name = "loai", nullable = false, length = 50)
    private String loai = "hethong";

    @Column(name = "dadoc", nullable = false)
    private Boolean dadoc = false;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymathongbao() { return mathongbao; }
    public void datmathongbao(Long mathongbao) { this.mathongbao = mathongbao; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String laytieude() { return tieude; }
    public void dattieude(String tieude) { this.tieude = tieude; }
    public String laynoidung() { return noidung; }
    public void datnoidung(String noidung) { this.noidung = noidung; }
    public String layloai() { return loai; }
    public void datloai(String loai) { this.loai = loai; }
    public Boolean laydadoc() { return dadoc; }
    public void datdadoc(Boolean dadoc) { this.dadoc = dadoc; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
