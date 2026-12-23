package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "vaitro")
public class vaitro {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "mavaitro")
    private Long mavaitro;

    @Column(name = "tenvaitro", nullable = false, unique = true, length = 50)
    private String tenvaitro;

    @Column(name = "mota", columnDefinition = "TEXT")
    private String mota;

    public Long laymavaitro() { return mavaitro; }
    public void datmavaitro(Long mavaitro) { this.mavaitro = mavaitro; }
    public String laytenvaitro() { return tenvaitro; }
    public void dattenvaitro(String tenvaitro) { this.tenvaitro = tenvaitro; }
    public String laymota() { return mota; }
    public void datmota(String mota) { this.mota = mota; }
}
