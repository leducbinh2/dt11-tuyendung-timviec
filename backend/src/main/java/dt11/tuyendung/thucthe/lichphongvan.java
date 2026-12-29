package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "lichphongvan")
public class lichphongvan {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "malichphongvan")
    private Long malichphongvan;

    @Column(name = "madonungtuyen", nullable = false)
    private Long madonungtuyen;

    @Column(name = "thoigian", nullable = false)
    private LocalDateTime thoigian;

    @Column(name = "diadiem", length = 255)
    private String diadiem;

    @Column(name = "hinhthuc", nullable = false, length = 50)
    private String hinhthuc = "tructuyen";

    @Column(name = "duongdanphonghop", length = 500)
    private String duongdanphonghop;

    @Column(name = "ghichu", columnDefinition = "TEXT")
    private String ghichu;

    @Column(name = "trangthai", nullable = false, length = 30)
    private String trangthai = "dalenlich";

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public Long laymalichphongvan() { return malichphongvan; }
    public void datmalichphongvan(Long malichphongvan) { this.malichphongvan = malichphongvan; }
    public Long laymadonungtuyen() { return madonungtuyen; }
    public void datmadonungtuyen(Long madonungtuyen) { this.madonungtuyen = madonungtuyen; }
    public LocalDateTime laythoigian() { return thoigian; }
    public void datthoigian(LocalDateTime thoigian) { this.thoigian = thoigian; }
    public String laydiadiem() { return diadiem; }
    public void datdiadiem(String diadiem) { this.diadiem = diadiem; }
    public String layhinhthuc() { return hinhthuc; }
    public void dathinhthuc(String hinhthuc) { this.hinhthuc = hinhthuc; }
    public String layduongdanphonghop() { return duongdanphonghop; }
    public void datduongdanphonghop(String duongdanphonghop) { this.duongdanphonghop = duongdanphonghop; }
    public String layghichu() { return ghichu; }
    public void datghichu(String ghichu) { this.ghichu = ghichu; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
