package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.khoavieclamkynang;
import dt11.tuyendung.thucthe.vieclamkynang;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface vieclamkynangkho extends JpaRepository<vieclamkynang, khoavieclamkynang> {
    @Modifying
    @Query("DELETE FROM vieclamkynang vk WHERE vk.khoa.mavieclam = :mavieclam")
    void xoatheomavieclam(@Param("mavieclam") Long mavieclam);
}
