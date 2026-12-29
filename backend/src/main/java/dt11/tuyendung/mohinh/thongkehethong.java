package dt11.tuyendung.mohinh;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class thongkehethong {
    private Map<String, Long> tongquan;
    private List<Map<String, Object>> topkynang = new ArrayList<>();
    private List<Map<String, Object>> dontheongay = new ArrayList<>();
    private List<Map<String, Object>> chuyendoiphongvan = new ArrayList<>();

    public Map<String, Long> laytongquan() { return tongquan; }
    public void dattongquan(Map<String, Long> tongquan) { this.tongquan = tongquan; }
    public List<Map<String, Object>> laytopkynang() { return topkynang; }
    public void dattopkynang(List<Map<String, Object>> topkynang) { this.topkynang = topkynang; }
    public List<Map<String, Object>> laydontheongay() { return dontheongay; }
    public void datdontheongay(List<Map<String, Object>> dontheongay) { this.dontheongay = dontheongay; }
    public List<Map<String, Object>> laychuyendoiphongvan() { return chuyendoiphongvan; }
    public void datchuyendoiphongvan(List<Map<String, Object>> chuyendoiphongvan) { this.chuyendoiphongvan = chuyendoiphongvan; }
}
