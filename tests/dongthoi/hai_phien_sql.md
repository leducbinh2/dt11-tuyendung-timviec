# Kịch bản Minh chứng Lỗi Đồng thời & Khắc phục bằng 2 Phiên SQL Song Song (PostgreSQL)

Tài liệu này dùng để tái hiện và trình diễn trực tiếp khi bảo vệ đồ án **DT11*** bằng 2 cửa sổ `psql` chạy song song trên container `dt11postgres`.

---

## Tình huống nghiệp vụ: Chốt ứng viên trúng tuyển vượt chỉ tiêu (`soluongtuyen = 1`)

Giả sử tin tuyển dụng `#26` của FPT Software (`manguoidang = 2`) có **`soluongtuyen = 1`**, hiện có 2 đơn ở trạng thái `'phongvan'` là **đơn A** và **đơn B** của hai ứng viên khác nhau. Hai nhân sự (2 phiên giao dịch đồng thời) cùng mở hồ sơ và bấm **Chốt trúng tuyển** gần như cùng một thời điểm.

### Bước 0: Chuẩn bị dữ liệu test sạch trong `psql` (chạy trên Phiên 1)

```sql
INSERT INTO vieclam (mavieclam, macongty, manguoidang, tieude, mota, luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec, soluongtuyen, trangthai)
VALUES (999, 1, 2, 'Vị trí Test Đồng thời (Chỉ tiêu 1)', 'Mô tả test đồng thời', 20000000, 30000000, 'Hà Nội', 'middle', 'toanthoigian', 1, 'dangtuyen')
ON CONFLICT (mavieclam) DO UPDATE SET soluongtuyen = 1, trangthai = 'dangtuyen';

DELETE FROM donungtuyen WHERE mavieclam = 999;

INSERT INTO donungtuyen (madonungtuyen, mavieclam, manguoidung, mahosocv, tieudecv, duongdancv, trangthai)
VALUES
  (9991, 999, 4, 1, 'CV Demo 1', 'https://storage.jobportal.vn/cv/demo1.pdf', 'phongvan'),
  (9992, 999, 8, 3, 'CV Demo 2', 'https://storage.jobportal.vn/cv/demo2.pdf', 'phongvan');
```

---

## Phần A: Tái hiện lỗi *Lost Update / Write Skew* khi KHÔNG có khóa dòng (`FOR UPDATE`)

Mức cô lập mặc định của PostgreSQL là `READ COMMITTED`. Nếu ứng dụng chỉ dùng `SELECT COUNT(*)` thông thường rồi `UPDATE`:

| Thời điểm | Phiên SQL 1 (HR 1 duyệt đơn `#9991`) | Phiên SQL 2 (HR 2 duyệt đơn `#9992`) |
| :-: | :--- | :--- |
| `T1` | `BEGIN;`<br>`SELECT COUNT(*) FROM donungtuyen WHERE mavieclam = 999 AND trangthai = 'trungtuyen';`<br>*(Trả về `0 < 1` → hợp lệ)* | |
| `T2` | | `BEGIN;`<br>`SELECT COUNT(*) FROM donungtuyen WHERE mavieclam = 999 AND trangthai = 'trungtuyen';`<br>*(Trả về `0 < 1` vì Phiên 1 chưa commit → vẫn thấy hợp lệ!)* |
| `T3` | `UPDATE donungtuyen SET trangthai = 'trungtuyen' WHERE madonungtuyen = 9991;`<br>`COMMIT;` | |
| `T4` | | `UPDATE donungtuyen SET trangthai = 'trungtuyen' WHERE madonungtuyen = 9992;`<br>`COMMIT;` |
| **Hậu quả** | Kiểm tra: `SELECT COUNT(*) FROM donungtuyen WHERE mavieclam = 999 AND trangthai = 'trungtuyen';` | **Kết quả = `2` (VƯỢT CHỈ TIÊU `soluongtuyen = 1`!)** |

---

## Phần B: Khắc phục triệt để bằng Stored Procedure `sp_capnhattrangthaidon` (`SELECT ... FOR UPDATE`)

Reset lại 2 đơn `#9991`, `#9992` về `'phongvan'` và tin `#999` về `'dangtuyen'`, sau đó thực thi qua thủ tục đã cài trong `V7__thutuc_giaodich_loi.sql`:

| Thời điểm | Phiên SQL 1 (HR 1) | Phiên SQL 2 (HR 2) |
| :-: | :--- | :--- |
| `T1` | `BEGIN;`<br>`CALL sp_capnhattrangthaidon(9991, 2, 'trungtuyen', 'Dat vong cuoi');`<br>*(Khóa dòng `donungtuyen #9991` và `vieclam #999` bằng `FOR UPDATE`; chưa commit)* | |
| `T2` | | `BEGIN;`<br>`CALL sp_capnhattrangthaidon(9992, 2, 'trungtuyen', 'Dat vong cuoi');`<br>*(Bị **CHỜ / BLOCKED** tại dòng `SELECT ... FROM vieclam WHERE mavieclam = 999 FOR UPDATE`)* |
| `T3` | `COMMIT;`<br>*(Thành công: đơn `#9991` thành `'trungtuyen'`, tin `#999` tự động đóng `'dadong'` và ghi `sukienoutbox`)* | *(Ngay khi Phiên 1 `COMMIT`, Phiên 2 được mở khóa, đọc lại `COUNT(*) = 1 >= 1`)*<br>**Lỗi ngay lập tức:** `ERROR: VUOT_CHI_TIEU: Vi tri "..." da tuyen du chi tieu (1/1 nguoi)` |
| `T4` | | `ROLLBACK;` |
| **Kết quả** | `SELECT COUNT(*) FROM donungtuyen WHERE mavieclam = 999 AND trangthai = 'trungtuyen';` | **Luôn bằng `1`** (không bao giờ vượt `soluongtuyen`) |

---

## Phần C: Dọn dẹp dữ liệu demo sau khi trình diễn

```sql
DELETE FROM donungtuyen WHERE mavieclam = 999;
DELETE FROM sukienoutbox WHERE loaidoituong = 'vieclam' AND madoituong = 999;
DELETE FROM vieclam WHERE mavieclam = 999;
```
