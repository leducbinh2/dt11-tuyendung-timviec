package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.nguoidung;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface nguoidungkho extends JpaRepository<nguoidung, Long> {
    @Query("SELECT n FROM nguoidung n WHERE LOWER(n.email) = LOWER(:email)")
    Optional<nguoidung> timtheoemail(@Param("email") String email);

    @Query("SELECT n FROM nguoidung n ORDER BY n.ngaytao DESC")
    List<nguoidung> laytatcasapxep();
}
