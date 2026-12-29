package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.donungtuyen;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface donungtuyenkho extends JpaRepository<donungtuyen, Long> {
    @Query("SELECT d FROM donungtuyen d WHERE d.mavieclam = :mavieclam AND d.manguoidung = :manguoidung")
    Optional<donungtuyen> timtheovieclamvanguoidung(@Param("mavieclam") Long mavieclam, @Param("manguoidung") Long manguoidung);

    @Query("SELECT d FROM donungtuyen d WHERE d.manguoidung = :manguoidung ORDER BY d.ngaytao DESC")
    List<donungtuyen> timtheomanguoidung(@Param("manguoidung") Long manguoidung);

    @Query("SELECT d FROM donungtuyen d JOIN vieclam v ON d.mavieclam = v.mavieclam WHERE v.macongty = :macongty ORDER BY d.ngaytao DESC")
    List<donungtuyen> timtheomacongty(@Param("macongty") Long macongty);

    @Query("SELECT d FROM donungtuyen d WHERE d.mavieclam = :mavieclam ORDER BY d.ngaytao DESC")
    List<donungtuyen> timtheomavieclam(@Param("mavieclam") Long mavieclam);
}
