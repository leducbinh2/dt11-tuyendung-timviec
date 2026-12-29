package dt11.tuyendung.dichvu;

import dt11.tuyendung.mohinh.thongkehethong;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;

@Service
public class thongkedichvu {
    @PersistenceContext
    private EntityManager quanlythucthe;

    public thongkehethong laythongke(Long macongty) {
        thongkehethong kq = new thongkehethong();
        kq.dattongquan(laytongquan(macongty));
        kq.dattopkynang(laytopkynang(macongty));
        kq.datdontheongay(laydontheongay(macongty));
        kq.datchuyendoiphongvan(laychuyendoivong(macongty));
        return kq;
    }

    private Map<String, Long> laytongquan(Long macongty) {
        Map<String, Long> tongquan = new LinkedHashMap<>();
        String dieukiencongty = macongty != null ? " WHERE macongty = :macongty " : "";
        String dieukiendon = macongty != null
                ? " JOIN vieclam v ON d.mavieclam = v.mavieclam WHERE v.macongty = :macongty "
                : "";

        Query qvieclam = quanlythucthe.createNativeQuery("SELECT COUNT(*) FROM vieclam" + dieukiencongty);
        Query qvieclamdang = quanlythucthe.createNativeQuery(
                macongty != null
                        ? "SELECT COUNT(*) FROM vieclam WHERE macongty = :macongty AND trangthai = 'dangtuyen'"
                        : "SELECT COUNT(*) FROM vieclam WHERE trangthai = 'dangtuyen'");
        Query qdon = quanlythucthe.createNativeQuery("SELECT COUNT(*) FROM donungtuyen d" + dieukiendon);
        Query qphongvan = quanlythucthe.createNativeQuery(
                "SELECT COUNT(*) FROM lichphongvan l JOIN donungtuyen d ON l.madonungtuyen = d.madonungtuyen" + dieukiendon);

        if (macongty != null) {
            qvieclam.setParameter("macongty", macongty);
            qvieclamdang.setParameter("macongty", macongty);
            qdon.setParameter("macongty", macongty);
            qphongvan.setParameter("macongty", macongty);
        }

        tongquan.put("tongvieclam", ((Number) qvieclam.getSingleResult()).longValue());
        tongquan.put("vieclamdangtuyen", ((Number) qvieclamdang.getSingleResult()).longValue());
        tongquan.put("tongdonungtuyen", ((Number) qdon.getSingleResult()).longValue());
        tongquan.put("tonglichphongvan", ((Number) qphongvan.getSingleResult()).longValue());

        if (macongty == null) {
            long tongnguoidung = ((Number) quanlythucthe.createNativeQuery("SELECT COUNT(*) FROM nguoidung").getSingleResult()).longValue();
            long tongcongty = ((Number) quanlythucthe.createNativeQuery("SELECT COUNT(*) FROM congty").getSingleResult()).longValue();
            long outboxchoxuly = ((Number) quanlythucthe.createNativeQuery("SELECT COUNT(*) FROM sukienoutbox WHERE trangthai = 'choxuly'").getSingleResult()).longValue();
            tongquan.put("tongnguoidung", tongnguoidung);
            tongquan.put("tongcongty", tongcongty);
            tongquan.put("outboxchoxuly", outboxchoxuly);
        }
        return tongquan;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> laytopkynang(Long macongty) {
        String loccongty = macongty != null ? " AND v.macongty = :macongty " : "";
        String sql = """
                SELECT
                    k.tenkynang,
                    k.nhomkynang,
                    COUNT(vk.mavieclam) AS soluongtin,
                    RANK() OVER (ORDER BY COUNT(vk.mavieclam) DESC, k.tenkynang ASC) AS thuhang,
                    ROUND(COUNT(vk.mavieclam) * 100.0 / NULLIF(SUM(COUNT(vk.mavieclam)) OVER (), 0), 2) AS tylephantram
                FROM kynang k
                JOIN vieclamkynang vk ON k.makynang = vk.makynang
                JOIN vieclam v ON vk.mavieclam = v.mavieclam
                WHERE 1 = 1
                """ + loccongty + """
                GROUP BY k.makynang, k.tenkynang, k.nhomkynang
                ORDER BY soluongtin DESC, k.tenkynang ASC
                LIMIT 10
                """;
        Query q = quanlythucthe.createNativeQuery(sql);
        if (macongty != null) {
            q.setParameter("macongty", macongty);
        }
        List<Object[]> hanglist = q.getResultList();
        List<Map<String, Object>> kq = new ArrayList<>();
        for (Object[] hang : hanglist) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("tenkynang", hang[0]);
            m.put("nhomkynang", hang[1]);
            m.put("soluongtin", ((Number) hang[2]).longValue());
            m.put("thuhang", ((Number) hang[3]).longValue());
            m.put("tylephantram", ((Number) hang[4]).doubleValue());
            kq.add(m);
        }
        return kq;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> laydontheongay(Long macongty) {
        String loccongty = macongty != null ? " WHERE v.macongty = :macongty " : "";
        String sql = """
                WITH thongkengay AS (
                    SELECT
                        DATE(d.ngaytao) AS ngay,
                        COUNT(d.madonungtuyen) AS sodon
                    FROM donungtuyen d
                    JOIN vieclam v ON d.mavieclam = v.mavieclam
                """ + loccongty + """
                    GROUP BY DATE(d.ngaytao)
                )
                SELECT
                    TO_CHAR(ngay, 'YYYY-MM-DD') AS ngaychuoi,
                    sodon,
                    SUM(sodon) OVER (ORDER BY ngay ASC) AS tongtichluy,
                    sodon - COALESCE(LAG(sodon) OVER (ORDER BY ngay ASC), 0) AS chenhlech
                FROM thongkengay
                ORDER BY ngay ASC
                """;
        Query q = quanlythucthe.createNativeQuery(sql);
        if (macongty != null) {
            q.setParameter("macongty", macongty);
        }
        List<Object[]> hanglist = q.getResultList();
        List<Map<String, Object>> kq = new ArrayList<>();
        for (Object[] hang : hanglist) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("ngay", hang[0]);
            m.put("sodon", ((Number) hang[1]).longValue());
            m.put("tongtichluy", ((Number) hang[2]).longValue());
            m.put("chenhlech", ((Number) hang[3]).longValue());
            kq.add(m);
        }
        return kq;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> laychuyendoivong(Long macongty) {
        String loccongty = macongty != null ? " WHERE v.macongty = :macongty " : "";
        String sql = """
                WITH cacvong AS (
                    SELECT 1 AS thutu, 'danop' AS mavong, 'Đã nộp hồ sơ' AS tenvong
                    UNION ALL SELECT 2, 'daxem', 'Đã xem CV'
                    UNION ALL SELECT 3, 'phongvan', 'Phỏng vấn'
                    UNION ALL SELECT 4, 'denghi', 'Đề nghị nhận việc'
                    UNION ALL SELECT 5, 'trungtuyen', 'Trúng tuyển'
                ),
                donphamvi AS (
                    SELECT d.madonungtuyen, d.trangthai
                    FROM donungtuyen d
                    JOIN vieclam v ON d.mavieclam = v.mavieclam
                """ + loccongty + """
                ),
                lichsudat AS (
                    SELECT DISTINCT
                        dp.madonungtuyen,
                        CASE
                            WHEN ls.trangthaimoi = 'trungtuyen' OR dp.trangthai = 'trungtuyen' THEN 5
                            WHEN ls.trangthaimoi = 'denghi' OR dp.trangthai = 'denghi' THEN 4
                            WHEN ls.trangthaimoi = 'phongvan' OR dp.trangthai = 'phongvan' THEN 3
                            WHEN ls.trangthaimoi = 'daxem' OR dp.trangthai = 'daxem' THEN 2
                            ELSE 1
                        END AS mucdatduoc
                    FROM donphamvi dp
                    LEFT JOIN lichsutrangthai ls ON ls.madonungtuyen = dp.madonungtuyen
                ),
                mucmax AS (
                    SELECT madonungtuyen, MAX(mucdatduoc) AS muctoida
                    FROM lichsudat
                    GROUP BY madonungtuyen
                ),
                solieuvong AS (
                    SELECT
                        c.thutu,
                        c.mavong,
                        c.tenvong,
                        COUNT(m.madonungtuyen) AS sodon
                    FROM cacvong c
                    LEFT JOIN mucmax m ON m.muctoida >= c.thutu
                    GROUP BY c.thutu, c.mavong, c.tenvong
                )
                SELECT
                    thutu,
                    mavong,
                    tenvong,
                    sodon,
                    ROUND(sodon * 100.0 / NULLIF(FIRST_VALUE(sodon) OVER (ORDER BY thutu ASC), 0), 2) AS tyletong,
                    ROUND(sodon * 100.0 / NULLIF(LAG(sodon) OVER (ORDER BY thutu ASC), 0), 2) AS tylebuoctruoc
                FROM solieuvong
                ORDER BY thutu ASC
                """;
        Query q = quanlythucthe.createNativeQuery(sql);
        if (macongty != null) {
            q.setParameter("macongty", macongty);
        }
        List<Object[]> hanglist = q.getResultList();
        List<Map<String, Object>> kq = new ArrayList<>();
        for (Object[] hang : hanglist) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("thutu", ((Number) hang[0]).intValue());
            m.put("mavong", hang[1]);
            m.put("tenvong", hang[2]);
            m.put("sodon", ((Number) hang[3]).longValue());
            m.put("tyletong", hang[4] != null ? ((Number) hang[4]).doubleValue() : 0.0);
            m.put("tylebuoctruoc", hang[5] != null ? ((Number) hang[5]).doubleValue() : 100.0);
            kq.add(m);
        }
        return kq;
    }
}
