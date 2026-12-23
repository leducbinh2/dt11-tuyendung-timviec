package dt11.tuyendung.dichvu;

import dt11.tuyendung.kho.sukienoutboxkho;
import dt11.tuyendung.kho.vieclamkho;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.thucthe.sukienoutbox;
import dt11.tuyendung.thucthe.vieclam;
import java.time.LocalDateTime;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class dongbooutboxdichvu {
    private static final Logger nhatky = LoggerFactory.getLogger(dongbooutboxdichvu.class);

    private final sukienoutboxkho sukienoutboxkho;
    private final vieclamkho vieclamkho;
    private final hotrovieclamdichvu hotrovieclamdichvu;
    private final elasticsearchdichvu elasticsearchdichvu;

    public dongbooutboxdichvu(
            sukienoutboxkho sukienoutboxkho,
            vieclamkho vieclamkho,
            hotrovieclamdichvu hotrovieclamdichvu,
            elasticsearchdichvu elasticsearchdichvu) {
        this.sukienoutboxkho = sukienoutboxkho;
        this.vieclamkho = vieclamkho;
        this.hotrovieclamdichvu = hotrovieclamdichvu;
        this.elasticsearchdichvu = elasticsearchdichvu;
    }

    public void ghisukienoutbox(Long madoituong, String loaisukien, String dulieu) {
        sukienoutbox sk = new sukienoutbox();
        sk.datloaidoituong("vieclam");
        sk.datmadoituong(madoituong);
        sk.datloaisukien(loaisukien);
        sk.datdulieu(dulieu);
        sk.dattrangthai("choxuly");
        sk.datsolanthulai(0);
        sk.datngaytao(LocalDateTime.now());
        sukienoutboxkho.save(sk);
    }

    @Scheduled(fixedDelay = 3000)
    @Transactional
    public void xulydongbooutboxtudong() {
        thuchiendongbo();
    }

    @Transactional
    public int thuchiendongbo() {
        List<sukienoutbox> danhsach = sukienoutboxkho.timtheotrangthai("choxuly");
        if (danhsach.isEmpty()) {
            return 0;
        }
        int sodaxuly = 0;
        for (sukienoutbox sk : danhsach) {
            try {
                if ("xoa".equals(sk.layloaisukien())) {
                    elasticsearchdichvu.xoachimucvieclam(sk.laymadoituong());
                } else {
                    vieclam vl = vieclamkho.findById(sk.laymadoituong()).orElse(null);
                    if (vl == null) {
                        elasticsearchdichvu.xoachimucvieclam(sk.laymadoituong());
                    } else {
                        vieclamchitiet chitiet = hotrovieclamdichvu.chuyendoichitiet(vl, null);
                        elasticsearchdichvu.danhchimucvieclam(chitiet);
                    }
                }
                sk.dattrangthai("daxuly");
                sk.datthongbaoloi(null);
                sk.datngayxuly(LocalDateTime.now());
                sukienoutboxkho.save(sk);
                sodaxuly++;
            } catch (Exception ex) {
                int solan = sk.laysolanthulai() + 1;
                sk.datsolanthulai(solan);
                sk.datthongbaoloi(ex.getMessage());
                if (solan >= 5) {
                    sk.dattrangthai("loi");
                }
                sukienoutboxkho.save(sk);
                nhatky.warn("Loi dong bo outbox masukien={}: {}", sk.laymasukien(), ex.getMessage());
            }
        }
        return sodaxuly;
    }

    @Transactional
    public int dongbothucong() {
        List<sukienoutbox> danhloi = sukienoutboxkho.timtheotrangthai("loi");
        for (sukienoutbox sk : danhloi) {
            sk.dattrangthai("choxuly");
            sk.datsolanthulai(0);
            sk.datthongbaoloi(null);
            sukienoutboxkho.save(sk);
        }
        return thuchiendongbo();
    }

    @Transactional
    public int taolaisukientoanbo() {
        List<vieclam> tatca = vieclamkho.laytatcasapxep();
        for (vieclam vl : tatca) {
            ghisukienoutbox(vl.laymavieclam(), "dongbotoanbo", "{\"nguon\":\"quantridongbo\"}");
        }
        return thuchiendongbo();
    }
}
