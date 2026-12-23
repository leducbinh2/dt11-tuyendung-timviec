package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "nguoidung")
public class nguoidung {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "manguoidung")
    private Long manguoidung;

    @Column(name = "hovaten", nullable = false, length = 150)
    private String hovaten;

    @Column(name = "email", nullable = false, unique = true, length = 150)
    private String email;

    @Column(name = "matkhau", nullable = false, length = 255)
    private String matkhau;

    @Column(name = "sodienthoai", length = 20)
    private String sodienthoai;

    @Column(name = "mavaitro", nullable = false)
    private Long mavaitro;

    @Column(name = "trangthai", nullable = false, length = 30)
    private String trangthai = "hoatdong";

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    @Column(name = "ngaycapnhat", nullable = false)
    private LocalDateTime ngaycapnhat = LocalDateTime.now();

    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String layhovaten() { return hovaten; }
    public void dathovaten(String hovaten) { this.hovaten = hovaten; }
    public String layemail() { return email; }
    public void datemail(String email) { this.email = email; }
    public String laymatkhau() { return matkhau; }
    public void datmatkhau(String matkhau) { this.matkhau = matkhau; }
    public String laysodienthoai() { return sodienthoai; }
    public void datsodienthoai(String sodienthoai) { this.sodienthoai = sodienthoai; }
    public Long laymavaitro() { return mavaitro; }
    public void datmavaitro(Long mavaitro) { this.mavaitro = mavaitro; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public LocalDateTime layngaycapnhat() { return ngaycapnhat; }
    public void datngaycapnhat(LocalDateTime ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
}
