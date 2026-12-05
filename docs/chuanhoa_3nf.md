# Thiết kế Lược đồ ERD & Chứng minh Chuẩn hóa 3NF — Đề tài DT11*

- **Học phần:** Đồ án Cơ sở dữ liệu (Mốc M2 — Tuần 3–5)
- **Phụ trách chính:** Lê Đức Bình *(Nhóm trưởng)*
- **Biểu đồ ERD đi kèm:** [erd.mmd](./erd.mmd) (Mermaid) và [erd.dbml](./erd.dbml) (DBML chuẩn `dbdiagram.io`)

---

## 1. Tổng hợp 17 Thực thể & Phân loại Quan hệ

Mô hình dữ liệu của hệ thống `DT11Jobs` gồm **17 bảng** (vượt ngưỡng tối thiểu ≥ 10 thực thể ERD và ≥ 12 bảng vật lý), bao phủ đầy đủ mọi dạng quan hệ theo yêu cầu:

| STT | Tên bảng | Loại thực thể / vai trò | Khóa chính (PK) | Quan hệ tiêu biểu |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `vaitro` | Danh mục phân quyền | `mavaitro` | `1–n` với `nguoidung` |
| 2 | `nguoidung` | Thực thể trung tâm tài khoản | `manguoidung` | `1–1` với `hosoungvien`; `1–n` với `congty`, `hosocv`, `donungtuyen`, `thongbao` |
| 3 | `hosoungvien` | Hồ sơ mở rộng ứng viên | `manguoidung` (PK, FK) | **`1–1`** với `nguoidung` (`ON DELETE CASCADE`) |
| 4 | `maxacthucmatkhau` | **Thực thể yếu** OTP khôi phục mật khẩu | `mamaxacthuc` | `1–n` phụ thuộc vòng đời `nguoidung` (`ON DELETE CASCADE`) |
| 5 | `congty` | Hồ sơ doanh nghiệp tuyển dụng | `macongty` | `n–1` tới `nguoidung`; `1–n` tới `vieclam` |
| 6 | `danhmucnganh` | **Thực thể phân cấp** (cây 3 cấp) | `madanhmuc` | **Đệ quy tự tham chiếu** `madanhmuccha -> madanhmuc`; `1–n` tới `vieclam` |
| 7 | `vieclam` | Tin tuyển dụng | `mavieclam` | `n–1` tới `congty`, `nguoidung`, `danhmucnganh` |
| 8 | `kynang` | Từ điển kỹ năng | `makynang` | **`n–n`** với `vieclam` qua `vieclamkynang` |
| 9 | `vieclamkynang` | Bảng nối `n–n` tin & kỹ năng | `(mavieclam, makynang)` | Kết nối `vieclam` và `kynang` (`ON DELETE CASCADE`) |
| 10 | `hosocv` | Hồ sơ CV ứng viên | `mahosocv` | `n–1` tới `nguoidung`; `1–n` tới `donungtuyen` (`ON DELETE SET NULL`) |
| 11 | `donungtuyen` | Giao dịch nộp hồ sơ ứng tuyển | `madonungtuyen` | `n–1` tới `vieclam`, `nguoidung`, `hosocv`; `UNIQUE (mavieclam, manguoidung)` |
| 12 | `lichsutrangthai` | **Thực thể yếu** vết trạng thái đơn | `malichsu` | `1–n` phụ thuộc `donungtuyen` (`ON DELETE CASCADE`) |
| 13 | `lichphongvan` | **Thực thể yếu** lịch phỏng vấn | `malichphongvan` | `1–n` phụ thuộc `donungtuyen` (`ON DELETE CASCADE`) |
| 14 | `viecdaluu` | Bảng nối `n–n` lưu tin yêu thích | `(manguoidung, mavieclam)` | Kết nối **`n–n`** giữa `nguoidung` và `vieclam` |
| 15 | `thongbao` | Thông báo người dùng | `mathongbao` | `n–1` tới `nguoidung` (`ON DELETE CASCADE`) |
| 16 | `sukienoutbox` | Transactional Outbox đồng bộ ES | `masukien` | Ghi đồng bộ ACID trong cùng transaction với `vieclam` |
| 17 | `nhatkykiemtoan` | Nhật ký kiểm toán `JSONB` | `manhatky` | Lưu lịch sử `INSERT`/`UPDATE`/`DELETE` qua Trigger |

---

## 2. Chứng minh Chuẩn hóa Lược đồ (1NF → 2NF → 3NF)

Dưới đây là chứng minh chi tiết qua tập phụ thuộc hàm (FDs) cho **5 bảng cốt lõi** (`nguoidung`, `vieclam`, `donungtuyen`, `hosocv`, `lichphongvan`). Các bảng còn lại (`vaitro`, `hosoungvien`, `congty`, `danhmucnganh`, `kynang`, `vieclamkynang`, `lichsutrangthai`, `viecdaluu`, `thongbao`, `maxacthucmatkhau`, `sukienoutbox`, `nhatkykiemtoan`) cũng tuân thủ cùng nguyên lý và đều đạt **3NF**.

### 2.1. Bảng `nguoidung`
- **Tập thuộc tính:** `R = {manguoidung, hovaten, email, matkhau, sodienthoai, mavaitro, trangthai, ngaytao, ngaycapnhat}`
- **Khóa ứng viên:** `K1 = {manguoidung}`, `K2 = {email}` (`UNIQUE`). Khóa chính: `manguoidung`.
- **Phụ thuộc hàm (FDs):**
  - `manguoidung → hovaten, email, matkhau, sodienthoai, mavaitro, trangthai, ngaytao, ngaycapnhat`
  - `email → manguoidung, hovaten, matkhau, sodienthoai, mavaitro, trangthai, ngaytao, ngaycapnhat`
  - *(Lưu ý: `tenvaitro` và `mota` của vai trò đã được tách sang bảng `vaitro`, nên `mavaitro → tenvaitro` không nằm trong `nguoidung`.)*
- **Chứng minh:**
  - **1NF:** Mọi thuộc tính đều nguyên tố (không đa trị, không lồng nhóm).
  - **2NF:** Khóa chính chỉ gồm 1 thuộc tính (`manguoidung`), nên không tồn tại phụ thuộc bộ phận.
  - **3NF:** Không có thuộc tính không khóa nào xác định hàm một thuộc tính không khóa khác (không có phụ thuộc bắc cầu `manguoidung → X → Y`). → **Đạt 3NF.**

### 2.2. Bảng `vieclam`
- **Tập thuộc tính:** `R = {mavieclam, macongty, manguoidang, madanhmuc, tieude, mota, yeucau, quyenloi, luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec, soluongtuyen, hannop, trangthai, ngaytao, ngaycapnhat}`
- **Khóa chính:** `mavieclam`.
- **Phụ thuộc hàm:**
  - `mavieclam → macongty, manguoidang, madanhmuc, tieude, mota, yeucau, quyenloi, luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec, soluongtuyen, hannop, trangthai, ngaytao, ngaycapnhat`
  - *(Tên/địa chỉ/logo công ty thuộc `congty`, danh sách kỹ năng đa trị đã tách qua `vieclamkynang` + `kynang`, tên danh mục ngành thuộc `danhmucnganh`.)*
- **Chứng minh:**
  - **1NF:** Nhóm kỹ năng nhiều giá trị đã được tách thành quan hệ `n–n` (`vieclamkynang`), mọi cột trong `vieclam` đều đơn trị.
  - **2NF:** Khóa chính đơn `mavieclam` → không có phụ thuộc bộ phận.
  - **3NF:** Không tồn tại phụ thuộc bắc cầu giữa các thuộc tính không khóa (chẳng hạn `macongty` chỉ là khóa ngoại, không kéo theo `tencongty` hay `masothue` trong `vieclam`). → **Đạt 3NF.**

### 2.3. Bảng `donungtuyen` (bao gồm phần phân tích ngoại lệ snapshot CV)
- **Tập thuộc tính:** `R = {madonungtuyen, mavieclam, manguoidung, mahosocv, tieudecv, duongdancv, thugioithieu, trangthai, ghichunhatuyendung, ngaytao, ngaycapnhat}`
- **Khóa ứng viên:** `K1 = {madonungtuyen}`, `K2 = {mavieclam, manguoidung}` (`UNIQUE rbduynhatdonungtuyen`).
- **Phụ thuộc hàm:**
  - `madonungtuyen → mavieclam, manguoidung, mahosocv, tieudecv, duongdancv, thugioithieu, trangthai, ghichunhatuyendung, ngaytao, ngaycapnhat`
  - `{mavieclam, manguoidung} → madonungtuyen, ...`
  - *(Lịch sử các lần chuyển trạng thái không nhồi vào `donungtuyen` mà tách thành bảng thực thể yếu `lichsutrangthai`; lịch phỏng vấn tách sang `lichphongvan`.)*
- **Chứng minh:**
  - **1NF & 2NF:** Mọi thuộc tính nguyên tố; mọi thuộc tính không khóa phụ thuộc đầy đủ vào khóa chính `madonungtuyen` cũng như siêu khóa `{mavieclam, manguoidung}` (không có thuộc tính nào chỉ phụ thuộc riêng `mavieclam` hay riêng `manguoidung`).
  - **3NF:** Về mặt cấu trúc quan hệ, `tieudecv` và `duongdancv` trên `donungtuyen` là **bản chụp tại thời điểm nộp (`t_0`)** chứ không phụ thuộc hàm vào `mahosocv` ở thời điểm hiện tại (`t_1`), vì `hosocv` có thể bị sửa hoặc xóa (`mahosocv` thành `NULL`). Do đó lược đồ vừa đạt **3NF** vừa bảo đảm bất biến lịch sử nghiệp vụ (chi tiết tại Mục 3).

### 2.4. Bảng `hosocv`
- **Tập thuộc tính:** `R = {mahosocv, manguoidung, tieudecv, duongdancv, tomtat, kynangcanhan, kinhnghiem, macdinh, ngaytao}`
- **Khóa chính:** `mahosocv`.
- **Phụ thuộc hàm:** `mahosocv → manguoidung, tieudecv, duongdancv, tomtat, kynangcanhan, kinhnghiem, macdinh, ngaytao`.
- **Chứng minh:** Thuộc tính đơn trị (1NF), khóa chính 1 cột (2NF), không chứa thông tin của ứng viên như `hovaten`/`email` vốn phụ thuộc vào `manguoidung` (3NF). → **Đạt 3NF.**

### 2.5. Bảng `lichphongvan`
- **Tập thuộc tính:** `R = {malichphongvan, madonungtuyen, thoigian, diadiem, hinhthuc, duongdanphonghop, ghichu, trangthai, ngaytao}`
- **Khóa chính:** `malichphongvan`.
- **Phụ thuộc hàm:** `malichphongvan → madonungtuyen, thoigian, diadiem, hinhthuc, duongdanphonghop, ghichu, trangthai, ngaytao`.
- **Chứng minh:** Không kéo thông tin của `vieclam` hay `nguoidung` vào bảng (đều truy xuất qua `madonungtuyen`). Không có phụ thuộc bộ phận hay bắc cầu. → **Đạt 3NF.**

---

## 3. Quyết định Phi chuẩn hóa Có kiểm soát & Cách giữ nhất quán

### 3.1. Trường hợp áp dụng: Snapshot CV (`tieudecv`, `duongdancv`) trong `donungtuyen`
- **Mô tả:** Bảng `donungtuyen` vừa có khóa ngoại `mahosocv REFERENCES hosocv(mahosocv) ON DELETE SET NULL`, vừa lưu trực tiếp hai cột `tieudecv` và `duongdancv`.
- **Lý do nghiệp vụ (bắt buộc):**
  - Trong quy trình tuyển dụng thực tế, sau khi ứng viên nộp đơn vào vị trí A bằng `CV_v1.pdf`, ứng viên hoàn toàn có thể chỉnh sửa tiêu đề/đường dẫn file CV sang `CV_v2.pdf` hoặc **xóa bỏ `hosocv`** cũ trong hồ sơ cá nhân.
  - Nếu chỉ tham chiếu `mahosocv` mà không lưu snapshot, khi ứng viên xóa `hosocv` hoặc ghi đè `duongdancv`, nhà tuyển dụng sẽ mất dữ liệu CV của đơn ứng tuyển lịch sử hoặc xem nhầm bản CV mới không khớp với thời điểm xét duyệt.
- **Cách giữ nhất quán:**
  1. Giá trị `tieudecv` và `duongdancv` chỉ được sao chép **một lần duy nhất (immutable snapshot)** bên trong transaction/Stored Procedure `sp_nopdonungtuyen` tại thời điểm `INSERT INTO donungtuyen`.
  2. Không có API hoặc thao tác nào cập nhật ngược `tieudecv`/`duongdancv` của `donungtuyen` khi `hosocv` thay đổi.
  3. Ràng buộc khóa ngoại `mahosocv` dùng **`ON DELETE SET NULL`** để ứng viên vẫn xóa được `hosocv` cũ mà không làm hỏng dữ liệu hay phá vỡ tính toàn vẹn tham chiếu của `donungtuyen`.

### 3.2. Các phương án thiết kế đã cân nhắc và loại bỏ

| Hạng mục | Phương án đã loại bỏ | Lý do loại bỏ | Phương án đã chọn |
| :--- | :--- | :--- | :--- |
| Lưu kỹ năng của tin tuyển dụng | Lưu chuỗi phân tách bằng dấu phẩy trong cột `vieclam.kynang` | Vi phạm **1NF**, khó thống kê `GROUP BY`/`RANK()`, không đảm bảo toàn vẹn từ điển kỹ năng. | Tách bảng `kynang` và bảng nối `n–n` `vieclamkynang` kèm khóa ngoại `ON DELETE CASCADE`. |
| Tìm kiếm toàn văn tiếng Việt | Truy vấn trực tiếp `ILIKE '%...%'` hoặc `unaccent` trên PostgreSQL | Quét tuần tự (Sequential Scan) chậm khi dữ liệu lớn, không có gợi ý `edge_ngram`, facet đếm chéo và `more_like_this`. | Đồng bộ bất đồng bộ qua bảng `sukienoutbox` (Transactional Outbox) lên **Elasticsearch 8.15**. |
| Đồng bộ Elasticsearch | Gọi HTTP sang Elasticsearch ngay trong request tạo/sửa `vieclam` | Rủi ro mất đồng bộ (dual-write problem) nếu PostgreSQL commit thành công nhưng Elasticsearch lỗi mạng hoặc ngược lại. | Ghi `sukienoutbox` trong **cùng transaction ACID** với `vieclam`; Worker nền xử lý `choxuly` mỗi 3 giây kèm retry 5 lần. |
| Lịch sử chuyển trạng thái đơn | Chỉ lưu 1 cột `trangthai` trên `donungtuyen` | Không truy vết được thời gian và người duyệt ở từng vòng (`danop` → `daxem` → `phongvan` → `denghi` → `trungtuyen`), không tính được phễu chuyển đổi. | Tách thực thể yếu `lichsutrangthai` (nhiều bản ghi theo thời gian) và ghi đồng thời trong giao dịch cập nhật trạng thái. |
