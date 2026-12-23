package dt11.tuyendung.dichvu;

import dt11.tuyendung.kho.congtykho;
import dt11.tuyendung.kho.kynangkho;
import dt11.tuyendung.kho.viecdaluukho;
import dt11.tuyendung.mohinh.vieclamchitiet;
import dt11.tuyendung.thucthe.congty;
import dt11.tuyendung.thucthe.kynang;
import dt11.tuyendung.thucthe.vieclam;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class hotrovieclamdichvu {
    private final congtykho congtykho;
    private final kynangkho kynangkho;
    private final viecdaluukho viecdaluukho;

    public hotrovieclamdichvu(congtykho congtykho, kynangkho kynangkho, viecdaluukho viecdaluukho) {
        this.congtykho = congtykho;
        this.kynangkho = kynangkho;
        this.viecdaluukho = viecdaluukho;
    }

    public String tinhkhoangluong(Long luongtoithieu, Long luongtoida) {
        long muc = (luongtoida != null && luongtoida > 0) ? luongtoida : (luongtoithieu != null ? luongtoithieu : 0L);
        if (muc <= 0) {
            return "thoathuan";
        }
        if (muc < 15000000L) {
            return "duoi15";
        }
        if (muc <= 25000000L) {
            return "15den25";
        }
        if (muc <= 40000000L) {
            return "25den40";
        }
        return "tren40";
    }

    public vieclamchitiet chuyendoichitiet(vieclam vl, Long manguoidung) {
        vieclamchitiet dto = new vieclamchitiet();
        dto.datmavieclam(vl.laymavieclam());
        dto.datmacongty(vl.laymacongty());
        dto.datmanguoidang(vl.laymanguoidang());
        dto.dattieude(vl.laytieude());
        dto.datmota(vl.laymota());
        dto.datyeucau(vl.layyeucau());
        dto.datquyenloi(vl.layquyenloi());
        dto.datluongtoithieu(vl.layluongtoithieu());
        dto.datluongtoida(vl.layluongtoida());
        dto.datkhoangluong(tinhkhoangluong(vl.layluongtoithieu(), vl.layluongtoida()));
        dto.datdiadiem(vl.laydiadiem());
        dto.datcapbac(vl.laycapbac());
        dto.dathinhthuclamviec(vl.layhinhthuclamviec());
        dto.datsoluongtuyen(vl.laysoluongtuyen());
        dto.dathannop(vl.layhannop());
        dto.dattrangthai(vl.laytrangthai());
        dto.datngaytao(vl.layngaytao());

        congty ct = congtykho.findById(vl.laymacongty()).orElse(null);
        if (ct != null) {
            dto.dattencongty(ct.laytencongty());
            dto.datlogo(ct.laylogo());
            dto.datdiachicongty(ct.laydiachi());
        }

        List<kynang> dskynang = kynangkho.laytheomavieclam(vl.laymavieclam());
        List<String> danhsachtenkynang = new ArrayList<>();
        List<Long> danhsachmakynang = new ArrayList<>();
        for (kynang kn : dskynang) {
            danhsachtenkynang.add(kn.laytenkynang());
            danhsachmakynang.add(kn.laymakynang());
        }
        dto.datdanhsachkynang(danhsachtenkynang);
        dto.datdanhsachmakynang(danhsachmakynang);

        if (manguoidung != null) {
            dto.datdaluu(viecdaluukho.kiemtratontai(manguoidung, vl.laymavieclam()));
        }
        return dto;
    }
}
