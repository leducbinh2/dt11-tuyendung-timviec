package dt11.tuyendung.baomat;

import dt11.tuyendung.kho.nguoidungkho;
import dt11.tuyendung.kho.vaitrokho;
import dt11.tuyendung.thucthe.nguoidung;
import dt11.tuyendung.thucthe.vaitro;
import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class bolocjwt extends OncePerRequestFilter {
    private final dichvujwt dichvujwt;
    private final nguoidungkho nguoidungkho;
    private final vaitrokho vaitrokho;

    public bolocjwt(dichvujwt dichvujwt, nguoidungkho nguoidungkho, vaitrokho vaitrokho) {
        this.dichvujwt = dichvujwt;
        this.nguoidungkho = nguoidungkho;
        this.vaitrokho = vaitrokho;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest yeucau,
            HttpServletResponse phanhoi,
            FilterChain chuoi) throws ServletException, IOException {
        String tieude = yeucau.getHeader("Authorization");
        if (tieude != null && tieude.startsWith("Bearer ")) {
            String matoken = tieude.substring(7);
            if (dichvujwt.kiemtratoken(matoken)) {
                Claims thongtin = dichvujwt.giaimatoken(matoken);
                String email = thongtin.getSubject();
                nguoidung ng = nguoidungkho.timtheoemail(email).orElse(null);
                if (ng != null && "hoatdong".equals(ng.laytrangthai())) {
                    vaitro vt = vaitrokho.findById(ng.laymavaitro()).orElse(null);
                    if (vt != null) {
                        var xacthuc = new UsernamePasswordAuthenticationToken(
                                ng,
                                null,
                                List.of(new SimpleGrantedAuthority(vt.laytenvaitro())));
                        SecurityContextHolder.getContext().setAuthentication(xacthuc);
                    }
                }
            }
        }
        chuoi.doFilter(yeucau, phanhoi);
    }
}
