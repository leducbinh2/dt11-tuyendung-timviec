package dt11.tuyendung.thucthe;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class khoaviecdaluu implements Serializable {
    @Column(name = "manguoidung")
    private Long manguoidung;

    @Column(name = "mavieclam")
    private Long mavieclam;

    public khoaviecdaluu() {}

    public khoaviecdaluu(Long manguoidung, Long mavieclam) {
        this.manguoidung = manguoidung;
        this.mavieclam = mavieclam;
    }

    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof khoaviecdaluu that)) return false;
        return Objects.equals(manguoidung, that.manguoidung) && Objects.equals(mavieclam, that.mavieclam);
    }

    @Override
    public int hashCode() {
        return Objects.hash(manguoidung, mavieclam);
    }
}
