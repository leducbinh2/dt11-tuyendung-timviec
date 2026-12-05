# Đặc tả Yêu cầu Nghiệp vụ — Đề tài DT11* (`DT11Jobs`)

- **Học phần:** Đồ án Cơ sở dữ liệu (Mốc M1 — Tuần 2)
- **Đề tài:** `DT11*` — Hệ thống Tuyển dụng & Tìm kiếm Việc làm Công nghệ (`PostgreSQL 16 + Elasticsearch 8.15 + Java 21 / Spring Boot 3.3.5 + React 18`)
- **Phụ trách chính:** Lê Đức Bình *(Nhóm trưởng)* · **Phối hợp biên soạn:** Vũ Khánh Vy

---

## 1. Tổng quan bài toán & Phạm vi hệ thống

### 1.1. Đặt vấn đề
Trong lĩnh vực công nghệ thông tin, ứng viên cần tìm kiếm việc làm nhanh theo từ khóa tiếng Việt (kể cả gõ không dấu), kỹ năng chuyên môn, địa điểm, cấp bậc và khoảng lương; trong khi doanh nghiệp cần đăng tin tuyển dụng, tiếp nhận hồ sơ có bản chụp (snapshot) CV nguyên vẹn tại thời điểm ứng tuyển, theo dõi quy trình phỏng vấn minh bạch qua nhiều vòng và phân tích hiệu suất tuyển dụng. Nếu chỉ dùng `LIKE '%...%'` trực tiếp trên RDBMS, tốc độ tìm kiếm giảm mạnh khi dữ liệu lớn và không hỗ trợ tìm kiếm không dấu, gợi ý tự động hay lọc đa chiều (faceted search).

### 1.2. Mục tiêu & Phạm vi
- Xây dựng **PostgreSQL 16** làm nguồn dữ liệu chuẩn (Source of Truth) đạt chuẩn **≥ 3NF**, bảo toàn toàn vẹn giao dịch ACID cho các nghiệp vụ tài khoản, doanh nghiệp, tin tuyển dụng, hồ sơ CV, đơn ứng tuyển, lịch sử trạng thái, lịch phỏng vấn và thông báo.
- Áp dụng mẫu **Transactional Outbox** (`sukienoutbox` + Worker `@Scheduled` 3 giây) để đồng bộ tin tuyển dụng sang **Elasticsearch 8.15** (`chimucvieclam`), hỗ trợ phân tích tiếng Việt không dấu, gợi ý từ khóa (`edge_ngram`), bôi đậm `<mark>`, Faceted Search và gợi ý việc làm tương tự (`more_like_this`).
- Cung cấp 4 nhóm chức năng phân quyền rõ ràng cho **Khách**, **Ứng viên**, **Nhà tuyển dụng (HR)** và **Quản trị viên**.

---

## 2. Danh sách Tác nhân (Actors)

Hệ thống có **4 tác nhân nghiệp vụ chính** (vượt ngưỡng tối thiểu ≥ 3 tác nhân) và **1 tác nhân hệ thống nền**:

| Mã tác nhân | Tên tác nhân | Vai trò / Quyền hạn | Mô tả trách nhiệm |
| :---: | :--- | :--- | :--- |
| **ACT01** | **Khách (`khach`)** | Chưa đăng nhập (Public) | Tìm kiếm, lọc đa chiều, xem gợi ý từ khóa, xem chi tiết tin tuyển dụng, xem việc làm tương tự, xem danh sách & hồ sơ doanh nghiệp đã duyệt; đăng ký tài khoản hoặc đăng nhập. |
| **ACT02** | **Ứng viên (`ungvien`)** | Tài khoản vai trò `ungvien` | Toàn bộ quyền của Khách; quản lý nhiều hồ sơ CV (tạo, đặt mặc định, xóa); lưu/bỏ lưu việc làm; nộp đơn ứng tuyển (chọn CV + thư giới thiệu); theo dõi timeline `lichsutrangthai`, lịch phỏng vấn và thông báo; khôi phục mật khẩu bằng OTP. |
| **ACT03** | **Nhà tuyển dụng / HR (`nhatuyendung`)** | Tài khoản vai trò `nhatuyendung` | Quản lý hồ sơ công ty; tạo/sửa/đóng/mở lại/xóa tin tuyển dụng (khi công ty đã được duyệt); xem danh sách đơn ứng tuyển và CV snapshot; cập nhật trạng thái xử lý & ghi chú đánh giá; đặt lịch phỏng vấn; xem dashboard thống kê của công ty; khôi phục mật khẩu bằng OTP. |
| **ACT04** | **Quản trị viên (`quantrivien`)** | Tài khoản vai trò `quantrivien` | Xem thống kê tổng quan toàn hệ thống; phê duyệt/từ chối hồ sơ công ty; duyệt/đóng/từ chối/gỡ bỏ tin tuyển dụng; CRUD từ điển kỹ năng; khóa/mở khóa tài khoản người dùng; giám sát bảng `sukienoutbox` và kích hoạt đồng bộ thủ công/toàn bộ sang Elasticsearch. *(Không sử dụng chức năng quên mật khẩu tự phục vụ.)* |
| **SYS01** | **Outbox Worker (`outboxworker`)** *(Tác nhân hệ thống)* | Tiến trình nền tự động (3 giây/lần) | Quét bảng `sukienoutbox` với trạng thái `choxuly`, đẩy/cập nhật/xóa tài liệu trên chỉ mục `chimucvieclam` của Elasticsearch và cập nhật `daxuly` hoặc `loi` (tối đa 5 lần thử lại). |

---

## 3. Biểu đồ & Danh mục Use Case (20 Use Case)

### 3.1. Sơ đồ tổng quan Use Case theo tác nhân

```mermaid
flowchart LR
  ACT01["Khách (khach)"] --> UC01["UC01: Đăng ký / Đăng nhập"]
  ACT01 --> UC05["UC05: Tìm kiếm & Lọc đa chiều ES"]
  ACT01 --> UC06["UC06: Gợi ý từ khóa Autocomplete"]
  ACT01 --> UC07["UC07: Xem chi tiết & Việc làm tương tự"]
  ACT01 --> UC08["UC08: Xem danh sách & Chi tiết công ty"]

  ACT02["Ứng viên (ungvien)"] --> UC02["UC02: Quên & Đặt lại mật khẩu (OTP)"]
  ACT02 --> UC09["UC09: Quản lý hồ sơ CV"]
  ACT02 --> UC10["UC10: Lưu / Bỏ lưu tin tuyển dụng"]
  ACT02 --> UC11["UC11: Nộp đơn ứng tuyển (Snapshot CV)"]
  ACT02 --> UC12["UC12: Theo dõi Timeline & Lịch phỏng vấn"]

  ACT03["Nhà tuyển dụng (nhatuyendung)"] --> UC02
  ACT03 --> UC13["UC13: Cập nhật hồ sơ công ty"]
  ACT03 --> UC14["UC14: Quản lý tin tuyển dụng & Ghi Outbox"]
  ACT03 --> UC15["UC15: Duyệt hồ sơ & Đặt lịch phỏng vấn"]
  ACT03 --> UC16["UC16: Xem thống kê tuyển dụng công ty"]

  ACT04["Quản trị viên (quantrivien)"] --> UC17["UC17: Duyệt hồ sơ doanh nghiệp"]
  ACT04 --> UC18["UC18: Duyệt / Đóng / Gỡ tin tuyển dụng"]
  ACT04 --> UC19["UC19: Quản lý kỹ năng & Khóa/Mở tài khoản"]
  ACT04 --> UC20["UC20: Giám sát & Đồng bộ Transactional Outbox"]

  SYS01["Outbox Worker (3s)"] --> UC20
```

### 3.2. Danh sách 20 Use Case (`UC01`–`UC20`)

| Mã UC | Tên Use Case | Tác nhân chính | Nhóm nghiệp vụ | Mô tả tóm tắt |
| :---: | :--- | :--- | :--- | :--- |
| **UC01** | Đăng nhập hệ thống | Khách, Ứng viên, HR, Admin | Xác thực | Xác thực email + mật khẩu BCrypt, kiểm tra trạng thái `hoatdong`, cấp JWT token 24 giờ. |
| **UC02** | Đăng ký tài khoản mới | Khách | Xác thực | Tạo tài khoản `ungvien` hoặc `nhatuyendung`; nếu là HR thì tự tạo hồ sơ `congty` ở trạng thái `choduyet`. |
| **UC03** | Quên mật khẩu & Tạo mã OTP | Ứng viên, HR | Xác thực | Kiểm tra email/vai trò (chặn `quantrivien`), vô hiệu hóa OTP cũ, sinh OTP 6 số (hash BCrypt, hạn 10 phút). |
| **UC04** | Đặt lại mật khẩu với OTP & Xem thông báo cá nhân | Ứng viên, HR, Admin | Xác thực & Thông báo | Xác thực OTP (sai tối đa 5 lần), cập nhật mật khẩu mới; xem và đánh dấu đã đọc danh sách `thongbao`. |
| **UC05** | Tìm kiếm việc làm & Lọc đa chiều (Faceted Search) | Khách, Ứng viên | Tìm kiếm ES | Tìm kiếm tiếng Việt không dấu với trọng số (`tieude^3`, `danhsachkynang^2`, `tencongty^1.5`, `mota^1`), highlight `<mark>`, lọc chéo địa điểm/cấp bậc/lương/hình thức. |
| **UC06** | Gợi ý từ khóa tìm kiếm (Autocomplete) | Khách, Ứng viên | Tìm kiếm ES | Gợi ý tối đa 8 tiêu đề/kỹ năng tức thì theo tiền tố `edge_ngram` không dấu. |
| **UC07** | Xem chi tiết việc làm & 4 việc làm tương tự | Khách, Ứng viên | Tìm kiếm ES | Hiển thị đầy đủ mô tả, yêu cầu, quyền lợi, mức lương, kỹ năng và 4 gợi ý tương đồng qua `more_like_this`. |
| **UC08** | Xem danh sách & Trang chi tiết công ty | Khách, Ứng viên | Doanh nghiệp | Xem các công ty trạng thái `daduyet` cùng các vị trí đang tuyển dụng của từng doanh nghiệp. |
| **UC09** | Quản lý hồ sơ CV (`hosocv`) | Ứng viên | Hồ sơ ứng viên | Xem danh sách CV, thêm CV mới, chọn CV mặc định và xóa CV không còn sử dụng. |
| **UC10** | Lưu / Bỏ lưu việc làm yêu thích (`viecdaluu`) | Ứng viên | Tìm việc | Đánh dấu quan tâm hoặc bỏ lưu tin tuyển dụng và xem lại danh sách đã lưu. |
| **UC11** | Nộp đơn ứng tuyển (Xem nhanh hoặc Trang chi tiết) | Ứng viên | Ứng tuyển | Chọn CV + nhập thư giới thiệu, chụp snapshot `tieudecv`/`duongdancv`, chống nộp trùng `UNIQUE`, ghi `lichsutrangthai` & `thongbao`. |
| **UC12** | Theo dõi lịch sử ứng tuyển, Timeline & Lịch phỏng vấn | Ứng viên | Ứng tuyển | Xem tiến trình thay đổi trạng thái đơn ứng tuyển theo thời gian và chi tiết phòng họp/thời gian phỏng vấn. |
| **UC13** | Quản lý hồ sơ doanh nghiệp (`congty`) | Nhà tuyển dụng | Doanh nghiệp | Xem và cập nhật tên công ty, mã số thuế, quy mô, địa chỉ, website, logo, giới thiệu. |
| **UC14** | Đăng, sửa, đóng/mở, xóa tin tuyển dụng | Nhà tuyển dụng | Tuyển dụng | Quản lý tin tuyển dụng của công ty mình (yêu cầu công ty `daduyet`), gắn kỹ năng và tự ghi sự kiện `sukienoutbox` trong cùng transaction. |
| **UC15** | Duyệt hồ sơ ứng viên & Cập nhật trạng thái đơn | Nhà tuyển dụng | Tuyển dụng | Chuyển trạng thái đơn (`daxem`, `phongvan`, `denghi`, `trungtuyen`, `tuchoi`), ghi nhận xét, lưu vết `lichsutrangthai` và báo ứng viên. |
| **UC16** | Đặt lịch phỏng vấn & Xem thống kê công ty | Nhà tuyển dụng | Tuyển dụng & Báo cáo | Tạo lịch phỏng vấn trực tuyến/trực tiếp (tự chuyển đơn sang `phongvan`) và xem biểu đồ top kỹ năng, đơn theo ngày, phễu chuyển đổi của công ty. |
| **UC17** | Kiểm duyệt hồ sơ doanh nghiệp | Quản trị viên | Quản trị | Chuyển trạng thái công ty sang `daduyet` hoặc `tuchoi` và gửi thông báo cho HR. |
| **UC18** | Kiểm duyệt, đóng hoặc gỡ tin tuyển dụng | Quản trị viên | Quản trị | Phê duyệt/từ chối/đóng/xóa tin vi phạm kèm ghi sự kiện `sukienoutbox` để cập nhật/xóa chỉ mục Elasticsearch. |
| **UC19** | Quản lý từ điển kỹ năng & Khóa/Mở tài khoản | Quản trị viên | Quản trị | Thêm/sửa/xóa `kynang`; khóa (`bikhoa`) hoặc mở khóa (`hoatdong`) tài khoản người dùng (chặn tự khóa chính mình). |
| **UC20** | Giám sát Transactional Outbox & Thống kê toàn hệ thống | Quản trị viên, Outbox Worker | Quản trị & Đồng bộ | Theo dõi sự kiện `choxuly`/`daxuly`/`loi`, chạy đồng bộ thủ công hoặc tái đồng bộ toàn bộ; xem thống kê tổng hợp toàn sàn. |

### 3.3. Đặc tả chi tiết 8 Use Case cốt lõi

#### UC05 — Tìm kiếm việc làm & Lọc đa chiều (Elasticsearch)
- **Tác nhân:** Khách, Ứng viên.
- **Tiền điều kiện:** Chỉ mục `chimucvieclam` đã được khởi tạo (hoặc hệ thống fallback PostgreSQL khi ES gián đoạn).
- **Luồng sự kiện chính:**
  1. Người dùng nhập từ khóa (có dấu hoặc không dấu, ví dụ `"lap trinh java"`) và/hoặc chọn bộ lọc địa điểm, cấp bậc, khoảng lương, hình thức làm việc, kỹ năng, kiểu sắp xếp.
  2. Hệ thống gửi `GET /api/vieclam/timkiem`.
  3. Backend truy vấn Elasticsearch với điều kiện `trangthai = 'dangtuyen'`, `multi_match` trọng số (`tieude^3`, `danhsachkynang^2`, `tencongty^1.5`, `mota^1`, `fuzziness: AUTO`), áp dụng Disjunctive Aggregations (`post_filter` + `aggs`) và highlight `<mark>`.
  4. Hệ thống trả về danh sách việc làm phân trang cùng số lượng facet khớp chéo chính xác.
- **Luồng ngoại lệ:** Nếu Elasticsearch không phản hồi, Backend ghi log cảnh báo và tự chuyển sang `timkiemduphongcsdl()` truy vấn trực tiếp PostgreSQL.
- **Hậu điều kiện:** Giao diện hiển thị danh sách việc làm, đoạn trích được bôi đậm `<mark>` và bộ đếm facet cập nhật theo ngữ cảnh lọc.

#### UC03 & UC04 — Quên mật khẩu & Đặt lại mật khẩu bằng OTP
- **Tác nhân:** Ứng viên, Nhà tuyển dụng.
- **Tiền điều kiện:** Tài khoản tồn tại, ở trạng thái `hoatdong` và thuộc vai trò `ungvien` hoặc `nhatuyendung`.
- **Luồng sự kiện chính:**
  1. Người dùng nhập email tại màn hình Quên mật khẩu (`POST /api/xacthuc/quenmatkhau`).
  2. Hệ thống vô hiệu hóa toàn bộ mã cũ chưa dùng trong `maxacthucmatkhau`, sinh mã OTP 6 chữ số ngẫu nhiên an toàn (`SecureRandom`), lưu bản băm BCrypt cùng hạn sử dụng 10 phút và ghi thông báo bảo mật.
  3. Người dùng nhập mã OTP 6 số và mật khẩu mới (`POST /api/xacthuc/datlaimatkhau`).
  4. Hệ thống kiểm tra còn hiệu lực và khớp BCrypt, đánh dấu mã `dasudung = true`, cập nhật mật khẩu mới đã băm BCrypt vào `nguoidung` và ghi thông báo xác nhận.
- **Luồng ngoại lệ:**
  - Email thuộc `quantrivien` → từ chối `403 Forbidden`.
  - Nhập sai OTP tăng `solannhapsai`; đạt 5 lần sai → tự đánh dấu `dasudung = true`, buộc yêu cầu mã mới.
  - Mã hết hạn (> 10 phút) → từ chối `400 Bad Request`.

#### UC11 — Nộp đơn ứng tuyển (Snapshot CV & Chống nộp trùng)
- **Tác nhân:** Ứng viên (đã đăng nhập JWT).
- **Tiền điều kiện:** Tin tuyển dụng có `trangthai = 'dangtuyen'`; ứng viên sở hữu ít nhất 1 `hosocv`.
- **Luồng sự kiện chính:**
  1. Ứng viên chọn tin tuyển dụng, chọn CV từ danh sách `hosocv` và nhập thư giới thiệu (`POST /api/ungvien/donungtuyen`).
  2. Trong một giao dịch ACID (`@Transactional` / Stored Procedure khóa dòng `FOR UPDATE`), hệ thống kiểm tra tin đang mở tuyển, kiểm tra CV thuộc quyền ứng viên và chưa tồn tại đơn cho `(mavieclam, manguoidung)`.
  3. Hệ thống lưu bản ghi `donungtuyen` với snapshot `tieudecv` và `duongdancv` sao chép từ `hosocv`, trạng thái khởi tạo `'danop'`.
  4. Hệ thống đồng thời ghi bản ghi đầu tiên vào `lichsutrangthai` (`NULL -> 'danop'`) và tạo `thongbao` gửi cho nhà tuyển dụng.
- **Luồng ngoại lệ:**
  - Nếu ứng viên đã nộp trước đó (hoặc có 2 yêu cầu gửi song song) → vi phạm ràng buộc `rbduynhatdonungtuyen`, trả về HTTP `409 Conflict`.
  - Tin đã đóng (`dadong`) hoặc hết hạn nộp → từ chối `400 Bad Request`.
- **Hậu điều kiện:** Đơn ứng tuyển lưu trữ độc lập bản chụp CV; dù ứng viên sửa/xóa CV gốc sau này, nhà tuyển dụng vẫn xem được đúng bản CV lúc nộp.

#### UC14 — Tạo / Sửa / Đóng / Xóa tin tuyển dụng & Ghi Transactional Outbox
- **Tác nhân:** Nhà tuyển dụng (`nhatuyendung`).
- **Tiền điều kiện:** Hồ sơ công ty của HR có `trangthai = 'daduyet'`.
- **Luồng sự kiện chính:**
  1. HR điền thông tin vị trí, khoảng lương (`luongtoithieu`, `luongtoida`), địa điểm, cấp bậc, hình thức, số lượng tuyển, hạn nộp và danh sách kỹ năng.
  2. Trong cùng `@Transactional`, Backend lưu/cập nhật bảng `vieclam`, đồng bộ bảng nối `vieclamkynang` và chèn ngay một sự kiện vào `sukienoutbox` (`loaidoituong = 'vieclam'`, `trangthai = 'choxuly'`).
  3. Worker nền chạy mỗi 3 giây đọc sự kiện `choxuly` và đẩy/xóa dữ liệu trên Elasticsearch.
- **Luồng ngoại lệ:**
  - Công ty còn `choduyet` hoặc `tuchoi` → chặn tạo tin (`400 Bad Request`).
  - `luongtoithieu < 0` hoặc `luongtoithieu > luongtoida` → vi phạm `rbluonghople`.

#### UC15 — Duyệt hồ sơ ứng viên & Chốt trúng tuyển
- **Tác nhân:** Nhà tuyển dụng (`nhatuyendung`).
- **Tiền điều kiện:** Đơn ứng tuyển thuộc tin của công ty do HR đang đăng nhập sở hữu.
- **Luồng sự kiện chính:**
  1. HR chọn trạng thái mới (`daxem`, `phongvan`, `denghi`, `trungtuyen`, `tuchoi`) kèm ghi chú đánh giá.
  2. Hệ thống kiểm tra quyền sở hữu công ty; nếu chuyển sang `trungtuyen`, kiểm tra số đơn đã `trungtuyen` chưa vượt `vieclam.soluongtuyen` (bảo đảm bằng khóa dòng `FOR UPDATE` và Trigger).
  3. Hệ thống cập nhật `donungtuyen.trangthai`, chèn bản ghi vào `lichsutrangthai` (`trangthaicu -> trangthaimoi`) và sinh `thongbao` gửi ứng viên.
- **Luồng ngoại lệ:** Nếu nhiều HR/request cùng chốt ứng viên cuối cùng khi chỉ còn 1 chỉ tiêu, chỉ 1 giao dịch thành công, giao dịch còn lại bị chặn để không vượt `soluongtuyen`.

#### UC16 — Đặt lịch phỏng vấn & Thống kê tuyển dụng
- **Tác nhân:** Nhà tuyển dụng (`nhatuyendung`).
- **Tiền điều kiện:** Đơn ứng tuyển thuộc công ty của HR.
- **Luồng sự kiện chính:**
  1. HR nhập thời gian, hình thức (`tructuyen`/`tructiep`), địa điểm, đường dẫn phòng họp và ghi chú (`POST /api/nhatuyendung/donungtuyen/{id}/lichphongvan`).
  2. Hệ thống lưu bản ghi `lichphongvan`; nếu đơn chưa ở trạng thái `phongvan` thì tự động chuyển đơn sang `phongvan` và ghi `lichsutrangthai`, đồng thời tạo `thongbao` gửi ứng viên.
  3. HR xem dashboard thống kê (`GET /api/nhatuyendung/thongke`) tổng hợp trực tiếp từ PostgreSQL (Top kỹ năng, đơn theo ngày, phễu chuyển đổi qua các vòng).

#### UC17 & UC18 — Quản trị viên duyệt công ty & Kiểm duyệt tin tuyển dụng
- **Tác nhân:** Quản trị viên (`quantrivien`).
- **Luồng sự kiện chính:**
  1. Admin duyệt hồ sơ công ty (`daduyet`/`tuchoi`) và gửi thông báo cho chủ doanh nghiệp.
  2. Admin duyệt/đóng/từ chối hoặc gỡ tin tuyển dụng vi phạm; thao tác này đồng thời ghi `sukienoutbox` (`duyettin` hoặc `xoa`) để đồng bộ ngay lên Elasticsearch.

#### UC20 — Giám sát & Tái đồng bộ Transactional Outbox
- **Tác nhân:** Quản trị viên, Outbox Worker.
- **Luồng sự kiện chính:**
  1. Giao diện Quản trị polling `GET /api/quantri/outbox` mỗi 3 giây để hiển thị số lượng sự kiện `choxuly`, `daxuly`, `loi`.
  2. Nếu có sự kiện lỗi (tối đa 5 lần thử lại khi ES tạm ngắt), Admin nhấn *"Đồng bộ thủ công ngay"* hoặc *"Tái đồng bộ toàn bộ tin"* để reset về `choxuly` và lập chỉ mục lại toàn bộ `vieclam`.

---

## 4. Quy tắc Nghiệp vụ (15 Quy tắc `BR01`–`BR15`)

| Mã quy tắc | Tên quy tắc | Mô tả chi tiết quy tắc nghiệp vụ | Tầng & Cơ chế bảo đảm |
| :---: | :--- | :--- | :--- |
| **BR01** | Duy nhất email tài khoản | Mỗi tài khoản trong hệ thống chỉ được đăng ký bằng một địa chỉ `email` duy nhất (không phân biệt hoa/thường). | Ràng buộc `UNIQUE (email)` trên `nguoidung` + kiểm tra ở Service. |
| **BR02** | Chống ứng tuyển trùng lặp | Một ứng viên chỉ được nộp tối đa **1 đơn ứng tuyển** cho cùng 1 tin tuyển dụng. | Ràng buộc `CONSTRAINT rbduynhatdonungtuyen UNIQUE (mavieclam, manguoidung)` trên `donungtuyen` (trả HTTP `409`). |
| **BR03** | Khoảng lương hợp lệ | Mức lương tối thiểu phải không âm và không được lớn hơn mức lương tối đa (`0 ≤ luongtoithieu ≤ luongtoida`). | Ràng buộc `CONSTRAINT rbluonghople CHECK (luongtoithieu >= 0 AND luongtoithieu <= luongtoida)` trên `vieclam`. |
| **BR04** | Số lượng tuyển dương | Mỗi tin tuyển dụng phải tuyển ít nhất `1` nhân sự (`soluongtuyen > 0`), và các bộ đếm thử lại/nhập sai không âm. | Ràng buộc `CHECK` trên PostgreSQL (`soluongtuyen > 0`, `solanthulai >= 0`, `solannhapsai >= 0`). |
| **BR05** | Bảo toàn snapshot CV khi ứng tuyển | Khi nộp đơn, hệ thống phải sao chép `tieudecv` và `duongdancv` vào `donungtuyen`; việc ứng viên sửa hoặc xóa `hosocv` về sau không làm mất thông tin CV của đơn đã nộp. | Phi chuẩn hóa có kiểm soát trên `donungtuyen` + FK `mahosocv REFERENCES hosocv ON DELETE SET NULL`. |
| **BR06** | Điều kiện công ty đăng tin | Chỉ những doanh nghiệp đã được Quản trị viên phê duyệt (`congty.trangthai = 'daduyet'`) mới được phép đăng tin tuyển dụng mới. | Kiểm tra tại `nghiepvudichvu.taovieclam()` và Trigger kiểm tra nghiệp vụ ở tầng CSDL. |
| **BR07** | Điều kiện tin nhận hồ sơ | Chỉ các tin đang ở trạng thái `dangtuyen` (và chưa quá `hannop` nếu có) mới được phép tiếp nhận đơn ứng tuyển mới. | Kiểm tra trong Stored Procedure `sp_nopdonungtuyen` + Trigger trên `donungtuyen`. |
| **BR08** | Giới hạn chỉ tiêu trúng tuyển | Tổng số đơn có trạng thái `trungtuyen` của một tin tuyển dụng không bao giờ được vượt quá `vieclam.soluongtuyen`. | Stored Procedure khóa dòng `SELECT ... FOR UPDATE` trên `vieclam` + Trigger `BEFORE INSERT/UPDATE` trên `donungtuyen`. |
| **BR09** | Bắt buộc lưu vết trạng thái & thông báo | Mọi thao tác tạo đơn hoặc chuyển trạng thái đơn ứng tuyển (kể cả khi đặt lịch phỏng vấn) đều phải ghi nhận 1 dòng lịch sử trong `lichsutrangthai` và 1 `thongbao` cho bên liên quan. | Giao dịch ACID (`@Transactional` / Stored Procedure). |
| **BR10** | Cô lập quyền sở hữu dữ liệu | Ứng viên chỉ thao tác trên `hosocv`, `viecdaluu`, `donungtuyen` của chính mình; Nhà tuyển dụng chỉ sửa/đóng/xóa tin và duyệt đơn thuộc công ty mình sở hữu; Quản trị viên không thể tự khóa chính mình. | Kiểm tra `manguoidung` / `macongty` ở Service & RBAC trong `cauhinhbaomat.java`. |
| **BR11** | Bảo mật khôi phục mật khẩu OTP | Tính năng quên mật khẩu chỉ áp dụng cho `ungvien` và `nhatuyendung` (cấm `quantrivien`); OTP 6 số phải lưu dạng hash BCrypt, hết hạn sau 10 phút, vô hiệu hóa sau 5 lần nhập sai hoặc khi phát sinh mã mới. | Bảng `maxacthucmatkhau` + logic tại `nghiepvudichvu` + Unit test kiểm chứng. |
| **BR12** | Tính nguyên tử đồng bộ chỉ mục (Outbox) | Mọi thay đổi tạo/sửa/duyệt/đóng/xóa `vieclam` phải ghi `sukienoutbox` trong **cùng transaction** với bảng `vieclam`; Worker thử lại tối đa 5 lần trước khi chuyển trạng thái `loi`. | `@Transactional` trên `nghiepvudichvu` + `@Scheduled` trong `dongbooutboxdichvu`. |
| **BR13** | Quyền tối thiểu ở CSDL & RBAC ứng dụng | Ứng dụng kết nối CSDL bằng tài khoản/vai trò riêng có quyền tối thiểu (không dùng `postgres` superuser ở môi trường hoàn chỉnh M3); toàn bộ bí mật đọc từ biến môi trường. | Script `GRANT/REVOKE` PostgreSQL + `.env` / `.gitignore` + Spring Security JWT. |
| **BR14** | Kiểm toán & Ẩn dữ liệu nhạy cảm | Mọi thao tác thay đổi dữ liệu quan trọng trên `vieclam`/`donungtuyen` được ghi nhật ký kiểm toán `JSONB`; người dùng/báo cáo chỉ truy vấn thông tin công khai qua View ẩn mật khẩu (`matkhau`). | Trigger kiểm toán `AFTER INSERT/UPDATE/DELETE` + View phân quyền `v_nguoidungcongkhai`. |
| **BR15** | Dữ liệu giả lập sạch (Đạo đức học thuật) | Toàn bộ dữ liệu mẫu (kể cả tập dữ liệu hiệu năng 100.000+ dòng) phải là dữ liệu tự sinh bằng script hoặc dữ liệu công khai hợp lệ, tuyệt đối không chứa thông tin cá nhân thật của sinh viên/người dùng. | Script seed SQL & quy định kiểm tra chéo trước khi push lên GitHub. |

---

## 5. Yêu cầu Phi chức năng

1. **Hiệu năng & Tối ưu truy vấn:**
   - Truy vấn tìm kiếm Elasticsearch trả kết quả ổn định mức dưới vài chục mili-giây; tự động dự phòng (fallback) sang PostgreSQL khi ES mất kết nối.
   - Trên tập dữ liệu thử nghiệm **≥ 10.000 đơn ứng tuyển** và **≥ 100.000 thông báo**, các truy vấn nghiệp vụ trọng điểm phải được tối ưu bằng chỉ mục phù hợp (B-Tree, Composite, Partial, Covering `INCLUDE`) và chứng minh bằng `EXPLAIN (ANALYZE, BUFFERS)`.
2. **An toàn dữ liệu & Đồng thời:**
   - Mọi mật khẩu và OTP được băm bằng `BCrypt`.
   - Không lưu khóa bí mật (`KHOABIMATJWT`, mật khẩu DB) trong mã nguồn Git; đọc hoàn toàn qua biến môi trường.
   - Xử lý đúng các giao dịch đồng thời (nộp trùng đơn, chốt `trungtuyen` vượt `soluongtuyen`) thông qua ràng buộc `UNIQUE`, khóa dòng `FOR UPDATE` và Trigger.
3. **Khả năng vận hành & Kiểm thử:**
   - Toàn bộ hệ thống dựng được trên máy sạch chỉ với Docker Compose (`docker compose up -d --build`) và script sao lưu/phục hồi PostgreSQL chuẩn (`pg_dump` / `pg_restore`).
   - Tầng dữ liệu được kiểm thử tự động (≥ 15 ca test trên PostgreSQL thật bằng Testcontainers ở M4).
