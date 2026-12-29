package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.khoaviecdaluu;
import dt11.tuyendung.thucthe.viecdaluu;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface viecdaluukho extends JpaRepository<viecdaluu, khoaviecdaluu> {
    @Query("SELECT v FROM viecdaluu v WHERE v.khoa.manguoidung = :manguoidung ORDER BY v.ngaytao DESC")
    List<viecdaluu> timtheomanguoidung(@Param("manguoidung") Long manguoidung);

    @Query("SELECT COUNT(v) > 0 FROM viecdaluu v WHERE v.khoa.manguoidung = :manguoidung AND v.khoa.mavieclam = :mavieclam")
    boolean kiemtratontai(@Param("manguoidung") Long manguoidung, @Param("mavieclam") Long mavieclam);
}
