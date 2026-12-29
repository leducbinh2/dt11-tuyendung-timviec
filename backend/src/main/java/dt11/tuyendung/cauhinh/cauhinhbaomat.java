package dt11.tuyendung.cauhinh;

import com.fasterxml.jackson.databind.ObjectMapper;
import dt11.tuyendung.baomat.bolocjwt;
import dt11.tuyendung.mohinh.loichuan;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

@Configuration
@EnableWebSecurity
public class cauhinhbaomat {
    private final bolocjwt bolocjwt;
    private final ObjectMapper bocuyenjson;

    public cauhinhbaomat(bolocjwt bolocjwt, ObjectMapper bocuyenjson) {
        this.bolocjwt = bolocjwt;
        this.bocuyenjson = bocuyenjson;
    }

    @Bean
    public PasswordEncoder mahoamatkhau() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public CorsConfigurationSource nguoncors() {
        CorsConfiguration cauhinh = new CorsConfiguration();
        cauhinh.setAllowedOrigins(List.of(
                "http://localhost:3000",
                "http://127.0.0.1:3000",
                "http://localhost:5173",
                "http://127.0.0.1:5173"));
        cauhinh.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        cauhinh.setAllowedHeaders(List.of("*"));
        cauhinh.setAllowCredentials(true);
        UrlBasedCorsConfigurationSource nguon = new UrlBasedCorsConfigurationSource();
        nguon.registerCorsConfiguration("/**", cauhinh);
        return nguon;
    }

    @Bean
    public SecurityFilterChain chuoibaomat(HttpSecurity http) throws Exception {
        http
                .cors(cors -> cors.configurationSource(nguoncors()))
                .csrf(csrf -> csrf.disable())
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(eh -> eh
                        .authenticationEntryPoint((yeucau, phanhoi, loi) -> {
                            phanhoi.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                            phanhoi.setContentType(MediaType.APPLICATION_JSON_VALUE);
                            phanhoi.setCharacterEncoding("UTF-8");
                            phanhoi.getWriter().write(bocuyenjson.writeValueAsString(
                                    new loichuan(401, "Vui long dang nhap de tiep tuc", null)));
                        })
                        .accessDeniedHandler((yeucau, phanhoi, loi) -> {
                            phanhoi.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            phanhoi.setContentType(MediaType.APPLICATION_JSON_VALUE);
                            phanhoi.setCharacterEncoding("UTF-8");
                            phanhoi.getWriter().write(bocuyenjson.writeValueAsString(
                                    new loichuan(403, "Ban khong co quyen truy cap chuc nang nay", null)));
                        }))
                .authorizeHttpRequests(quyen -> quyen
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers(
                                "/api/xacthuc/dangnhap",
                                "/api/xacthuc/dangky",
                                "/api/xacthuc/quenmatkhau",
                                "/api/xacthuc/datlaimatkhau",
                                "/api/xacthuc/kiemtravaitro").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/vieclam/**", "/api/congty/**", "/api/kynang/**", "/api/hethong/**").permitAll()
                        .requestMatchers("/api/ungvien/**").hasAuthority("ungvien")
                        .requestMatchers("/api/nhatuyendung/**").hasAuthority("nhatuyendung")
                        .requestMatchers("/api/quantri/**").hasAuthority("quantrivien")
                        .anyRequest().authenticated())
                .addFilterBefore(bolocjwt, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
