package dt11.tuyendung.dichvu;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import dt11.tuyendung.kho.vieclamkho;
import dt11.tuyendung.mohinh.ketquatimkiem;
import dt11.tuyendung.mohinh.mucfacet;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.thucthe.vieclam;
import jakarta.annotation.PostConstruct;
import java.text.Normalizer;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

@Service
public class elasticsearchdichvu {
    private static final Logger nhatky = LoggerFactory.getLogger(elasticsearchdichvu.class);
    private static final String tenchimuc = "chimucvieclam";
    private static final DateTimeFormatter dinhdangngay = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss");

    private final RestClient maykhaches;
    private final ObjectMapper bocuyenjson;
    private final hotrovieclamdichvu hotrovieclamdichvu;
    private final vieclamkho vieclamkho;
    private volatile boolean dakhoitaochimuc = false;

    public elasticsearchdichvu(
            @Value("${hethong.elasticsearch.duongdan}") String duongdan,
            ObjectMapper bocuyenjson,
            hotrovieclamdichvu hotrovieclamdichvu,
            vieclamkho vieclamkho) {
        this.maykhaches = RestClient.builder().baseUrl(duongdan).build();
        this.bocuyenjson = bocuyenjson;
        this.hotrovieclamdichvu = hotrovieclamdichvu;
        this.vieclamkho = vieclamkho;
    }

    @PostConstruct
    public void khoitaobandau() {
        try {
            dambaotontaichimuc();
        } catch (Exception ex) {
            nhatky.warn("Chua ket noi duoc Elasticsearch khi khoi dong: {}", ex.getMessage());
        }
    }

    public synchronized void dambaotontaichimuc() {
        if (dakhoitaochimuc) {
            return;
        }
        try {
            Boolean tontai = maykhaches.head()
                    .uri("/" + tenchimuc)
                    .exchange((req, res) -> res.getStatusCode().is2xxSuccessful());
            if (Boolean.TRUE.equals(tontai)) {
                dakhoitaochimuc = true;
                return;
            }
        } catch (Exception ignored) {
        }

        String cauhinhchimuc = """
                {
                  "settings": {
                    "analysis": {
                      "filter": {
                        "bolocedgengram": {
                          "type": "edge_ngram",
                          "min_gram": 2,
                          "max_gram": 20
                        }
                      },
                      "analyzer": {
                        "phantichtiengviet": {
                          "type": "custom",
                          "tokenizer": "standard",
                          "filter": ["lowercase", "asciifolding"]
                        },
                        "goiytu": {
                          "type": "custom",
                          "tokenizer": "standard",
                          "filter": ["lowercase", "asciifolding", "bolocedgengram"]
                        },
                        "timkiemgoiytu": {
                          "type": "custom",
                          "tokenizer": "standard",
                          "filter": ["lowercase", "asciifolding"]
                        }
                      }
                    }
                  },
                  "mappings": {
                    "properties": {
                      "mavieclam": { "type": "long" },
                      "macongty": { "type": "long" },
                      "tencongty": {
                        "type": "text",
                        "analyzer": "phantichtiengviet",
                        "fields": { "tukhoa": { "type": "keyword" } }
                      },
                      "logo": { "type": "keyword" },
                      "diachicongty": { "type": "text", "analyzer": "phantichtiengviet" },
                      "tieude": {
                        "type": "text",
                        "analyzer": "phantichtiengviet",
                        "fields": {
                          "goiy": {
                            "type": "text",
                            "analyzer": "goiytu",
                            "search_analyzer": "timkiemgoiytu"
                          }
                        }
                      },
                      "mota": { "type": "text", "analyzer": "phantichtiengviet" },
                      "yeucau": { "type": "text", "analyzer": "phantichtiengviet" },
                      "quyenloi": { "type": "text", "analyzer": "phantichtiengviet" },
                      "danhsachkynang": {
                        "type": "text",
                        "analyzer": "phantichtiengviet",
                        "fields": {
                          "tukhoa": { "type": "keyword" },
                          "goiy": {
                            "type": "text",
                            "analyzer": "goiytu",
                            "search_analyzer": "timkiemgoiytu"
                          }
                        }
                      },
                      "danhsachmakynang": { "type": "long" },
                      "luongtoithieu": { "type": "long" },
                      "luongtoida": { "type": "long" },
                      "khoangluong": { "type": "keyword" },
                      "diadiem": { "type": "keyword" },
                      "capbac": { "type": "keyword" },
                      "hinhthuclamviec": { "type": "keyword" },
                      "soluongtuyen": { "type": "integer" },
                      "hannop": { "type": "keyword" },
                      "trangthai": { "type": "keyword" },
                      "ngaytao": { "type": "date" }
                    }
                  }
                }
                """;

        maykhaches.put()
                .uri("/" + tenchimuc)
                .contentType(MediaType.APPLICATION_JSON)
                .body(cauhinhchimuc)
                .retrieve()
                .toBodilessEntity();
        dakhoitaochimuc = true;
    }

    public void danhchimucvieclam(vieclamchitiet vl) {
        dambaotontaichimuc();
        try {
            Map<String, Object> tailieu = new LinkedHashMap<>();
            tailieu.put("mavieclam", vl.laymavieclam());
            tailieu.put("macongty", vl.laymacongty());
            tailieu.put("tencongty", vl.laytencongty());
            tailieu.put("logo", vl.laylogo());
            tailieu.put("diachicongty", vl.laydiachicongty());
            tailieu.put("tieude", vl.laytieude());
            tailieu.put("mota", vl.laymota());
            tailieu.put("yeucau", vl.layyeucau());
            tailieu.put("quyenloi", vl.layquyenloi());
            tailieu.put("danhsachkynang", vl.laydanhsachkynang());
            tailieu.put("danhsachmakynang", vl.laydanhsachmakynang());
            tailieu.put("luongtoithieu", vl.layluongtoithieu());
            tailieu.put("luongtoida", vl.layluongtoida());
            tailieu.put("khoangluong", vl.laykhoangluong());
            tailieu.put("diadiem", vl.laydiadiem());
            tailieu.put("capbac", vl.laycapbac());
            tailieu.put("hinhthuclamviec", vl.layhinhthuclamviec());
            tailieu.put("soluongtuyen", vl.laysoluongtuyen());
            tailieu.put("hannop", vl.layhannop() != null ? vl.layhannop().toString() : null);
            tailieu.put("trangthai", vl.laytrangthai());
            tailieu.put("ngaytao", vl.layngaytao() != null ? vl.layngaytao().format(dinhdangngay) : null);

            maykhaches.put()
                    .uri("/" + tenchimuc + "/_doc/" + vl.laymavieclam() + "?refresh=wait_for")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(bocuyenjson.writeValueAsString(tailieu))
                    .retrieve()
                    .toBodilessEntity();
        } catch (Exception ex) {
            throw new RuntimeException("Loi danh chi muc Elasticsearch: " + ex.getMessage(), ex);
        }
    }

    public void xoachimucvieclam(Long mavieclam) {
        dambaotontaichimuc();
        try {
            maykhaches.delete()
                    .uri("/" + tenchimuc + "/_doc/" + mavieclam + "?refresh=wait_for")
                    .exchange((req, res) -> null);
        } catch (Exception ex) {
            throw new RuntimeException("Loi xoa chi muc Elasticsearch: " + ex.getMessage(), ex);
        }
    }

    public ketquatimkiem timkiemvieclam(
            String tukhoa,
            List<String> diadiem,
            List<String> capbac,
            List<String> khoangluong,
            List<String> hinhthuclamviec,
            String kynang,
            String sapxep,
            int trang,
            int kichco,
            Long manguoidung) {
        try {
            dambaotontaichimuc();
            Map<String, Object> truyvan = new LinkedHashMap<>();
            truyvan.put("from", trang * kichco);
            truyvan.put("size", kichco);

            List<Object> dieukienbatbuoc = new ArrayList<>();
            List<Object> dieukienloc = new ArrayList<>();
            dieukienloc.add(Map.of("term", Map.of("trangthai", "dangtuyen")));

            if (tukhoa != null && !tukhoa.isBlank()) {
                Map<String, Object> datruong = new LinkedHashMap<>();
                datruong.put("query", tukhoa.trim());
                datruong.put("fields", List.of("tieude^3", "danhsachkynang^2", "mota^1", "tencongty^1.5"));
                datruong.put("type", "best_fields");
                datruong.put("fuzziness", "AUTO");
                dieukienbatbuoc.add(Map.of("multi_match", datruong));
            } else {
                dieukienbatbuoc.add(Map.of("match_all", Map.of()));
            }

            if (kynang != null && !kynang.isBlank()) {
                dieukienloc.add(Map.of("term", Map.of("danhsachkynang.tukhoa", kynang.trim())));
            }

            Map<String, Object> boolchinh = new LinkedHashMap<>();
            boolchinh.put("must", dieukienbatbuoc);
            boolchinh.put("filter", dieukienloc);
            truyvan.put("query", Map.of("bool", boolchinh));

            List<Object> locdiadiem = (diadiem != null && !diadiem.isEmpty())
                    ? List.of(Map.of("terms", Map.of("diadiem", diadiem)))
                    : List.of();
            List<Object> loccapbac = (capbac != null && !capbac.isEmpty())
                    ? List.of(Map.of("terms", Map.of("capbac", capbac)))
                    : List.of();
            List<Object> lockhoangluong = (khoangluong != null && !khoangluong.isEmpty())
                    ? List.of(Map.of("terms", Map.of("khoangluong", khoangluong)))
                    : List.of();
            List<Object> lochinhthuc = (hinhthuclamviec != null && !hinhthuclamviec.isEmpty())
                    ? List.of(Map.of("terms", Map.of("hinhthuclamviec", hinhthuclamviec)))
                    : List.of();

            List<Object> lochienthi = new ArrayList<>();
            lochienthi.addAll(locdiadiem);
            lochienthi.addAll(loccapbac);
            lochienthi.addAll(lockhoangluong);
            lochienthi.addAll(lochinhthuc);
            if (!lochienthi.isEmpty()) {
                truyvan.put("post_filter", Map.of("bool", Map.of("filter", lochienthi)));
            }

            Map<String, Object> noibat = new LinkedHashMap<>();
            noibat.put("pre_tags", List.of("<mark>"));
            noibat.put("post_tags", List.of("</mark>"));
            noibat.put("fields", Map.of(
                    "tieude", Map.of("number_of_fragments", 0),
                    "mota", Map.of("fragment_size", 160, "number_of_fragments", 2)));
            truyvan.put("highlight", noibat);

            if ("luongcaonhat".equals(sapxep)) {
                truyvan.put("sort", List.of(Map.of("luongtoida", Map.of("order", "desc"))));
            } else if ("moinhat".equals(sapxep) || tukhoa == null || tukhoa.isBlank()) {
                truyvan.put("sort", List.of(Map.of("ngaytao", Map.of("order", "desc"))));
            }

            List<Object> ngoaidiadiem = gheploc(loccapbac, lockhoangluong, lochinhthuc);
            List<Object> ngoaicapbac = gheploc(locdiadiem, lockhoangluong, lochinhthuc);
            List<Object> ngoailuong = gheploc(locdiadiem, loccapbac, lochinhthuc);
            List<Object> ngoaihinhthuc = gheploc(locdiadiem, loccapbac, lockhoangluong);

            Map<String, Object> tonghop = new LinkedHashMap<>();
            tonghop.put("diadiem", taobohopfacet("diadiem", ngoaidiadiem));
            tonghop.put("capbac", taobohopfacet("capbac", ngoaicapbac));
            tonghop.put("khoangluong", taobohopfacet("khoangluong", ngoailuong));
            tonghop.put("hinhthuclamviec", taobohopfacet("hinhthuclamviec", ngoaihinhthuc));
            truyvan.put("aggs", tonghop);

            String phanhoichuoi = maykhaches.post()
                    .uri("/" + tenchimuc + "/_search")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(bocuyenjson.writeValueAsString(truyvan))
                    .retrieve()
                    .body(String.class);

            JsonNode goc = bocuyenjson.readTree(phanhoichuoi);
            ketquatimkiem kq = new ketquatimkiem();
            kq.dattrang(trang);
            kq.datkichco(kichco);
            kq.dattongso(goc.path("hits").path("total").path("value").asLong(0));

            List<vieclamchitiet> danhsach = new ArrayList<>();
            for (JsonNode hit : goc.path("hits").path("hits")) {
                vieclamchitiet item = docvieclamtunode(hit, manguoidung);
                if (item != null) {
                    danhsach.add(item);
                }
            }
            kq.datdanhsachvieclam(danhsach);

            JsonNode aggs = goc.path("aggregations");
            kq.datbophandiadiem(docfacet(aggs.path("diadiem")));
            kq.datbophancapbac(docfacet(aggs.path("capbac")));
            kq.datbophankhoangluong(docfacet(aggs.path("khoangluong")));
            kq.datbophanhinhthuclamviec(docfacet(aggs.path("hinhthuclamviec")));

            return kq;
        } catch (Exception ex) {
            nhatky.warn("Loi tim kiem Elasticsearch, chuyen sang du phong PostgreSQL: {}", ex.getMessage());
            return timkiemduphongcsdl(tukhoa, diadiem, capbac, khoangluong, hinhthuclamviec, kynang, sapxep, trang, kichco, manguoidung);
        }
    }

    public List<String> goiytimkiem(String tukhoa) {
        if (tukhoa == null || tukhoa.isBlank()) {
            return List.of();
        }
        try {
            dambaotontaichimuc();
            Map<String, Object> truyvan = new LinkedHashMap<>();
            truyvan.put("size", 10);
            truyvan.put("_source", List.of("tieude", "danhsachkynang"));
            truyvan.put("query", Map.of("bool", Map.of(
                    "filter", List.of(Map.of("term", Map.of("trangthai", "dangtuyen"))),
                    "must", List.of(Map.of("multi_match", Map.of(
                            "query", tukhoa.trim(),
                            "fields", List.of("tieude.goiy^2", "danhsachkynang.goiy")))))));

            String phanhoichuoi = maykhaches.post()
                    .uri("/" + tenchimuc + "/_search")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(bocuyenjson.writeValueAsString(truyvan))
                    .retrieve()
                    .body(String.class);

            JsonNode goc = bocuyenjson.readTree(phanhoichuoi);
            Set<String> goiy = new LinkedHashSet<>();
            String tukhoachuan = bodau(tukhoa.trim());
            for (JsonNode hit : goc.path("hits").path("hits")) {
                JsonNode src = hit.path("_source");
                String tieude = src.path("tieude").asText("");
                if (!tieude.isBlank()) {
                    goiy.add(tieude);
                }
                for (JsonNode kn : src.path("danhsachkynang")) {
                    String tenkn = kn.asText("");
                    if (!tenkn.isBlank() && bodau(tenkn).contains(tukhoachuan)) {
                        goiy.add(tenkn);
                    }
                }
                if (goiy.size() >= 8) {
                    break;
                }
            }
            return new ArrayList<>(goiy).subList(0, Math.min(goiy.size(), 8));
        } catch (Exception ex) {
            return List.of();
        }
    }

    public List<vieclamchitiet> timvieclamtuongtu(Long mavieclam, Long manguoidung) {
        List<vieclamchitiet> danhsach = new ArrayList<>();
        Set<Long> dathem = new LinkedHashSet<>();
        dathem.add(mavieclam);

        try {
            dambaotontaichimuc();
            Map<String, Object> mlt = new LinkedHashMap<>();
            mlt.put("fields", List.of("tieude", "danhsachkynang", "mota"));
            mlt.put("like", List.of(Map.of("_index", tenchimuc, "_id", String.valueOf(mavieclam))));
            mlt.put("min_term_freq", 1);
            mlt.put("min_doc_freq", 1);
            mlt.put("max_query_terms", 15);
            mlt.put("minimum_should_match", "1");

            Map<String, Object> truyvan = new LinkedHashMap<>();
            truyvan.put("size", 6);
            truyvan.put("query", Map.of("bool", Map.of(
                    "must", List.of(Map.of("more_like_this", mlt)),
                    "filter", List.of(Map.of("term", Map.of("trangthai", "dangtuyen"))),
                    "must_not", List.of(Map.of("term", Map.of("mavieclam", mavieclam))))));

            String phanhoichuoi = maykhaches.post()
                    .uri("/" + tenchimuc + "/_search")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(bocuyenjson.writeValueAsString(truyvan))
                    .retrieve()
                    .body(String.class);

            JsonNode goc = bocuyenjson.readTree(phanhoichuoi);
            for (JsonNode hit : goc.path("hits").path("hits")) {
                vieclamchitiet item = docvieclamtunode(hit, manguoidung);
                if (item != null
                        && "dangtuyen".equals(item.laytrangthai())
                        && dathem.add(item.laymavieclam())) {
                    danhsach.add(item);
                    if (danhsach.size() >= 4) {
                        return danhsach;
                    }
                }
            }
        } catch (Exception ex) {
            nhatky.warn("Loi truy van more_like_this: {}", ex.getMessage());
        }

        List<vieclam> tatca = vieclamkho.timtheotrangthai("dangtuyen");
        for (vieclam vl : tatca) {
            if (dathem.add(vl.laymavieclam())) {
                danhsach.add(hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung));
                if (danhsach.size() >= 4) {
                    break;
                }
            }
        }
        return danhsach;
    }

    private vieclamchitiet docvieclamtunode(JsonNode hit, Long manguoidung) {
        try {
            JsonNode src = hit.path("_source");
            Long mavieclam = src.path("mavieclam").asLong();
            vieclam vl = vieclamkho.findById(mavieclam).orElse(null);
            vieclamchitiet dto;
            if (vl != null) {
                dto = hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung);
            } else {
                dto = bocuyenjson.treeToValue(src, vieclamchitiet.class);
            }
            JsonNode hl = hit.path("highlight");
            if (hl.has("tieude") && hl.get("tieude").size() > 0) {
                dto.dattieudehighlight(hl.get("tieude").get(0).asText());
            }
            if (hl.has("mota") && hl.get("mota").size() > 0) {
                dto.datmotahighlight(hl.get("mota").get(0).asText());
            }
            return dto;
        } catch (Exception ex) {
            return null;
        }
    }

    private Map<String, Object> taobohopfacet(String tentruong, List<Object> locngoai) {
        Map<String, Object> bohop = new LinkedHashMap<>();
        if (locngoai.isEmpty()) {
            bohop.put("terms", Map.of("field", tentruong, "size", 20));
            return bohop;
        }
        bohop.put("filter", Map.of("bool", Map.of("filter", locngoai)));
        bohop.put("aggs", Map.of("muc", Map.of("terms", Map.of("field", tentruong, "size", 20))));
        return bohop;
    }

    @SafeVarargs
    private final List<Object> gheploc(List<Object>... cacnhom) {
        List<Object> kq = new ArrayList<>();
        for (List<Object> nhom : cacnhom) {
            if (nhom != null && !nhom.isEmpty()) {
                kq.addAll(nhom);
            }
        }
        return kq;
    }

    private List<mucfacet> docfacet(JsonNode nodeagg) {
        JsonNode muc = nodeagg.has("muc") ? nodeagg.path("muc") : nodeagg;
        List<mucfacet> kq = new ArrayList<>();
        for (JsonNode bucket : muc.path("buckets")) {
            kq.add(new mucfacet(bucket.path("key").asText(), bucket.path("doc_count").asLong(0)));
        }
        return kq;
    }

    private ketquatimkiem timkiemduphongcsdl(
            String tukhoa,
            List<String> diadiem,
            List<String> capbac,
            List<String> khoangluong,
            List<String> hinhthuclamviec,
            String kynang,
            String sapxep,
            int trang,
            int kichco,
            Long manguoidung) {
        List<vieclam> tatca = vieclamkho.timtheotrangthai("dangtuyen");
        List<vieclamchitiet> danhsachgoc = new ArrayList<>();
        String tukhoachuan = tukhoa != null && !tukhoa.isBlank() ? bodau(tukhoa.trim()) : null;
        String kynangchuan = kynang != null && !kynang.isBlank() ? kynang.trim().toLowerCase() : null;

        for (vieclam vl : tatca) {
            vieclamchitiet dto = hotrovieclamdichvu.chuyendoichitiet(vl, manguoidung);
            if (tukhoachuan != null) {
                String ghep = bodau(dto.laytieude() + " " + dto.laymota() + " " + dto.laytencongty() + " " + String.join(" ", dto.laydanhsachkynang()));
                if (!ghep.contains(tukhoachuan)) {
                    continue;
                }
            }
            if (kynangchuan != null) {
                boolean khopkn = dto.laydanhsachkynang().stream().anyMatch(kn -> kn.toLowerCase().equals(kynangchuan));
                if (!khopkn) {
                    continue;
                }
            }
            danhsachgoc.add(dto);
        }

        Map<String, Long> demdiadiem = new LinkedHashMap<>();
        Map<String, Long> demcapbac = new LinkedHashMap<>();
        Map<String, Long> demluong = new LinkedHashMap<>();
        Map<String, Long> demhinhthuc = new LinkedHashMap<>();
        List<vieclamchitiet> danhsach = new ArrayList<>();

        for (vieclamchitiet dto : danhsachgoc) {
            boolean khopdiadiem = diadiem == null || diadiem.isEmpty() || diadiem.contains(dto.laydiadiem());
            boolean khopcapbac = capbac == null || capbac.isEmpty() || capbac.contains(dto.laycapbac());
            boolean khopluong = khoangluong == null || khoangluong.isEmpty() || khoangluong.contains(dto.laykhoangluong());
            boolean khophinhthuc = hinhthuclamviec == null || hinhthuclamviec.isEmpty() || hinhthuclamviec.contains(dto.layhinhthuclamviec());

            if (khopcapbac && khopluong && khophinhthuc) {
                demdiadiem.merge(dto.laydiadiem(), 1L, Long::sum);
            }
            if (khopdiadiem && khopluong && khophinhthuc) {
                demcapbac.merge(dto.laycapbac(), 1L, Long::sum);
            }
            if (khopdiadiem && khopcapbac && khophinhthuc) {
                demluong.merge(dto.laykhoangluong(), 1L, Long::sum);
            }
            if (khopdiadiem && khopcapbac && khopluong) {
                demhinhthuc.merge(dto.layhinhthuclamviec(), 1L, Long::sum);
            }

            if (khopdiadiem && khopcapbac && khopluong && khophinhthuc) {
                danhsach.add(dto);
            }
        }

        if ("luongcaonhat".equals(sapxep)) {
            danhsach.sort(Comparator.comparing(vieclamchitiet::layluongtoida, Comparator.nullsLast(Comparator.reverseOrder())));
        } else {
            danhsach.sort(Comparator.comparing(vieclamchitiet::layngaytao, Comparator.nullsLast(Comparator.reverseOrder())));
        }

        ketquatimkiem kq = new ketquatimkiem();
        kq.dattongso(danhsach.size());
        kq.dattrang(trang);
        kq.datkichco(kichco);
        int batdau = Math.min(trang * kichco, danhsach.size());
        int ketthuc = Math.min(batdau + kichco, danhsach.size());
        kq.datdanhsachvieclam(danhsach.subList(batdau, ketthuc));
        kq.datbophandiadiem(chuyenmapfacet(demdiadiem));
        kq.datbophancapbac(chuyenmapfacet(demcapbac));
        kq.datbophankhoangluong(chuyenmapfacet(demluong));
        kq.datbophanhinhthuclamviec(chuyenmapfacet(demhinhthuc));
        return kq;
    }

    private List<mucfacet> chuyenmapfacet(Map<String, Long> dem) {
        List<mucfacet> ds = new ArrayList<>();
        dem.entrySet().stream()
                .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
                .forEach(e -> ds.add(new mucfacet(e.getKey(), e.getValue())));
        return ds;
    }

    private String bodau(String chuoi) {
        if (chuoi == null) {
            return "";
        }
        String chuanhoa = Normalizer.normalize(chuoi, Normalizer.Form.NFD);
        return chuanhoa.replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd')
                .replace('Đ', 'D')
                .toLowerCase();
    }
}
