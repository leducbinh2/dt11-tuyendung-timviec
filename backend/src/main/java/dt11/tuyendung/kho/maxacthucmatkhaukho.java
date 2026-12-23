package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.maxacthucmatkhau;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface maxacthucmatkhaukho extends JpaRepository<maxacthucmatkhau, Long> {
    @Query("SELECT m FROM maxacthucmatkhau m WHERE m.manguoidung = :manguoidung AND m.dasudung = false ORDER BY m.ngaytao DESC, m.mamaxacthuc DESC")
    List<maxacthucmatkhau> timconhieuluc(@Param("manguoidung") Long manguoidung);

    @Modifying(flushAutomatically = true)
    @Query("UPDATE maxacthucmatkhau m SET m.dasudung = true WHERE m.manguoidung = :manguoidung AND m.dasudung = false")
    int vohieuhoatatca(@Param("manguoidung") Long manguoidung);
}
