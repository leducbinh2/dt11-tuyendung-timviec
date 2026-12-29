package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "lichsutrangthai")
public class lichsutrangthai {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "malichsu")
    private Long malichsu;

    @Column(name = "madonungtuyen", nullable = false)
    private Long madonungtuyen;

    @Column(name = "trangthaicu", length = 40)
    private String trangthaicu;

    @Column(name = "trangthaimoi", nullable = false, length = 40)
    private String trangthaimoi;

    @Column(name = "ghichu", columnDefinition = "TEXT")
    private String ghichu;

    @Column(name = "nguoicapnhat")
    private Long nguoicapnhat;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymalichsu() { return malichsu; }
    public void datmalichsu(Long malichsu) { this.malichsu = malichsu; }
    public Long laymadonungtuyen() { return madonungtuyen; }
    public void datmadonungtuyen(Long madonungtuyen) { this.madonungtuyen = madonungtuyen; }
    public String laytrangthaicu() { return trangthaicu; }
    public void dattrangthaicu(String trangthaicu) { this.trangthaicu = trangthaicu; }
    public String laytrangthaimoi() { return trangthaimoi; }
    public void dattrangthaimoi(String trangthaimoi) { this.trangthaimoi = trangthaimoi; }
    public String layghichu() { return ghichu; }
    public void datghichu(String ghichu) { this.ghichu = ghichu; }
    public Long laynguoicapnhat() { return nguoicapnhat; }
    public void datnguoicapnhat(Long nguoicapnhat) { this.nguoicapnhat = nguoicapnhat; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
