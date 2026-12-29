package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.sukienoutbox;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface sukienoutboxkho extends JpaRepository<sukienoutbox, Long> {
    @Query("SELECT s FROM sukienoutbox s WHERE s.trangthai = :trangthai ORDER BY s.ngaytao ASC, s.masukien ASC")
    List<sukienoutbox> timtheotrangthai(@Param("trangthai") String trangthai);

    @Query("SELECT s FROM sukienoutbox s ORDER BY s.ngaytao DESC, s.masukien DESC")
    List<sukienoutbox> laytatcasapxep();
}
