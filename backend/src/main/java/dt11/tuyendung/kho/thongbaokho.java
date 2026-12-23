package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.thongbao;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface thongbaokho extends JpaRepository<thongbao, Long> {
    @Query("SELECT t FROM thongbao t WHERE t.manguoidung = :manguoidung ORDER BY t.ngaytao DESC")
    List<thongbao> timtheomanguoidung(@Param("manguoidung") Long manguoidung);

    @Modifying
    @Query("UPDATE thongbao t SET t.dadoc = true WHERE t.manguoidung = :manguoidung AND t.dadoc = false")
    void danhdaudadoctatca(@Param("manguoidung") Long manguoidung);
}
