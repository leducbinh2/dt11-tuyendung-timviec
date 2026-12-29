package dt11.tuyendung.cauhinh;

import org.springframework.http.HttpStatus;

public class ngoailehethong extends RuntimeException {
    private final HttpStatus matrangthai;

    public ngoailehethong(HttpStatus matrangthai, String thongbao) {
        super(thongbao);
        this.matrangthai = matrangthai;
    }

    public HttpStatus laymatrangthai() {
        return matrangthai;
    }
}
