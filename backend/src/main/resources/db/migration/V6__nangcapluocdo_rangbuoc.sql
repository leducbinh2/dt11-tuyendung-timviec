-- ==============================================================================
-- V6: Nang cap luoc do 3NF (phan cap danhmucnganh, 1-1 hosoungvien, nhatkykiemtoan),
-- bo sung day du rang buoc CHECK, hanh vi ON DELETE/ON UPDATE cho FK
-- va cac chi muc nang cao (Partial Index, Covering Index).
-- ==============================================================================

-- 1. Bang phan cap nganh nghe CNTT (tu tham chieu -> phuc vu ERD phan cap & CTE de quy)
CREATE TABLE danhmucnganh (
    madanhmuc BIGSERIAL PRIMARY KEY,
    tendanhmuc VARCHAR(150) NOT NULL UNIQUE,
    madanhmuccha BIGINT REFERENCES danhmucnganh(madanhmuc) ON DELETE SET NULL ON UPDATE CASCADE,
    mota TEXT,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX chimucdanhmucnganhcha ON danhmucnganh (madanhmuccha);

ALTER TABLE vieclam
    ADD COLUMN madanhmuc BIGINT REFERENCES danhmucnganh(madanhmuc) ON DELETE SET NULL ON UPDATE CASCADE;

CREATE INDEX chimucvieclammadanhmuc ON vieclam (madanhmuc);

-- 2. Bang ho so mo rong ung vien (quan he 1-1 chuan voi nguoidung)
CREATE TABLE hosoungvien (
    manguoidung BIGINT PRIMARY KEY REFERENCES nguoidung(manguoidung) ON DELETE CASCADE ON UPDATE CASCADE,
    chucdanhmongmuon VARCHAR(150),
    sonamkinhnghiem INTEGER NOT NULL DEFAULT 0 CHECK (sonamkinhnghiem >= 0),
    mucluongmongmuon BIGINT NOT NULL DEFAULT 0 CHECK (mucluongmongmuon >= 0),
    trangthaitimviec VARCHAR(30) NOT NULL DEFAULT 'sansang'
        CHECK (trangthaitimviec IN ('sansang', 'dangtimhieu', 'tamngung')),
    gioithieubanthan TEXT,
    ngaycapnhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Bang nhat ky kiem toan JSONB (phuc vu Trigger kiem toan o M3)
CREATE TABLE nhatkykiemtoan (
    manhatky BIGSERIAL PRIMARY KEY,
    tenbang VARCHAR(64) NOT NULL,
    mabanghi BIGINT NOT NULL,
    hanhdong VARCHAR(20) NOT NULL CHECK (hanhdong IN ('INSERT', 'UPDATE', 'DELETE')),
    dulieucu JSONB,
    dulieumoi JSONB,
    nguoithuchien VARCHAR(100) NOT NULL DEFAULT CURRENT_USER,
    thoigian TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX chimucnhatkykiemtoan ON nhatkykiemtoan (tenbang, thoigian DESC);

-- 4. Bo sung rang buoc CHECK cho toan bo cac cot trang thai / phan loai / dem
ALTER TABLE nguoidung
    ADD CONSTRAINT rbtrangthainguoidung CHECK (trangthai IN ('hoatdong', 'bikhoa'));

ALTER TABLE congty
    ADD CONSTRAINT rbtrangthaicongty CHECK (trangthai IN ('choduyet', 'daduyet', 'tuchoi'));

ALTER TABLE vieclam
    ADD CONSTRAINT rbcapbacvieclam CHECK (capbac IN ('thuctapsinh', 'fresher', 'junior', 'middle', 'senior', 'truongnhom')),
    ADD CONSTRAINT rbhinhthuclamviecvieclam CHECK (hinhthuclamviec IN ('toanthoigian', 'banthoigian', 'tuxa', 'ketnoi')),
    ADD CONSTRAINT rbtrangthaivieclam CHECK (trangthai IN ('choduyet', 'dangtuyen', 'dadong', 'tuchoi')),
    ADD CONSTRAINT rbsoluongtuyenduong CHECK (soluongtuyen > 0);

ALTER TABLE donungtuyen
    ADD CONSTRAINT rbtrangthaidonungtuyen CHECK (trangthai IN ('danop', 'daxem', 'phongvan', 'denghi', 'trungtuyen', 'tuchoi'));

ALTER TABLE lichphongvan
    ADD CONSTRAINT rbhinhthuclichphongvan CHECK (hinhthuc IN ('tructuyen', 'tructiep')),
    ADD CONSTRAINT rbtrangthailichphongvan CHECK (trangthai IN ('dalenlich', 'dahoanthanh', 'dahuy'));

ALTER TABLE sukienoutbox
    ADD CONSTRAINT rbtrangthaisukienoutbox CHECK (trangthai IN ('choxuly', 'daxuly', 'loi')),
    ADD CONSTRAINT rbsolanthulaikhongam CHECK (solanthulai >= 0);

ALTER TABLE maxacthucmatkhau
    ADD CONSTRAINT rbsolannhapsaikhongam CHECK (solannhapsai >= 0);

-- 5. Chuan hoa hanh vi ON DELETE / ON UPDATE tuong minh cho 5 khoa ngoai tu V1
ALTER TABLE nguoidung
    DROP CONSTRAINT IF EXISTS nguoidung_mavaitro_fkey,
    ADD CONSTRAINT fk_nguoidung_vaitro FOREIGN KEY (mavaitro) REFERENCES vaitro(mavaitro) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE congty
    DROP CONSTRAINT IF EXISTS congty_manguoidung_fkey,
    ADD CONSTRAINT fk_congty_nguoidung FOREIGN KEY (manguoidung) REFERENCES nguoidung(manguoidung) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE vieclam
    DROP CONSTRAINT IF EXISTS vieclam_macongty_fkey,
    ADD CONSTRAINT fk_vieclam_congty FOREIGN KEY (macongty) REFERENCES congty(macongty) ON DELETE RESTRICT ON UPDATE CASCADE,
    DROP CONSTRAINT IF EXISTS vieclam_manguoidang_fkey,
    ADD CONSTRAINT fk_vieclam_nguoidang FOREIGN KEY (manguoidang) REFERENCES nguoidung(manguoidung) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE lichsutrangthai
    DROP CONSTRAINT IF EXISTS lichsutrangthai_nguoicapnhat_fkey,
    ADD CONSTRAINT fk_lichsutrangthai_nguoicapnhat FOREIGN KEY (nguoicapnhat) REFERENCES nguoidung(manguoidung) ON DELETE SET NULL ON UPDATE CASCADE;

-- 6. Chi muc nang cao: Partial Index & Covering Index (INCLUDE)
CREATE INDEX chimucvieclamdangtuyen ON vieclam (ngaytao DESC, diadiem, capbac)
    WHERE trangthai = 'dangtuyen';

CREATE INDEX chimucoutboxchoxuly ON sukienoutbox (ngaytao ASC, masukien ASC)
    WHERE trangthai = 'choxuly';

CREATE INDEX chimucdonungtuyencovering ON donungtuyen (mavieclam, trangthai)
    INCLUDE (manguoidung, ngaytao);

-- 7. Du lieu mau danh muc nganh 3 cap (phuc vu phan cap & CTE de quy)
INSERT INTO danhmucnganh (madanhmuc, tendanhmuc, madanhmuccha, mota) VALUES
(1, 'Công nghệ thông tin', NULL, 'Danh mục gốc toàn ngành CNTT & Phần mềm'),
(2, 'Phát triển Phần mềm', 1, 'Nhóm ngành thiết kế, lập trình và kiểm thử ứng dụng'),
(3, 'Dữ liệu & Trí tuệ nhân tạo', 1, 'Kỹ thuật dữ liệu, tìm kiếm, phân tích và AI'),
(4, 'Hạ tầng Cloud & An toàn thông tin', 1, 'DevOps, Cloud Native, Kubernetes và Bảo mật'),
(5, 'Lập trình Backend', 2, 'Phát triển API, Microservices và xử lý nghiệp vụ máy chủ'),
(6, 'Lập trình Frontend & UI', 2, 'Phát triển giao diện web React, TypeScript, Design System'),
(7, 'Lập trình Fullstack', 2, 'Phát triển đồng thời cả Backend và Frontend'),
(8, 'Java Spring Boot & Microservices', 5, 'Hệ thống doanh nghiệp, tài chính, thanh toán quy mô lớn'),
(9, 'Node.js & TypeScript Backend', 5, 'Dịch vụ thời gian thực và API hiệu năng cao'),
(10, 'Kỹ sư Dữ liệu & Tìm kiếm', 3, 'PostgreSQL, Elasticsearch, pipeline đồng bộ dữ liệu'),
(11, 'Kỹ sư AI & Học máy', 3, 'Xây dựng dịch vụ suy luận AI và xử lý dữ liệu lớn'),
(12, 'Quản trị Cơ sở dữ liệu (DBA)', 3, 'Tối ưu chỉ mục, sao lưu phục hồi và vận hành RDBMS'),
(13, 'Kỹ sư DevOps & SRE', 4, 'CI/CD, Docker, Kubernetes và tự động hóa vận hành'),
(14, 'Kiến trúc sư Cloud (AWS/GCP)', 4, 'Thiết kế hạ tầng đám mây có tính sẵn sàng cao'),
(15, 'An toàn thông tin & DevSecOps', 4, 'Kiểm thử bảo mật ứng dụng, API và hạ tầng Cloud');

SELECT setval('danhmucnganh_madanhmuc_seq', (SELECT COALESCE(MAX(madanhmuc), 1) FROM danhmucnganh));

-- Gan madanhmuc cho 25 tin tuyen dung mau
UPDATE vieclam SET madanhmuc = 8  WHERE mavieclam IN (1, 3, 6, 13, 16, 17, 21);
UPDATE vieclam SET madanhmuc = 6  WHERE mavieclam IN (2, 9, 14, 19);
UPDATE vieclam SET madanhmuc = 13 WHERE mavieclam IN (4, 20);
UPDATE vieclam SET madanhmuc = 7  WHERE mavieclam IN (5, 22, 25);
UPDATE vieclam SET madanhmuc = 10 WHERE mavieclam IN (7, 15, 18);
UPDATE vieclam SET madanhmuc = 11 WHERE mavieclam IN (8);
UPDATE vieclam SET madanhmuc = 12 WHERE mavieclam IN (10);
UPDATE vieclam SET madanhmuc = 9  WHERE mavieclam IN (11, 23);
UPDATE vieclam SET madanhmuc = 14 WHERE mavieclam IN (12);
UPDATE vieclam SET madanhmuc = 15 WHERE mavieclam IN (24);

-- Du lieu mau quan he 1-1 hosoungvien cho cac tai khoan ung vien (mavaitro = 3)
INSERT INTO hosoungvien (manguoidung, chucdanhmongmuon, sonamkinhnghiem, mucluongmongmuon, trangthaitimviec, gioithieubanthan)
SELECT
    ng.manguoidung,
    CASE
        WHEN ng.manguoidung = 4 THEN 'Senior Java Spring Boot Engineer'
        WHEN ng.manguoidung = 8 THEN 'Frontend React TypeScript Developer'
        WHEN ng.manguoidung = 9 THEN 'Backend Node.js & PostgreSQL Developer'
        ELSE 'Kỹ sư Phần mềm Công nghệ thông tin'
    END,
    CASE WHEN ng.manguoidung = 4 THEN 4 WHEN ng.manguoidung IN (8, 9) THEN 2 ELSE 1 END,
    CASE WHEN ng.manguoidung = 4 THEN 40000000 WHEN ng.manguoidung IN (8, 9) THEN 25000000 ELSE 18000000 END,
    'sansang',
    'Hồ sơ ứng viên mở rộng đồng bộ 1-1 với tài khoản người dùng.'
FROM nguoidung ng
WHERE ng.mavaitro = 3
ON CONFLICT (manguoidung) DO NOTHING;
