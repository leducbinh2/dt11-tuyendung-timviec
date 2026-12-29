package dt11.tuyendung.kho;

import dt11.tuyendung.thucthe.vaitro;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface vaitrokho extends JpaRepository<vaitro, Long> {
    @Query("SELECT v FROM vaitro v WHERE v.tenvaitro = :tenvaitro")
    Optional<vaitro> timtheotenvaitro(@Param("tenvaitro") String tenvaitro);
}
