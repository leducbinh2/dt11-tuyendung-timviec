package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.vieclam;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface vieclamkho extends JpaRepository<vieclam, Long> {
    @Query("SELECT v FROM vieclam v WHERE v.macongty = :macongty ORDER BY v.ngaytao DESC")
    List<vieclam> timtheomacongty(@Param("macongty") Long macongty);

    @Query("SELECT v FROM vieclam v WHERE v.macongty = :macongty AND v.trangthai = :trangthai ORDER BY v.ngaytao DESC")
    List<vieclam> timtheomacongtyvatrangthai(@Param("macongty") Long macongty, @Param("trangthai") String trangthai);

    @Query("SELECT v FROM vieclam v WHERE v.trangthai = :trangthai ORDER BY v.ngaytao DESC")
    List<vieclam> timtheotrangthai(@Param("trangthai") String trangthai);

    @Query("SELECT v FROM vieclam v ORDER BY v.ngaytao DESC")
    List<vieclam> laytatcasapxep();
}
