package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.congty;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface congtykho extends JpaRepository<congty, Long> {
    @Query("SELECT c FROM congty c WHERE c.manguoidung = :manguoidung")
    Optional<congty> timtheomanguoidung(@Param("manguoidung") Long manguoidung);

    @Query("SELECT c FROM congty c WHERE c.trangthai = :trangthai ORDER BY c.ngaytao DESC")
    List<congty> timtheotrangthai(@Param("trangthai") String trangthai);

    @Query("SELECT c FROM congty c ORDER BY c.ngaytao DESC")
    List<congty> laytatcasapxep();
}
