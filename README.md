# Đề tài DT11* — Hệ thống Tuyển dụng & Tìm kiếm Việc làm Công nghệ (`DT11Jobs`)

> Đồ án môn **Cơ sở dữ liệu** — Bộ môn Hệ thống thông tin (HTTT), Khoa Công nghệ thông tin (CNTT), Trường Đại học Công nghệ Giao thông vận tải (UTT).

## 1. Thành viên nhóm (6 thành viên)

Xem bảng phân công chi tiết tại [CONTRIBUTING.md](./CONTRIBUTING.md).

| STT | Họ và tên | Vai trò |
| :-: | :--- | :--- |
| 1 | **Lê Đức Bình** *(Nhóm trưởng)* | Kiến trúc trưởng, Lõi CSDL (3NF/Migration), Trọng tâm DT11 (Outbox + Elasticsearch), SP giao dịch & Đồng thời |
| 2 | Bùi Đức Thịnh | Lập trình CSDL / DBA (View, Function, Procedure, Trigger, Phân quyền PostgreSQL & `EXPLAIN ANALYZE`) |
| 3 | Vũ Khánh Vy | Phân tích nghiệp vụ (UC/BR), Từ điển dữ liệu, Script Seed ≥ 100.000 dòng & ≥ 20 Truy vấn SQL |
| 4 | Đoàn Nguyệt Minh | Phát triển Frontend SPA, Tài liệu OpenAPI/Swagger, Truy vấn thống kê & Báo cáo/Slide/Video |
| 5 | Lê Việt Anh | Hạ tầng Docker/Nginx/`.env`, Kiểm thử tầng dữ liệu (Testcontainers) & Sao lưu – Phục hồi |
| 6 | Hoàng Hữu Minh | Truy vấn SQL kiểm tra chất lượng/toàn vẹn dữ liệu (`H01`–`H08`) & Smoke-test API OpenAPI |

---

## 2. Công nghệ & Phiên bản LTS / Ổn định dự kiến sử dụng

| Thành phần | Công nghệ / Thư viện | Phiên bản | Vai trò |
| :--- | :--- | :---: | :--- |
| **Ngôn ngữ & Backend** | Java (Eclipse Temurin LTS) | `21` | Ngôn ngữ máy chủ chính |
| **Framework API** | Spring Boot (`web`, `data-jpa`, `security`, `validation`) | `3.3.5` | REST API, RBAC Stateless JWT, ORM Hibernate `validate` |
| **Migration CSDL** | Flyway Core + `flyway-database-postgresql` | `10.x` | Quản lý phiên bản DDL & dữ liệu khởi tạo |
| **Hệ QTCSDL chính** | PostgreSQL (`postgres:16-alpine`) | `16` | Nguồn dữ liệu chuẩn 3NF, ràng buộc toàn vẹn & bảng Outbox |
| **Máy tìm kiếm** | Elasticsearch (`elasticsearch:8.15.0`) | `8.15.0` | Tìm kiếm toàn văn tiếng Việt không dấu, Autocomplete, Highlight, Faceted Search, `more_like_this` |
| **Bảo mật JWT** | JJWT (`jjwt-api`, `jjwt-impl`, `jjwt-jackson`) | `0.12.6` | Ký và xác thực HMAC-SHA JWT + mã hóa mật khẩu BCrypt |
| **Frontend SPA** | React + TypeScript + Vite | `18.3.1` / `5.6.3` / `5.4.11` | Giao diện 4 vai trò (`khach`, `ungvien`, `nhatuyendung`, `quantrivien`) |
| **UI & Biểu đồ** | Tailwind CSS + Lucide React + Recharts | `3.4.15` / `0.460.0` / `2.13.3` | Giao diện responsive và biểu đồ thống kê |
| **Reverse Proxy & Hạ tầng** | Nginx (`nginx:1.27-alpine`) + Docker Compose | `1.27` | Phục vụ SPA & chuyển tiếp `/api/` sang Backend |

---

## 3. Cách chạy nhanh hệ thống (≤ 5 lệnh — áp dụng từ mốc triển khai M4)

**Yêu cầu:** Đã cài Docker Desktop (hỗ trợ `docker compose`).

```bash
# 1. Sao chép kho mã nguồn
git clone https://github.com/leducbinh2/dt11-tuyendung-timviec.git
cd dt11-tuyendung-timviec

# 2. Tạo tệp cấu hình biến môi trường cục bộ từ mẫu (không commit tệp .env)
cp .env.example .env

# 3. Chỉnh sửa mật khẩu PostgreSQL và khóa KHOABIMATJWT trong tệp .env

# 4. Dựng toàn bộ 4 container (PostgreSQL, Elasticsearch, Backend, Frontend)
docker compose up -d --build
```

Địa chỉ truy cập khi hệ thống khởi chạy đầy đủ:
- **Giao diện người dùng (Frontend):** `http://localhost:3000`
- **API Backend:** `http://localhost:8080` (`GET http://localhost:8080/api/hethong/suckhoe`)
- **Elasticsearch:** `http://localhost:9200` (Chỉ mục: `chimucvieclam`)
- **PostgreSQL:** `localhost:5432` (CSDL: `tuyendungdt11`)

---

## 4. Kiến trúc mục tiêu & Trọng tâm kỹ thuật đề tài DT11

- **Cơ sở dữ liệu PostgreSQL chuẩn ≥ 3NF:**
  - Thiết kế đầy đủ ràng buộc toàn vẹn (`PRIMARY KEY`, `FOREIGN KEY` kèm `ON DELETE/UPDATE`, `UNIQUE`, `CHECK`, `NOT NULL`, `DEFAULT`), chống nộp trùng đơn (`rbduynhatdonungtuyen`), kiểm tra khoảng lương hợp lệ (`rbluonghople`), lưu snapshot CV (`tieudecv`, `duongdancv`) trên `donungtuyen`.
- **Đồng bộ chỉ mục Transactional Outbox:**
  - Mọi thao tác thêm/sửa/đóng/duyệt/xóa `vieclam` ghi đồng thời bản ghi vào `sukienoutbox` trong cùng `@Transactional`.
  - Worker `@Scheduled(fixedDelay = 3000)` đồng bộ các sự kiện `choxuly` lên chỉ mục `chimucvieclam` của Elasticsearch.
- **Tìm kiếm nâng cao Elasticsearch 8.15:**
  - Custom analyzer tiếng Việt không dấu (`lowercase` + `asciifolding`), trọng số `tieude^3`, `danhsachkynang^2`, `tencongty^1.5`, `mota^1`.
  - Gợi ý từ khóa tức thì (`edge_ngram`), bôi đậm từ khóa `<mark>`, Disjunctive Faceted Search (`diadiem`, `capbac`, `khoangluong`, `hinhthuclamviec`), gợi ý việc làm tương tự (`more_like_this`) và dự phòng (fallback) sang PostgreSQL.

---

## 5. Trạng thái hiện tại (Mốc M1) & Lộ trình bàn giao qua Pull Request

### Đã hoàn thành ở Mốc M1 — Khởi động & Đặc tả (Tuần 1–2)
- [README.md](./README.md) — Tổng quan đề tài `DT11*`, công nghệ LTS, hướng dẫn chạy và nguồn tham khảo.
- [CONTRIBUTING.md](./CONTRIBUTING.md) — Thông tin đề tài và bảng phân công chi tiết 6 thành viên.
- [.gitignore](./.gitignore) & [.env.example](./.env.example) — Cấu hình biến môi trường sạch bí mật.
- [docs/dacta_yeucau.md](./docs/dacta_yeucau.md) — Đặc tả yêu cầu nghiệp vụ (4 tác nhân, 20 Use Case, 15 quy tắc `BR01–BR15`).

### Lộ trình bàn giao qua nhánh riêng & Pull Request ở các mốc tiếp theo
- **M2 (Tuần 3–5):** `docs/erd.*`, `docs/chuanhoa_3nf.md`, `docs/tudien_dulieu.md`, `database/migrations/`.
- **M3 (Tuần 6–7):** `database/seed/`, `database/programmability/` (View, Function, Stored Procedure, Trigger), `database/security/` (Roles & `GRANT/REVOKE`), `database/queries.sql`.
- **M4 (Tuần 8–10):** `docker-compose.yml`, `backend/` (Spring Boot + Outbox + Elasticsearch + OpenAPI/Swagger), `frontend/`, `database/performance/` (`EXPLAIN ANALYZE`), `database/backup/`, `tests/` (Testcontainers & kiểm thử đồng thời).
- **Tuần 12–13:** Báo cáo PDF (30–50 trang), Slide 15 phút, Video demo ≤ 7 phút, gắn tag `final` và bảo vệ.

---

## 6. Nguồn tham khảo & Thư viện công khai

- Tài liệu chính thức PostgreSQL 16: https://www.postgresql.org/docs/16/
- Tài liệu chính thức Elasticsearch 8.15 (Analysis, Highlighting, Aggregations, More Like This): https://www.elastic.co/guide/en/elasticsearch/reference/8.15/index.html
- Tài liệu chính thức Spring Boot 3.3.5, Spring Data JPA, Spring Security & Flyway: https://docs.spring.io/spring-boot/3.3/
- Các gói thư viện mã nguồn mở phía máy chủ và giao diện được quản lý chuẩn qua `backend/pom.xml` (Maven Central) và `frontend/package.json` (npm Registry).
