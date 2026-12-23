package dt11.tuyendung.mohinh;

import java.time.LocalDateTime;
import java.util.Map;

public class loichuan {
    private int trangthai;
    private String thongbao;
    private Map<String, String> loichitiet;
    private LocalDateTime thoigian;

    public loichuan() {}

    public loichuan(int trangthai, String thongbao, Map<String, String> loichitiet) {
        this.trangthai = trangthai;
        this.thongbao = thongbao;
        this.loichitiet = loichitiet;
        this.thoigian = LocalDateTime.now();
    }

    public int laytrangthai() { return trangthai; }
    public String laythongbao() { return thongbao; }
    public Map<String, String> layloichitiet() { return loichitiet; }
    public LocalDateTime laythoigian() { return thoigian; }
}
