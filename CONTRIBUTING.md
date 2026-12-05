# Phân công công việc & Quy trình đóng góp (CONTRIBUTING.md)

## 1. Thông tin chung của đề tài & nhóm

- **Học phần:** Đồ án Cơ sở dữ liệu — Bộ môn Hệ thống thông tin (HTTT), Khoa Công nghệ thông tin (CNTT), Trường Đại học Công nghệ Giao thông vận tải (UTT).
- **Mã đề tài:** `DT11*` — Hệ thống Tuyển dụng & Tìm kiếm Việc làm Công nghệ (`DT11Jobs`).
- **Công nghệ sử dụng:** Java 21 (LTS) · Spring Boot 3.3.5 · Spring Data JPA · Flyway · PostgreSQL 16 · Elasticsearch 8.15.0 · React 18 · TypeScript 5 · Docker Compose.
- **Trọng tâm CSDL của đề tài:** Đồng bộ chỉ mục theo mô hình Transactional Outbox, tìm kiếm toàn văn tiếng Việt không dấu (full-text Vietnamese), Autocomplete, Highlight và Faceted Search.

### Danh sách 5 thành viên & tỷ trọng khối lượng công việc

| STT | Họ và tên | Chức vụ | Vai trò chính | Tỷ trọng khối lượng | Hệ số đóng góp mục tiêu |
| :-: | :--- | :--- | :--- | :-: | :-: |
| 1 | **Lê Đức Bình** | **Nhóm trưởng** | Kiến trúc trưởng, Lõi CSDL (3NF/Migration), Trọng tâm DT11 (Outbox + Elasticsearch), SP Giao dịch lõi & Kiểm thử đồng thời | **~28–30%** *(cao nhất)* | **1,15 – 1,20** |
| 2 | Bùi Đức Thịnh | Thành viên | Lập trình CSDL / DBA (View, Function, Procedure, Trigger, Phân quyền PostgreSQL & Tối ưu hiệu năng `EXPLAIN ANALYZE`) | ~18% | 1,00 |
| 3 | Vũ Khánh Vy | Thành viên | Phân tích nghiệp vụ (UC/BR), Từ điển dữ liệu, Script Seed ≥ 100.000 dòng & ≥ 20 Truy vấn nghiệp vụ SQL (có CTE đệ quy) | ~18% | 1,00 |
| 4 | Đoàn Nguyệt Minh | Thành viên | Phát triển Frontend SPA (React/TypeScript), Tài liệu API OpenAPI/Swagger, Truy vấn thống kê giao diện & Biên tập Báo cáo/Slide/Video | ~17% | 0,95 – 1,00 |
| 5 | Lê Việt Anh | Thành viên | Hạ tầng Docker Compose/Nginx/`.env`, Kiểm thử tự động tầng dữ liệu (≥ 15 ca Testcontainers) & Sao lưu – Phục hồi (`pg_dump`/`pg_restore`) | ~17% | 0,95 – 1,00 |

> **Ghi chú phân bổ điểm:** Nhóm trưởng **Lê Đức Bình** trực tiếp đảm nhận toàn bộ các phần việc có độ phức tạp kỹ thuật cao nhất và chiếm trọng số điểm lớn nhất trong thang đánh giá (Thiết kế CSDL lõi & chuẩn hóa 3NF, Trọng tâm riêng DT11, Giao dịch/Đồng thời, Điều phối GitHub Projects & review hợp nhất mã nguồn). Đồng thời, **mọi thành viên đều phải trực tiếp viết mã SQL và hiểu toàn bộ lược đồ** để phục vụ vấn đáp cá nhân (Slide 06, 14, 19).

---

## 2. Bảng phân công công việc chi tiết theo vai trò, tệp phụ trách & trọng số điểm

| Thành viên | Vai trò | Nhiệm vụ chuyên môn & SQL bắt buộc | Thư mục / Tệp phụ trách chính | Mốc & Trọng số đánh giá liên quan (Slide 18) | Nhánh Git mẫu |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Lê Đức Bình** *(Nhóm trưởng)* | Điều phối, Kiến trúc CSDL lõi, Trọng tâm DT11 & Giao dịch đồng thời | • Điều phối kế hoạch 15 tuần, quản trị GitHub Projects, review & merge PR vào `main`, nộp báo cáo mốc M1–M4 và gắn tag `final` (Tuần 12).<br>• Chủ trì thiết kế ERD chuẩn mực (≥ 10 thực thể; đủ quan hệ `1–1`, `1–n`, `n–n`, thực thể yếu & phân cấp), chứng minh chuẩn hóa ≥ 3NF cho ≥ 3 bảng, giải thích phi chuẩn hóa snapshot CV (`donungtuyen`), viết DDL migration lõi (`V1`, `V4`, `V6`).<br>• Xây dựng toàn bộ phần **trọng tâm riêng DT11**: Transactional Outbox (`sukienoutbox` → Worker 3s → `chimucvieclam`), Elasticsearch 8.15 (analyzer tiếng Việt không dấu `lowercase + asciifolding`, `edge_ngram` Autocomplete, `<mark>` Highlight, Disjunctive Faceted Search, `more_like_this`).<br>• Viết và tích hợp Stored Procedure giao dịch lõi (`sp_nopdonungtuyen`, `sp_capnhattrangthaidon` với khóa dòng `SELECT ... FOR UPDATE`), gọi trực tiếp SP từ Backend (`nghiepvudichvu.java`), chủ trì kịch bản tái hiện & khắc phục lỗi đồng thời. | • `backend/src/main/resources/db/migration/V1__khoitaocsdl.sql`, `V4__...`, `V6__...`<br>• `backend/src/main/java/dt11/tuyendung/dichvu/dongbooutboxdichvu.java`, `elasticsearchdichvu.java`, `nghiepvudichvu.java`<br>• `backend/src/main/java/dt11/tuyendung/baomat/`, `cauhinh/`<br>• `tests/dongthoi/`<br>• `docs/chuanhoa_3nf.md`, `docs/erd.*`, `README.md`, `CONTRIBUTING.md` | • **M1 (5%)**, **M2 (15%)**, **M4 (10%)**<br>• Cuối kỳ: Thiết kế CSDL (15%), Hiệu năng & Đồng thời (10%), Yêu cầu riêng & Ứng dụng (10%), Bảo vệ & Vấn đáp (10%) | `feat/binh-csdl-loi`<br>`feat/binh-outbox-es`<br>`feat/binh-dongthoi` |
| **Bùi Đức Thịnh** | Lập trình CSDL / DBA | • Viết ≥ 3 View (trong đó `v_nguoidungcongkhai` phục vụ phân quyền, ẩn `matkhau` và che cột/hàng nhạy cảm).<br>• Viết ≥ 2 Function có tham số & kiểm tra lỗi (`fn_tinhkhoangluong`, `fn_tyletrungtuyencongty`).<br>• Viết Stored Procedure `sp_duyetvieclamvaoutbox` (xử lý lỗi, giao dịch bên trong) và ≥ 2 Trigger (`trg_kiemtra_nghiepvudon` kiểm tra quy tắc mà `CHECK` không diễn đạt được + `trg_kiemtoan_hethong` ghi nhật ký `nhatkykiemtoan` dạng `JSONB`).<br>• Thiết lập phân quyền PostgreSQL (`database/security/`) với ≥ 3 vai trò (`vaitroungdung`, `vaitrobaocao`, `vaitrokiemtoan`), `GRANT`/`REVOKE` tối thiểu, tách user ứng dụng khỏi tài khoản quản trị `postgres`.<br>• Thiết kế ≥ 5 chỉ mục có lý do (composite, partial, covering `INCLUDE`), đo `EXPLAIN (ANALYZE, BUFFERS)` trước và sau cho ≥ 3 truy vấn chậm. | • `backend/src/main/resources/db/migration/V7__laptrinhcsdl.sql`<br>• `database/programmability/views.sql`, `functions.sql`, `procedures.sql`, `triggers.sql`<br>• `database/security/phanquyen.sql`<br>• `database/performance/do_hieunang.sql`, `baocao_hieunang.md` | • **M3 (10%)**, **M4 (10%)**<br>• Cuối kỳ: Lập trình CSDL & Phân quyền (10%), Hiệu năng & Đồng thời (10%) | `feat/thinh-laptrinh-csdl`<br>`feat/thinh-phanquyen-dba`<br>`perf/thinh-explain-index` |
| **Vũ Khánh Vy** | Phân tích nghiệp vụ, Dữ liệu mẫu & Truy vấn SQL | • Phối hợp Nhóm trưởng hoàn thiện đặc tả yêu cầu (≥ 3 tác nhân, ≥ 15 Use Case, ≥ 10 quy tắc nghiệp vụ `BR01–BR12`) và biên soạn Từ điển dữ liệu đầy đủ mọi cột (`docs/tudien_dulieu.md`).<br>• Viết script sinh dữ liệu mẫu chạy lại được (`database/seed/`) có tiếng Việt, đúng mọi ràng buộc, tuyệt đối không dùng dữ liệu cá nhân thật: **≥ 10.000 bản ghi** trên bảng giao dịch chính (`donungtuyen`) và **≥ 100.000 bản ghi** trên 1 bảng đo hiệu năng (`thongbao`).<br>• Viết trọn bộ **≥ 20 truy vấn nghiệp vụ** có chú thích câu hỏi trong `database/queries.sql` phủ đủ: `JOIN ≥ 3 bảng`, `OUTER JOIN`, `GROUP BY + HAVING`, subquery tương quan, CTE thường + **1 CTE đệ quy** (cây `danhmucnganh`), Window Functions (`RANK`, `SUM OVER`, `LAG`, `FIRST_VALUE`), phép chia/`NOT EXISTS`; đối chiếu truy vấn thống kê trong `thongkedichvu.java`. | • `docs/dacta_yeucau.md`<br>• `docs/tudien_dulieu.md`<br>• `database/seed/seed_hieunang.sql`<br>• `database/queries.sql`<br>• `backend/src/main/java/dt11/tuyendung/dichvu/thongkedichvu.java` | • **M1 (5%)**, **M2 (15%)**, **M3 (10%)**<br>• Cuối kỳ: Thiết kế CSDL (15%), Lập trình CSDL (10%) | `docs/vy-dacta-tudien`<br>`feat/vy-seed-100k`<br>`feat/vy-truyvan-20` |
| **Đoàn Nguyệt Minh** | Phát triển Ứng dụng Frontend, OpenAPI & Báo cáo/Slide/Video | • Phát triển và hoàn thiện giao diện SPA React 18 + TypeScript + Tailwind CSS (trang tìm kiếm Faceted Search, chi tiết việc làm, công ty, ứng viên, nhà tuyển dụng, quản trị giám sát Outbox, biểu đồ Recharts).<br>• Phối hợp cấu hình và rà soát tài liệu API **OpenAPI / Swagger** cho toàn bộ các endpoint Backend.<br>• Tự viết và commit các truy vấn SQL phục vụ hiển thị danh sách công ty/ứng viên và bảng thống kê giao diện (bảo đảm hiểu và giải thích được khi vấn đáp).<br>• Chủ trì biên tập **Báo cáo PDF chuẩn học thuật** (30–50 trang, 8 chương, Times New Roman 13, giãn dòng 1,3, lề trái 3 cm – còn lại 2 cm, trích dẫn IEEE/APA), **Slide bảo vệ** (15 phút) và **Video demo** (≤ 7 phút). | • `frontend/src/giaodien/`, `frontend/src/thanhphan/`, `frontend/src/dichvu/`, `frontend/src/kieudulieu/`<br>• `backend/src/main/java/dt11/tuyendung/dieukhien/`<br>• `docs/baocao/` (Báo cáo PDF), `docs/slide/`, `docs/video_demo` | • **M4 (10%)**<br>• Cuối kỳ: Ứng dụng & Swagger (10%), Báo cáo & Slide (5%) | `feat/minh-giaodien-spa`<br>`docs/minh-baocao-slide` |
| **Lê Việt Anh** | Hạ tầng Docker, Kiểm thử Testcontainers & Sao lưu – Phục hồi | • Quản trị hạ tầng container hóa (`docker-compose.yml`, `backend/Dockerfile`, `frontend/Dockerfile`, `cauhinhnginx.conf`, `.env.example`) bảo đảm `docker compose up` dựng được CSDL, migration, seed và ứng dụng trên máy sạch.<br>• Xây dựng bộ **≥ 15 ca kiểm thử tự động tầng dữ liệu** chạy trên PostgreSQL 16 thật bằng **Testcontainers** (`backend/src/test/...`), bao gồm các ca vi phạm ràng buộc `UNIQUE`/`CHECK`/`FK`, kiểm tra View/Function/Procedure/Trigger và quyền tối thiểu của `vaitroungdung`; hỗ trợ chạy script test đồng thời (k6 / Python / 2 phiên SQL).<br>• Xây dựng script sao lưu & phục hồi (`pg_dump`/`pg_restore`) trong `database/backup/` cùng kịch bản trình diễn phục hồi sau khi xóa nhầm dữ liệu. | • `docker-compose.yml`, `.env.example`, `frontend/cauhinhnginx.conf`<br>• `backend/pom.xml`, `backend/src/test/java/dt11/tuyendung/dulieu/`<br>• `database/backup/saoluu.*`, `phuchoi.*`, `kichban_phuchoi.md` | • **M4 (10%)**<br>• Cuối kỳ: Yêu cầu riêng, Ứng dụng, Kiểm thử & Docker (10%), Sao lưu & Phục hồi | `chore/vietanh-docker-env`<br>`test/vietanh-testcontainers`<br>`feat/vietanh-backup-restore` |

---

## 3. Ma trận Review Pull Request chéo & Quy trình Git

### 3.1. Quy tắc làm việc trên Git & GitHub
1. **Tài khoản cá nhân:** Mỗi thành viên bắt buộc cấu hình đúng tên và email gắn với tài khoản GitHub của mình (`git config user.name`, `git config user.email`) để lịch sử commit ghi nhận chính xác đóng góp cá nhân.
2. **Nhánh làm việc riêng:** Tuyệt đối **không commit trực tiếp lên `main`**. Mọi thay đổi thực hiện trên nhánh riêng đặt tên theo mẫu:
   - `feat/<tenthanhvien>-<tenchucnang>` (tính năng mới, đối tượng SQL, API)
   - `fix/<tenthanhvien>-<motaloi>` (sửa lỗi)
   - `test/<tenthanhvien>-<phamvi>` (kiểm thử Testcontainers, test đồng thời)
   - `perf/<tenthanhvien>-<mucdo>` (tối ưu chỉ mục, `EXPLAIN ANALYZE`)
   - `docs/<tenthanhvien>-<tailieu>` (ERD, đặc tả, báo cáo, slide)
3. **Pull Request (PR) & Review bắt buộc:** Mỗi nhánh phải tạo PR vào `main`, liên kết thẻ công việc trên **GitHub Projects**, và có **ít nhất 1 người review approve** trước khi merge. Nhóm trưởng (**Lê Đức Bình**) chịu trách nhiệm review chốt kiến trúc CSDL và hợp nhất các PR quan trọng.
4. **Bảo mật & Toàn vẹn lịch sử:**
   - **Không commit bí mật:** Không đưa mật khẩu, chuỗi kết nối thật, khóa bí mật JWT hay file `.env` lên repo; chỉ commit `.env.example`.
   - **Không sửa lịch sử sau tag `final`:** Sau khi gắn tag `final` ở Tuần 12 để nộp bài, nghiêm cấm `git push --force`, `git rebase` hay sửa commit lịch sử.

### 3.2. Ma trận Review Pull Request chéo

| Người tạo PR | Người review chéo chính | Người phê duyệt cuối (Merge Gate) | Trọng tâm kiểm tra khi review |
| :--- | :--- | :--- | :--- |
| **Lê Đức Bình** | Bùi Đức Thịnh | Bùi Đức Thịnh *(approve)* | Tính đúng đắn 3NF, ràng buộc khóa ngoại/CHECK, logic khóa dòng `FOR UPDATE`, ánh xạ Outbox & Elasticsearch |
| **Bùi Đức Thịnh** | Lê Đức Bình | Lê Đức Bình | Quyền tối thiểu `GRANT/REVOKE`, xử lý ngoại lệ trong SP/Function, logic Trigger, độ chính xác `EXPLAIN ANALYZE` |
| **Vũ Khánh Vy** | Bùi Đức Thịnh | Lê Đức Bình | Đủ ≥ 20 truy vấn (có CTE đệ quy), script seed ≥ 100k dòng chạy lại không lỗi, không có dữ liệu cá nhân thật |
| **Đoàn Nguyệt Minh** | Vũ Khánh Vy | Lê Đức Bình | Khớp 1-1 contract API & OpenAPI, UI không lỗi Console/Layout, báo cáo đủ 8 chương & đúng chuẩn trình bày |
| **Lê Việt Anh** | Đoàn Nguyệt Minh | Lê Đức Bình | `docker compose up` chạy sạch không hardcode secret, ≥ 15 test Testcontainers pass thật, script backup/restore chạy được |

---

## 4. Lộ trình bàn giao theo 4 mốc & Bảo vệ 

| Mốc | Thời gian | Nội dung bàn giao cốt lõi | Người chịu trách nhiệm chính | Người phối hợp |
| :---: | :---: | :--- | :--- | :--- |
| **M1** | Tuần 2 | Đặc tả yêu cầu (≥ 3 tác nhân, ≥ 15 UC, ≥ 10 quy tắc `BR`), thiết lập Repo & GitHub Projects | **Lê Đức Bình** | Vũ Khánh Vy (viết đặc tả), cả nhóm (lập nhánh & cấu hình Git) |
| **M2** | Tuần 5 | Thiết kế CSDL hoàn chỉnh: ERD (1–1, 1–n, n–n, yếu/phân cấp), chứng minh 3NF, từ điển dữ liệu, DDL migration chạy được | **Lê Đức Bình** | Vũ Khánh Vy (Từ điển dữ liệu), Bùi Đức Thịnh (rà soát chỉ mục & ràng buộc) |
| **M3** | Tuần 7 | Lập trình CSDL: ≥ 20 truy vấn (có CTE đệ quy), ≥ 3 View, ≥ 3 SP, ≥ 2 Function, ≥ 2 Trigger, ≥ 3 vai trò phân quyền, script seed 10k/100k dòng | **Bùi Đức Thịnh** | Vũ Khánh Vy (20 truy vấn + Seed), Lê Đức Bình (SP giao dịch lõi & Outbox) |
| **M4** | Tuần 9–10 | Tích hợp & Tối ưu: ≥ 6 nghiệp vụ đầu–cuối gọi ≥ 1 SP, Elasticsearch + Outbox chạy thông, OpenAPI/Swagger, ≥ 15 test Testcontainers, `EXPLAIN ANALYZE`, test đồng thời, backup/restore | **Lê Đức Bình** | Lê Việt Anh (Testcontainers, Docker, Backup), Đoàn Nguyệt Minh (Frontend, Swagger), Bùi Đức Thịnh (EXPLAIN) |
| **Nộp cuối** | **Tuần 12** | Hoàn tất toàn bộ mã nguồn, tài liệu `docs/` (Báo cáo PDF 30–50 trang, Slide 15', Video ≤ 7'), gắn **tag `final`** | **Lê Đức Bình** | Đoàn Nguyệt Minh (PDF, Slide, Video), cả nhóm kiểm tra chéo |
| **Bảo vệ** | **Tuần 13** | **15 phút** trình bày · **10 phút** demo kịch bản DT11 & đồng thời · **15 phút** vấn đáp cá nhân | **Cả 5 thành viên** | Nhóm trưởng điều phối phần trình bày & demo trực tiếp |

---

## 5. Quy định học thuật, Vấn đáp & Khai báo công cụ AI 

1. **Nguyên tắc chấm Repo & Vấn đáp cá nhân:**
   - **Repo GitHub là nơi chấm chính.** Mọi dòng SQL do thành viên nào commit, thành viên đó **phải tự giải thích và chỉnh sửa được tại chỗ** khi bảo vệ; phần nào không giải thích được sẽ **không được tính điểm**.
   - Mỗi thành viên phải nắm vững **toàn bộ lược đồ CSDL** của nhóm, không chỉ riêng bảng mình phụ trách. Thành viên không giải thích được lược đồ chung bị giới hạn **hệ số đóng góp tối đa 0,7**.
   - Thiếu bất kỳ hạng mục bắt buộc nào trong yêu cầu chung/riêng thì mục điểm tương ứng **không vượt quá 50%**.
2. **Quy định sử dụng công cụ AI:**
   - Được phép dùng AI để hỗ trợ rà soát và tăng tốc phát triển, **nhưng bắt buộc khai báo rõ ràng trong Phụ lục của Báo cáo PDF** (công cụ sử dụng, phạm vi hỗ trợ và phần sinh viên tự kiểm chứng).
   - **ERD và quá trình chuẩn hóa 3NF do nhóm tự thiết kế**, AI chỉ đóng vai trò rà soát lỗi.
3. **Quy định nguồn tham khảo & Dữ liệu mẫu:**
   - Mã mẫu, thư viện, tài liệu tham khảo phải ghi đầy đủ nguồn trong `README.md` và trích dẫn theo chuẩn IEEE hoặc APA trong báo cáo.
   - **Tuyệt đối không dùng dữ liệu cá nhân thật** (họ tên, email, số điện thoại thật của sinh viên, bệnh nhân hay khách hàng) trong script seed hoặc migration; toàn bộ dữ liệu mẫu phải là dữ liệu giả lập tự sinh hoặc dữ liệu công khai có giấy phép.
