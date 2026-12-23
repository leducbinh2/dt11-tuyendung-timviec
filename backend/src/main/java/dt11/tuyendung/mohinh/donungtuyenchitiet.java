package dt11.tuyendung.mohinh;

import dt11.tuyendung.thucthe.lichphongvan;
import dt11.tuyendung.thucthe.lichsutrangthai;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class donungtuyenchitiet {
    private Long madonungtuyen;
    private Long mavieclam;
    private String tieudevieclam;
    private String tencongty;
    private String diadiem;
    private Long manguoidung;
    private String tenungvien;
    private String emailungvien;
    private String sodienthoaiungvien;
    private Long mahosocv;
    private String tieudecv;
    private String duongdancv;
    private String thugioithieu;
    private String trangthai;
    private String ghichunhatuyendung;
    private LocalDateTime ngaytao;
    private LocalDateTime ngaycapnhat;
    private List<lichsutrangthai> lichsu = new ArrayList<>();
    private List<lichphongvan> danhsachphongvan = new ArrayList<>();

    public Long laymadonungtuyen() { return madonungtuyen; }
    public void datmadonungtuyen(Long madonungtuyen) { this.madonungtuyen = madonungtuyen; }
    public Long laymavieclam() { return mavieclam; }
    public void datmavieclam(Long mavieclam) { this.mavieclam = mavieclam; }
    public String laytieudevieclam() { return tieudevieclam; }
    public void dattieudevieclam(String tieudevieclam) { this.tieudevieclam = tieudevieclam; }
    public String laytencongty() { return tencongty; }
    public void dattencongty(String tencongty) { this.tencongty = tencongty; }
    public String laydiadiem() { return diadiem; }
    public void datdiadiem(String diadiem) { this.diadiem = diadiem; }
    public Long laymanguoidung() { return manguoidung; }
    public void datmanguoidung(Long manguoidung) { this.manguoidung = manguoidung; }
    public String laytenungvien() { return tenungvien; }
    public void dattenungvien(String tenungvien) { this.tenungvien = tenungvien; }
    public String layemailungvien() { return emailungvien; }
    public void datemailungvien(String emailungvien) { this.emailungvien = emailungvien; }
    public String laysodienthoaiungvien() { return sodienthoaiungvien; }
    public void datsodienthoaiungvien(String sodienthoaiungvien) { this.sodienthoaiungvien = sodienthoaiungvien; }
    public Long laymahosocv() { return mahosocv; }
    public void datmahosocv(Long mahosocv) { this.mahosocv = mahosocv; }
    public String laytieudecv() { return tieudecv; }
    public void dattieudecv(String tieudecv) { this.tieudecv = tieudecv; }
    public String layduongdancv() { return duongdancv; }
    public void datduongdancv(String duongdancv) { this.duongdancv = duongdancv; }
    public String laythugioithieu() { return thugioithieu; }
    public void datthugioithieu(String thugioithieu) { this.thugioithieu = thugioithieu; }
    public String laytrangthai() { return trangthai; }
    public void dattrangthai(String trangthai) { this.trangthai = trangthai; }
    public String layghichunhatuyendung() { return ghichunhatuyendung; }
    public void datghichunhatuyendung(String ghichunhatuyendung) { this.ghichunhatuyendung = ghichunhatuyendung; }
    public LocalDateTime layngaytao() { return ngaytao; }
    public void datngaytao(LocalDateTime ngaytao) { this.ngaytao = ngaytao; }
    public LocalDateTime layngaycapnhat() { return ngaycapnhat; }
    public void datngaycapnhat(LocalDateTime ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
    public List<lichsutrangthai> laylichsu() { return lichsu; }
    public void datlichsu(List<lichsutrangthai> lichsu) { this.lichsu = lichsu; }
    public List<lichphongvan> laydanhsachphongvan() { return danhsachphongvan; }
    public void datdanhsachphongvan(List<lichphongvan> danhsachphongvan) { this.danhsachphongvan = danhsachphongvan; }
}
