# Checklist Kiểm thử Smoke-test REST API (`curl`) — Hoàng Hữu Minh

- **Đề tài:** `DT11*` — Hệ thống Tuyển dụng & Tìm kiếm Việc làm Công nghệ (`DT11Jobs`)
- **Phụ trách:** Hoàng Hữu Minh (Issue #18 — Mốc M4)
- **Tham chiếu endpoint:** Đối chiếu trực tiếp 9 Controller Spring Boot trên nhánh `feat/binh-m4-backend-outbox-es` (PR #24). *(Sẽ rà soát lại 1–1 khi `docs/openapi.yaml` của Issue #11 và `docker-compose.yml` của Issue #12 được merge vào `main`.)*

## 1. Biến môi trường mẫu để chạy `curl`

```bash
export BASE_URL="http://localhost:8080"
# Lấy token sau khi đăng nhập từng vai trò ở kịch bản 2, 3:
export TOKEN_UNGVIEN="<jwt_ungvien>"
export TOKEN_NTD="<jwt_nhatuyendung>"
export TOKEN_ADMIN="<jwt_quantrivien>"
```

---

## 2. Checklist 10 kịch bản smoke-test cốt lõi

| STT | Kịch bản kiểm thử | Phương thức & Endpoint | Vai trò | Mã HTTP kỳ vọng | Kết quả thực tế |
| :-: | :--- | :--- | :--- | :---: | :---: |
| 1 | Kiểm tra tình trạng hệ thống (Health Check) | `GET /api/hethong/suckhoe` | Khách | `200` | `[ ] Chờ chạy` |
| 2 | Đăng nhập tài khoản Ứng viên | `POST /api/xacthuc/dangnhap` | Khách | `200` | `[ ] Chờ chạy` |
| 3 | Đăng nhập tài khoản Quản trị viên | `POST /api/xacthuc/dangnhap` | Khách | `200` | `[ ] Chờ chạy` |
| 4 | Tìm kiếm việc làm có lọc Faceted Search | `GET /api/vieclam/timkiem?tuKhoa=java&trang=0&kichThuoc=10` | Khách | `200` | `[ ] Chờ chạy` |
| 5 | Gợi ý tự động (Autocomplete) từ khóa | `GET /api/vieclam/goiy?tuKhoa=jav` | Khách | `200` | `[ ] Chờ chạy` |
| 6 | Xem chi tiết việc làm & việc làm tương tự | `GET /api/vieclam/1` & `GET /api/vieclam/1/tuongtu` | Khách | `200` | `[ ] Chờ chạy` |
| 7 | Chặn truy cập trái quyền (Ứng viên gọi API Quản trị Outbox) | `GET /api/quantri/outbox` | Ứng viên | `403` | `[ ] Chờ chạy` |
| 8 | Quản trị viên xem danh sách sự kiện Outbox | `GET /api/quantri/outbox` | Quản trị | `200` | `[ ] Chờ chạy` |
| 9 | Ứng viên nộp đơn hợp lệ lần đầu (`sp_nopdonungtuyen`) | `POST /api/ungvien/donungtuyen` | Ứng viên | `200` | `[ ] Chờ chạy` |
| 10 | Chặn nộp trùng đơn cùng `(mavieclam, manguoidung)` (`BR06`) | `POST /api/ungvien/donungtuyen` | Ứng viên | `409` | `[ ] Chờ chạy` |

---

## 3. Lệnh `curl` chi tiết cho từng kịch bản

### Kịch bản 1 — Health Check (`200`)
```bash
curl -i -X GET "$BASE_URL/api/hethong/suckhoe"
```

### Kịch bản 2 — Đăng nhập Ứng viên (`200`)
```bash
curl -i -X POST "$BASE_URL/api/xacthuc/dangnhap" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email_ungvien_mau>","matkhau":"<matkhau_mau>"}'
```

### Kịch bản 3 — Đăng nhập Quản trị viên (`200`)
```bash
curl -i -X POST "$BASE_URL/api/xacthuc/dangnhap" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email_admin_mau>","matkhau":"<matkhau_mau>"}'
```

### Kịch bản 4 — Tìm kiếm việc làm Faceted Search (`200`)
```bash
curl -i -X GET "$BASE_URL/api/vieclam/timkiem?tuKhoa=java&trang=0&kichThuoc=10"
```

### Kịch bản 5 — Autocomplete từ khóa (`200`)
```bash
curl -i -X GET "$BASE_URL/api/vieclam/goiy?tuKhoa=jav"
```

### Kịch bản 6 — Chi tiết việc làm & gợi ý tương tự (`200`)
```bash
curl -i -X GET "$BASE_URL/api/vieclam/1"
curl -i -X GET "$BASE_URL/api/vieclam/1/tuongtu"
```

### Kịch bản 7 — Phân quyền RBAC: Ứng viên gọi API Quản trị (`403`)
```bash
curl -i -X GET "$BASE_URL/api/quantri/outbox" \
  -H "Authorization: Bearer $TOKEN_UNGVIEN"
```

### Kịch bản 8 — Quản trị viên giám sát hàng đợi Outbox (`200`)
```bash
curl -i -X GET "$BASE_URL/api/quantri/outbox" \
  -H "Authorization: Bearer $TOKEN_ADMIN"
```

### Kịch bản 9 — Nộp đơn ứng tuyển hợp lệ (`200`)
```bash
curl -i -X POST "$BASE_URL/api/ungvien/donungtuyen" \
  -H "Authorization: Bearer $TOKEN_UNGVIEN" \
  -H "Content-Type: application/json" \
  -d '{"mavieclam":1,"mahosocv":1,"thugioithieu":"Kiem thu smoke-test API."}'
```

### Kịch bản 10 — Chặn nộp trùng đơn ứng tuyển (`409`)
```bash
curl -i -X POST "$BASE_URL/api/ungvien/donungtuyen" \
  -H "Authorization: Bearer $TOKEN_UNGVIEN" \
  -H "Content-Type: application/json" \
  -d '{"mavieclam":1,"mahosocv":1,"thugioithieu":"Thu nop trung don de xac minh HTTP 409."}'
```

---

## 4. Ghi chú đối chiếu OpenAPI (Chờ Issue #11 & #12)
- Các tên trường request JSON (`email`, `matkhau`, `mavieclam`, `mahosocv`, `thugioithieu`) cần được xác nhận lại trên `docs/openapi.yaml` / Swagger UI ngay khi PR của Issue #11 và PR #24 được merge.
- Khi môi trường Docker Compose (Issue #12) sẵn sàng, chạy lại 10 lệnh trên, cập nhật cột **Kết quả thực tế** thành `PASS`/`FAIL` và đính kèm mã HTTP phản hồi.
