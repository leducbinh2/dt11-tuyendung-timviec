package dt11.tuyendung.cauhinh;

import dt11.tuyendung.mohinh.loichuan;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class xulyngoaile {

    @ExceptionHandler(ngoailehethong.class)
    public ResponseEntity<loichuan> xulyngoailehethong(ngoailehethong ex) {
        return ResponseEntity.status(ex.laymatrangthai())
                .body(new loichuan(ex.laymatrangthai().value(), ex.getMessage(), null));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<loichuan> xulykiemtradulieu(MethodArgumentNotValidException ex) {
        Map<String, String> chitiet = new LinkedHashMap<>();
        for (FieldError loi : ex.getBindingResult().getFieldErrors()) {
            chitiet.put(loi.getField(), loi.getDefaultMessage());
        }
        return ResponseEntity.badRequest()
                .body(new loichuan(400, "Du lieu gui len khong hop le", chitiet));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<loichuan> xulyrangbuoccsdl(DataIntegrityViolationException ex) {
        String thongdiep = ex.getMostSpecificCause() != null ? ex.getMostSpecificCause().getMessage() : ex.getMessage();
        String thongbaothanthien = "Vi pham rang buoc du lieu he thong";
        if (thongdiep != null && thongdiep.contains("rbduynhatdonungtuyen")) {
            thongbaothanthien = "Ban da ung tuyen vao cong viec nay truoc do";
        } else if (thongdiep != null && thongdiep.contains("rbluonghople")) {
            thongbaothanthien = "Muc luong toi thieu khong duoc lon hon muc luong toi da";
        } else if (thongdiep != null && thongdiep.contains("email")) {
            thongbaothanthien = "Email da ton tai trong he thong";
        }
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(new loichuan(409, thongbaothanthien, null));
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<loichuan> xulytuchoitruycap(AccessDeniedException ex) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(new loichuan(403, "Ban khong co quyen thuc hien thao tac nay", null));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<loichuan> xulyloichung(Exception ex) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(new loichuan(500, "Loi he thong: " + ex.getMessage(), null));
    }
}
