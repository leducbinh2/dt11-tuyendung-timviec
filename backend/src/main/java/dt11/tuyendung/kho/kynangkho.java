package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.kynang;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface kynangkho extends JpaRepository<kynang, Long> {
    @Query("SELECT k FROM kynang k WHERE LOWER(k.tenkynang) = LOWER(:tenkynang)")
    Optional<kynang> timtheotenkynang(@Param("tenkynang") String tenkynang);

    @Query("SELECT k FROM kynang k ORDER BY k.tenkynang ASC")
    List<kynang> laytatcasapxep();

    @Query("SELECT k FROM kynang k JOIN vieclamkynang vk ON k.makynang = vk.khoa.makynang WHERE vk.khoa.mavieclam = :mavieclam ORDER BY k.tenkynang ASC")
    List<kynang> laytheomavieclam(@Param("mavieclam") Long mavieclam);
}
