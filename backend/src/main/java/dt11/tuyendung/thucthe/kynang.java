package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "kynang")
public class kynang {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "makynang")
    private Long makynang;

    @Column(name = "tenkynang", nullable = false, unique = true, length = 100)
    private String tenkynang;

    @Column(name = "nhomkynang", length = 100)
    private String nhomkynang;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymakynang() { return makynang; }
    public void datmakynang(Long makynang) { this.makynang = makynang; }
    public String laytenkynang() { return tenkynang; }
    public void dattenkynang(String tenkynang) { this.tenkynang = tenkynang; }
    public String laynhomkynang() { return nhomkynang; }
    public void datnhomkynang(String nhomkynang) { this.nhomkynang = nhomkynang; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
