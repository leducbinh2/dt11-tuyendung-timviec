# Kịch bản Sao lưu & Diễn tập Phục hồi Dữ liệu PostgreSQL 16 (`pg_dump` / `pg_restore`)

- **Học phần:** Đồ án Cơ sở dữ liệu — Đề tài `DT11*` (Mốc M4)
- **Phụ trách:** Lê Việt Anh *(Issue #12)*
- **Công cụ:** `pg_dump` / `pg_restore` chạy trên container `dt11postgres`
- **Tệp script đi kèm:**
  - Windows PowerShell: [saoluu.ps1](./saoluu.ps1), [phuchoi.ps1](./phuchoi.ps1)
  - Linux/macOS Bash: [saoluu.sh](./saoluu.sh), [phuchoi.sh](./phuchoi.sh)
  - SQL kiểm chứng toàn vẹn sau phục hồi: [kiemchung_phuchoi_vietanh.sql](./kiemchung_phuchoi_vietanh.sql)

---

## 1. Quy trình Diễn tập Thực tế (Giả lập sự cố xóa nhầm dữ liệu)

### Bước 1: Kiểm tra số lượng bản ghi ban đầu
```powershell
docker exec dt11postgres psql -U postgres -d tuyendungdt11 -c "SELECT COUNT(*) AS sodon_bandau FROM donungtuyen;"
```

### Bước 2: Chạy sao lưu toàn bộ CSDL (định dạng custom `-Fc` có nén)
```powershell
powershell -ExecutionPolicy Bypass -File .\database\backup\saoluu.ps1
```
Script tự động đọc `POSTGRES_USER` / `POSTGRES_DB` từ tệp `.env` (không lộ mật khẩu cứng), sinh bản sao lưu `database/backup/banluu/dt11_<db>_<timestamp>.dump`.

### Bước 3: Giả lập thao tác nhầm làm mất dữ liệu quan trọng
*(Thực hiện trên môi trường thử nghiệm để kiểm chứng khôi phục)*
```powershell
docker exec dt11postgres psql -U postgres -d tuyendungdt11 -c "DELETE FROM donungtuyen WHERE trangthai = 'danop';"
docker exec dt11postgres psql -U postgres -d tuyendungdt11 -c "SELECT COUNT(*) AS sodon_sau_suco FROM donungtuyen;"
```

### Bước 4: Phục hồi nguyên trạng từ tệp `.dump`
```powershell
powershell -ExecutionPolicy Bypass -File .\database\backup\phuchoi.ps1 -TepSaoLuu .\database\backup\banluu\dt11_tuyendungdt11_YYYYMMDD_HHMMSS.dump
```

### Bước 5: Kiểm chứng toàn vẹn sau phục hồi
Chạy trực tiếp bộ 8 truy vấn kiểm chứng toàn vẹn (`VA01`–`VA08`) trong [kiemchung_phuchoi_vietanh.sql](./kiemchung_phuchoi_vietanh.sql):
```powershell
Get-Content .\database\backup\kiemchung_phuchoi_vietanh.sql -Raw | docker exec -i dt11postgres psql -U postgres -d tuyendungdt11
```
- Số lượng bản ghi toàn bộ 17 bảng khớp chính xác 100% trước sự cố (`VA01`, `VA02`).
- Toàn bộ lịch sử Flyway `V1`–`V9`, `VIEW`, `FUNCTION`, `PROCEDURE`, `TRIGGER`, chỉ mục, phân quyền 3 vai trò và `SEQUENCE` đều được khôi phục nguyên vẹn (`VA03`–`VA08`).
- Chạy đồng bộ lại chỉ mục Elasticsearch qua `POST /api/quantri/outbox/dongbotoanbo` (nếu có phát sinh thay đổi trước sự cố).

---

## 2. Chạy Bộ 16 Test Tích hợp Testcontainers (`kiemthutangdulieu.java`)
Khi Docker Desktop đang bật, chạy trực tiếp trong container Maven hoặc máy cài Maven + JDK 21:
```powershell
cd backend
mvn test -Dtest=kiemthutangdulieu
```
Bộ test tự động khởi tạo container `postgres:16-alpine` sạch, chạy Flyway `V1`–`V9` và kiểm chứng cả 16 kịch bản ràng buộc toàn vẹn, Stored Procedure khóa dòng, Trigger kiểm toán `JSONB` và phân quyền `vaitrobaocao`.
