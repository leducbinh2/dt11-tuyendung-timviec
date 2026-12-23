package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "maxacthucmatkhau")
public class maxacthucmatkhau {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "mamaxacthuc")
    private Long mamaxacthuc;

    @Column(name = "manguoidung", nullable = false)
    private Long manguoidung;

    @Column(name = "maxacthuc", nullable = false, length = 255)
    private String maxacthuc;

    @Column(name = "thoigianhethan", nullable = false)
    private LocalDateTime thoigianhethan;

    @Column(name = "dasudung", nullable = false)
    private Boolean dasudung = false;

    @Column(name = "solannhapsai", nullable = false)
    private Integer solannhapsai = 0;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymamaxacthuc() { return mamaxacthuc; }
    public void datmamaxacthuc(Long mamaxacthuc) { this.mamaxacthuc = mamaxacthuc; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String laymaxacthuc() { return maxacthuc; }
    public void datmaxacthuc(String maxacthuc) { this.maxacthuc = maxacthuc; }
    public LocalDateTime laythoigianhethan() { return thoigianhethan; }
    public void datthoigianhethan(LocalDateTime thoigianhethan) { this.thoigianhethan = thoigianhethan; }
    public Boolean laydasudung() { return dasudung; }
    public void datdasudung(Boolean dasudung) { this.dasudung = dasudung; }
    public Integer laysolannhapsai() { return solannhapsai; }
    public void datsolannhapsai(Integer solannhapsai) { this.solannhapsai = solannhapsai; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
