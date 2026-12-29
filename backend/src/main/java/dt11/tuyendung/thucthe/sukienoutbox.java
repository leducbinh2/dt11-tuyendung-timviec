package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "sukienoutbox")
public class sukienoutbox {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "masukien")
    private Long masukien;

    @Column(name = "loaidoituong", nullable = false, length = 50)
    private String loaidoituong = "vieclam";

    @Column(name = "madoituong", nullable = false)
    private Long madoituong;

    @Column(name = "loaisukien", nullable = false, length = 50)
    private String loaisukien;

    @Column(name = "dulieu", columnDefinition = "TEXT")
    private String dulieu;

    @Column(name = "trangthai", nullable = false, length = 30)
    private String trangthai = "choxuly";

    @Column(name = "solanthulai", nullable = false)
    private Integer solanthulai = 0;

    @Column(name = "thongbaoloi", columnDefinition = "TEXT")
    private String thongbaoloi;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    @Column(name = "ngayxuly")
    private LocalDateTime ngayxuly;

    public Long laymasukien() { return masukien; }
    public void datmasukien(Long masukien) { this.masukien = masukien; }
    public String layloaidoituong() { return loaidoituong; }
    public void datloaidoituong(String loaidoituong) { this.loaidoituong = loaidoituong; }
    public Long laymadoituong() { return madoituong; }
    public void datmadoituong(Long madoituong) { this.madoituong = madoituong; }
    public String layloaisukien() { return loaisukien; }
    public void datloaisukien(String loaisukien) { this.loaisukien = loaisukien; }
    public String laydulieu() { return dulieu; }
    public void datdulieu(String dulieu) { this.dulieu = dulieu; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public Integer laysolanthulai() { return solanthulai; }
    public void datsolanthulai(Integer solanthulai) { this.solanthulai = solanthulai; }
    public String laythongbaoloi() { return thongbaoloi; }
    public void datthongbaoloi(String thongbaoloi) { this.thongbaoloi = thongbaoloi; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public LocalDateTime layngayxuly() { return ngayxuly; }
    public void datngayxuly(LocalDateTime ngayxuly) { this.ngayxuly = ngayxuly; }
}
