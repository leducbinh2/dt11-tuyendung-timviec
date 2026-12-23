package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.lichsutrangthai;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface lichsutrangthaikho extends JpaRepository<lichsutrangthai, Long> {
    @Query("SELECT l FROM lichsutrangthai l WHERE l.madonungtuyen = :madonungtuyen ORDER BY l.ngaytao ASC, l.malichsu ASC")
    List<lichsutrangthai> timtheomadon(@Param("madonungtuyen") Long madonungtuyen);
}
