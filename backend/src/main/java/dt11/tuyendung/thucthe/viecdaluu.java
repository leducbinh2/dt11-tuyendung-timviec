package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.EmbeddedId;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "viecdaluu")
public class viecdaluu {
    @EmbeddedId
    private khoaviecdaluu khoa;

    @Column(name = "ngaytao", nullable = false)
    private LocalDateTime ngaytao = LocalDateTime.now();

    public viecdaluu() {}

    public viecdaluu(Long manguoidung, Long mavieclam) {
        this.khoa = new khoaviecdaluu(manguoidung, mavieclam);
        this.ngaytao = LocalDateTime.now();
    }

    public khoaviecdaluu laykhoa() { return khoa; }
    public void datkhoa(khoaviecdaluu khoa) { this.khoa = khoa; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
}
