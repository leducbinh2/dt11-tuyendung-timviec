package dt11.tuyendung.thucthe;

import jakarta.persistence.EmbeddedId;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;

@Entity
@Table(name = "vieclamkynang")
public class vieclamkynang {
    @EmbeddedId
    private khoavieclamkynang khoa;

    public vieclamkynang() {}

    public vieclamkynang(Long mavieclam, Long makynang) {
        this.khoa = new khoavieclamkynang(mavieclam, makynang);
    }

    public khoavieclamkynang laykhoa() { return khoa; }
    public void datkhoa(khoavieclamkynang khoa) { this.khoa = khoa; }
}
