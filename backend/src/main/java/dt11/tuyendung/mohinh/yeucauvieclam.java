package dt11.tuyendung.mohinh;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import java.time.LocalDate;
import java.util.List;

public class yeucauvieclam {
    @NotBlank(message = "Tieu de khong duoc de trong")
    private String tieude;

    @NotBlank(message = "Mo ta khong duoc de trong")
    private String mota;

    private String yeucau;
    private String quyenloi;

    @Min(value = 0, message = "Luong toi thieu khong am")
    private Long luongtoithieu = 0L;

    @Min(value = 0, message = "Luong toi da khong am")
    private Long luongtoida = 0L;

    @NotBlank(message = "Dia diem khong duoc de trong")
    private String diadiem;

    @NotBlank(message = "Cap bac khong duoc de trong")
    private String capbac;

    @NotBlank(message = "Hinh thuc lam viec khong duoc de trong")
    private String hinhthuclamviec;

    private Integer soluongtuyen = 1;
    private LocalDate hannop;
    private List<Long> danhsachmakynang;

    public String laytieude() { return tieude; }
    public String laymota() { return mota; }
    public String layyeucau() { return yeucau; }
    public String layquyenloi() { return quyenloi; }
    public Long layluongtoithieu() { return luongtoithieu; }
    public Long layluongtoida() { return luongtoida; }
    public String laydiadiem() { return diadiem; }
    public String laycapbac() { return capbac; }
    public String layhinhthuclamviec() { return hinhthuclamviec; }
    public Integer laysoluongtuyen() { return soluongtuyen; }
    public LocalDate layhannop() { return hannop; }
    public List<Long> laydanhsachmakynang() { return danhsachmakynang; }
}
