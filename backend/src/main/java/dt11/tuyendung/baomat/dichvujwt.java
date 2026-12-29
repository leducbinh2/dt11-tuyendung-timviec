package dt11.tuyendung.baomat;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import javax.crypto.SecretKey;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class dichvujwt {
    private final SecretKey khoaky;
    private final long thoihan;

    public dichvujwt(
            @Value("${hethong.jwt.khoabimat}") String khoabimat,
            @Value("${hethong.jwt.thoihan}") long thoihan) {
        this.khoaky = Keys.hmacShaKeyFor(khoabimat.getBytes(StandardCharsets.UTF_8));
        this.thoihan = thoihan;
    }

    public String taotoken(Long manguoidung, String email, String tenvaitro) {
        Date hientai = new Date();
        Date hethan = new Date(hientai.getTime() + thoihan);
        return Jwts.builder()
                .subject(email)
                .claim("manguoidung", manguoidung)
                .claim("tenvaitro", tenvaitro)
                .issuedAt(hientai)
                .expiration(hethan)
                .signWith(khoaky)
                .compact();
    }

    public Claims giaimatoken(String matoken) {
        return Jwts.parser()
                .verifyWith(khoaky)
                .build()
                .parseSignedClaims(matoken)
                .getPayload();
    }

    public boolean kiemtratoken(String matoken) {
        try {
            giaimatoken(matoken);
            return true;
        } catch (Exception ex) {
            return false;
        }
    }
}
