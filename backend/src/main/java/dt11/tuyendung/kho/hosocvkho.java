package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.hosocv;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface hosocvkho extends JpaRepository<hosocv, Long> {
    @Query("SELECT h FROM hosocv h WHERE h.manguoidung = :manguoidung ORDER BY h.macdinh DESC, h.ngaytao DESC")
    List<hosocv> timtheomanguoidung(@Param("manguoidung") Long manguoidung);

    @Modifying
    @Query("UPDATE hosocv h SET h.macdinh = false WHERE h.manguoidung = :manguoidung")
    void bochonmacdinh(@Param("manguoidung") Long manguoidung);
}
