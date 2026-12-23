package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.lichphongvan;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface lichphongvankho extends JpaRepository<lichphongvan, Long> {
    @Query("SELECT l FROM lichphongvan l WHERE l.madonungtuyen = :madonungtuyen ORDER BY l.thoigian DESC")
    List<lichphongvan> timtheomadon(@Param("madonungtuyen") Long madonungtuyen);

    @Query("SELECT l FROM lichphongvan l JOIN donungtuyen d ON l.madonungtuyen = d.madonungtuyen WHERE d.manguoidung = :manguoidung ORDER BY l.thoigian ASC")
    List<lichphongvan> timtheoungvien(@Param("manguoidung") Long manguoidung);

    @Query("SELECT l FROM lichphongvan l JOIN donungtuyen d ON l.madonungtuyen = d.madonungtuyen JOIN vieclam v ON d.mavieclam = v.mavieclam WHERE v.macongty = :macongty ORDER BY l.thoigian ASC")
    List<lichphongvan> timtheocongty(@Param("macongty") Long macongty);
}
