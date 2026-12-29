package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class khoavieclamkynang implements Serializable {
    @Column(name = "mavieclam")
    private Long mavieclam;

    @Column(name = "makynang")
    private Long makynang;

    public khoavieclamkynang() {}

    public khoavieclamkynang(Long mavieclam, Long makynang) {
        this.mavieclam = mavieclam;
        this.makynang = makynang;
    }

    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }
    public Long laymakynang() { return makynang; }
    public void datmakynang(Long makynang) { this.makynang = makynang; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof khoavieclamkynang that)) return false;
        return Objects.equals(mavieclam, that.mavieclam) && Objects.equals(makynang, that.makynang);
    }

    @Override
    public int hashCode() {
        return Objects.hash(mavieclam, makynang);
    }
}
