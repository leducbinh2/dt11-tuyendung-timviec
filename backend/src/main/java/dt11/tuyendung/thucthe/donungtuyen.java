package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "donungtuyen")
public class donungtuyen {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "madonungtuyen")
    private Long madonungtuyen;

    @Column(name = "mavieclam", nullable = false)
    private Long mavieclam;

    @Column(name = "manguoidung", nullable = false)
    private Long manguoidung;

    @Column(name = "mahosocv")
    private Long mahosocv;

    @Column(name = "tieudecv", nullable = false, length = 200)
    private String tieudecv;

    @Column(name = "duongdancv", nullable = false, length = 500)
    private String duongdancv;

    @Column(name = "thugioithieu", columnDefinition = "TEXT")
    private String thugioithieu;

    @Column(name = "trangthai", nullable = false, length = 40)
    private String trangthai = "danop";

    @Column(name = "ghichunhatuyendung", columnDefinition = "TEXT")
    private String ghichunhatuyendung;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    @Column(name = "ngaycapnhat", nullable = false)
    private LocalDateTime ngaycapnhat = LocalDateTime.now();

    public Long laymadonungtuyen() { return madonungtuyen; }
    public void datmadonungtuyen(Long madonungtuyen) { this.madonungtuyen = madonungtuyen; }
    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public Long laymahosocv() { return mahosocv; }
    public void datmahosocv(Long mahosocv) { this.mahosocv = mahosocv; }
    public String laytieudecv() { return tieudecv; }
    public void dattieudecv(String tieudecv) { this.tieudecv = tieudecv; }
    public String layduongdancv() { return duongdancv; }
    public void datduongdancv(String duongdancv) { this.duongdancv = duongdancv; }
    public String laythugioithieu() { return thugioithieu; }
    public void datthugioithieu(String thugioithieu) { this.thugioithieu = thugioithieu; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public String layghichunhatuyendung() { return ghichunhatuyendung; }
    public void datghichunhatuyendung(String ghichunhatuyendung) { this.ghichunhatuyendung = ghichunhatuyendung; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public LocalDateTime layngaycapnhat() { return ngaycapnhat; }
    public void datngaycapnhat(LocalDateTime ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
}
