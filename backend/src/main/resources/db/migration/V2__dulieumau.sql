INSERT INTO vaitro (mavaitro, tenvaitro, mota) VALUES
(1, 'quantrivien', 'Quản trị viên toàn hệ thống tuyển dụng'),
(2, 'nhatuyendung', 'Nhà tuyển dụng quản lý công ty và tin tuyển dụng'),
(3, 'ungvien', 'Ứng viên tìm kiếm việc làm và nộp hồ sơ');

INSERT INTO nguoidung (manguoidung, hovaten, email, matkhau, sodienthoai, mavaitro, trangthai, ngaytao, ngaycapnhat) VALUES
(1, 'Nguyễn Văn Quản Trị', 'quantri@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0901000001', 1, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '30 days', CURRENT_TIMESTAMP),
(2, 'Trần Thị Minh Thư', 'hrfpt@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0902000002', 2, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '25 days', CURRENT_TIMESTAMP),
(3, 'Lê Hoàng Nam', 'hrviettel@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0903000003', 2, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '24 days', CURRENT_TIMESTAMP),
(4, 'Phạm Quốc Bảo', 'ungvien@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0904000004', 3, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '20 days', CURRENT_TIMESTAMP),
(5, 'Nguyễn Ngọc Ánh', 'hrvng@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0905000005', 2, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '22 days', CURRENT_TIMESTAMP),
(6, 'Võ Minh Khang', 'hrmomo@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0906000006', 2, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '21 days', CURRENT_TIMESTAMP),
(7, 'Đoàn Thanh Hà', 'hrvnpay@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0907000007', 2, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '19 days', CURRENT_TIMESTAMP),
(8, 'Hoàng Gia Huy', 'ungvien2@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0908000008', 3, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '15 days', CURRENT_TIMESTAMP),
(9, 'Bùi Mai Linh', 'ungvien3@jobportal.vn', '$2a$10$xWc/h8PFOvhDH4ZtPEqZWev1pIRmkwYscljZF5fB78RDSuEOWvTba', '0909000009', 3, 'hoatdong', CURRENT_TIMESTAMP - INTERVAL '14 days', CURRENT_TIMESTAMP);

INSERT INTO congty (macongty, manguoidung, tencongty, masothue, quymo, diachi, thanhpho, trangweb, logo, gioithieu, trangthai, ngaytao, ngaycapnhat) VALUES
(1, 2, 'FPT Software', '0102100740', '10000+ nhân viên', 'Khu Công Nghệ Cao Hòa Lạc, Thạch Thất', 'Hà Nội', 'https://fptsoftware.com', 'https://ui-avatars.com/api/?name=FPT&background=2563EB&color=fff&bold=true', 'Công ty xuất khẩu phần mềm hàng đầu Việt Nam với mạng lưới toàn cầu và môi trường công nghệ hiện đại.', 'daduyet', CURRENT_TIMESTAMP - INTERVAL '24 days', CURRENT_TIMESTAMP),
(2, 3, 'Viettel Solutions', '0100109106', '5000+ nhân viên', 'Số 1 Trần Hữu Dực, Nam Từ Liêm', 'Hà Nội', 'https://solutions.viettel.vn', 'https://ui-avatars.com/api/?name=VTS&background=DC2626&color=fff&bold=true', 'Tổng công ty Giải pháp Doanh nghiệp Viettel tiên phong chuyển đổi số quốc gia, Cloud và AI.', 'daduyet', CURRENT_TIMESTAMP - INTERVAL '23 days', CURRENT_TIMESTAMP),
(3, 5, 'VNG Corporation', '0303490096', '3000+ nhân viên', 'Z06 Đường số 13, Tân Thuận Đông, Quận 7', 'TP. Hồ Chí Minh', 'https://www.vng.com.vn', 'https://ui-avatars.com/api/?name=VNG&background=EA580C&color=fff&bold=true', 'Tập đoàn công nghệ kỳ lân của Việt Nam với hệ sinh thái Zalo, Cloud và Thanh toán số.', 'daduyet', CURRENT_TIMESTAMP - INTERVAL '21 days', CURRENT_TIMESTAMP),
(4, 6, 'MoMo FinTech', '0312095252', '2000+ nhân viên', 'Phú Mỹ Hưng, Quận 7', 'TP. Hồ Chí Minh', 'https://momo.vn', 'https://ui-avatars.com/api/?name=MOMO&background=DB2777&color=fff&bold=true', 'Siêu ứng dụng tài chính hàng đầu phục vụ hơn 30 triệu người dùng với hệ thống Microservices chịu tải cao.', 'daduyet', CURRENT_TIMESTAMP - INTERVAL '20 days', CURRENT_TIMESTAMP),
(5, 7, 'VNPAY', '0102182292', '1500+ nhân viên', '22 Láng Hạ, Đống Đa', 'Hà Nội', 'https://vnpay.vn', 'https://ui-avatars.com/api/?name=VNP&background=0284C7&color=fff&bold=true', 'Doanh nghiệp thanh toán điện tử hàng đầu Việt Nam cung cấp hạ tầng VNPAY-QR và ngân hàng số.', 'daduyet', CURRENT_TIMESTAMP - INTERVAL '18 days', CURRENT_TIMESTAMP),
(6, 5, 'Techcombank Digital', '0100230800', '1000+ nhân viên', '119 Trần Duy Hưng, Cầu Giấy', 'Hà Nội', 'https://techcombank.com', 'https://ui-avatars.com/api/?name=TCB&background=0F172A&color=fff&bold=true', 'Khối công nghệ ngân hàng số đang trong quá trình xác minh hồ sơ doanh nghiệp.', 'choduyet', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP);

INSERT INTO kynang (makynang, tenkynang, nhomkynang) VALUES
(1, 'Java', 'Backend'),
(2, 'Spring Boot', 'Backend'),
(3, 'PostgreSQL', 'Database'),
(4, 'Elasticsearch', 'Database'),
(5, 'React', 'Frontend'),
(6, 'TypeScript', 'Frontend'),
(7, 'Docker', 'DevOps'),
(8, 'Kubernetes', 'DevOps'),
(9, 'Python', 'Backend'),
(10, 'Node.js', 'Backend'),
(11, 'AWS', 'Cloud'),
(12, 'Microservices', 'Architecture'),
(13, 'SQL', 'Database'),
(14, 'Tailwind CSS', 'Frontend'),
(15, 'Git', 'Tools');

INSERT INTO vieclam (mavieclam, macongty, manguoidang, tieude, mota, yeucau, quyenloi, luongtoithieu, luongtoida, diadiem, capbac, hinhthuclamviec, soluongtuyen, hannop, trangthai, ngaytao, ngaycapnhat) VALUES
(1, 1, 2, 'Lập trình viên Java Spring Boot Senior', 'Phát triển hệ thống ngân hàng số và nền tảng tài chính quy mô lớn bằng Java 21, Spring Boot, PostgreSQL và Elasticsearch.', 'Từ 4 năm kinh nghiệm Java, thành thạo Spring Boot, JPA, tối ưu truy vấn SQL và hệ thống phân tán.', 'Thưởng lương tháng 13-15, bảo hiểm cao cấp FPT Care, làm việc kết hợp linh hoạt.', 32000000, 50000000, 'Hà Nội', 'senior', 'toanthoigian', 4, CURRENT_DATE + INTERVAL '30 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '12 days', CURRENT_TIMESTAMP),
(2, 1, 2, 'Kỹ sư Frontend React TypeScript', 'Xây dựng giao diện quản trị dữ liệu lớn và cổng thông tin khách hàng với React 18, TypeScript và Tailwind CSS.', 'Từ 2 năm kinh nghiệm ReactJS, am hiểu TypeScript, tối ưu hiệu năng trình duyệt.', 'Được đào tạo AWS/Azure miễn phí, xét tăng lương 2 lần/năm.', 20000000, 32000000, 'Đà Nẵng', 'middle', 'toanthoigian', 3, CURRENT_DATE + INTERVAL '25 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '11 days', CURRENT_TIMESTAMP),
(3, 1, 2, 'Lập trình viên Java Fresher', 'Tham gia dự án phát triển phần mềm cho thị trường Nhật Bản và Châu Âu dưới sự hướng dẫn của Tech Lead.', 'Sinh viên mới tốt nghiệp hoặc dưới 1 năm kinh nghiệm Java, nắm vững OOP, SQL và Git.', 'Trợ cấp đào tạo hấp dẫn, lộ trình thăng tiến rõ ràng sau 6 tháng.', 10000000, 15000000, 'Hà Nội', 'fresher', 'toanthoigian', 8, CURRENT_DATE + INTERVAL '20 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '10 days', CURRENT_TIMESTAMP),
(4, 1, 2, 'Kỹ sư DevOps Docker Kubernetes', 'Quản trị hạ tầng CI/CD, vận hành cụm Kubernetes và hệ thống giám sát cho các dự án Enterprise.', 'Kinh nghiệm từ 2 năm với Docker, Kubernetes, Linux và cloud AWS.', 'Phụ cấp chứng chỉ quốc tế, máy tính cấu hình mạnh.', 26000000, 42000000, 'TP. Hồ Chí Minh', 'middle', 'ketnoi', 2, CURRENT_DATE + INTERVAL '28 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '9 days', CURRENT_TIMESTAMP),
(5, 1, 2, 'Thực tập sinh Phát triển Web Fullstack', 'Hỗ trợ nhóm dự án xây dựng API Spring Boot và giao diện React cho nền tảng nội bộ.', 'Sinh viên năm cuối ngành CNTT, có kiến thức cơ bản Java hoặc TypeScript.', 'Hỗ trợ thực tập 5-7 triệu/tháng, cơ hội trở thành nhân viên chính thức.', 5000000, 8000000, 'Đà Nẵng', 'thuctapsinh', 'banthoigian', 5, CURRENT_DATE + INTERVAL '15 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP),
(6, 2, 3, 'Chuyên gia Kiến trúc Microservices Java', 'Thiết kế kiến trúc hệ thống viễn thông và thành phố thông minh chịu tải hàng chục nghìn yêu cầu/giây.', 'Từ 5 năm kinh nghiệm Java, Microservices, PostgreSQL, Elasticsearch, Kafka.', 'Thu nhập cạnh tranh hàng đầu, thưởng dự án lớn.', 40000000, 65000000, 'Hà Nội', 'truongnhom', 'toanthoigian', 2, CURRENT_DATE + INTERVAL '35 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '12 days', CURRENT_TIMESTAMP),
(7, 2, 3, 'Kỹ sư Dữ liệu và Tìm kiếm Elasticsearch', 'Xây dựng pipeline đồng bộ dữ liệu thời gian thực từ PostgreSQL sang Elasticsearch, tối ưu phân tích tiếng Việt.', 'Thành thạo Elasticsearch, SQL, PostgreSQL và Java hoặc Python.', 'Chế độ đãi ngộ hấp dẫn, bảo hiểm sức khỏe gia đình.', 28000000, 45000000, 'Hà Nội', 'senior', 'toanthoigian', 2, CURRENT_DATE + INTERVAL '27 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '10 days', CURRENT_TIMESTAMP),
(8, 2, 3, 'Lập trình viên Python AI Backend', 'Phát triển dịch vụ suy luận AI và API xử lý dữ liệu lớn cho khối doanh nghiệp Viettel.', 'Từ 2 năm Python, quen thuộc Docker, PostgreSQL và API RESTful.', 'Môi trường nghiên cứu chuyên sâu, thiết bị GPU mạnh mẽ.', 22000000, 36000000, 'Hà Nội', 'middle', 'toanthoigian', 3, CURRENT_DATE + INTERVAL '22 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '9 days', CURRENT_TIMESTAMP),
(9, 2, 3, 'Lập trình viên Frontend Junior React', 'Phát triển các dashboard giám sát hạ tầng và báo cáo thống kê chuyên sâu.', '1-2 năm kinh nghiệm React, TypeScript, biết sử dụng thư viện biểu đồ.', 'Đóng BHXH đầy đủ lương, nghỉ mát hằng năm.', 14000000, 22000000, 'Hải Phòng', 'junior', 'toanthoigian', 3, CURRENT_DATE + INTERVAL '19 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP),
(10, 2, 3, 'Kỹ sư Quản trị Cơ sở dữ liệu PostgreSQL', 'Tối ưu chỉ mục, phân vùng bảng lớn, đảm bảo sao lưu phục hồi và tính sẵn sàng cao cho PostgreSQL.', 'Kinh nghiệm chuyên sâu PostgreSQL, tối ưu SQL, replication.', 'Phụ cấp trực hệ thống và thưởng quý.', 25000000, 40000000, 'Hà Nội', 'senior', 'toanthoigian', 1, CURRENT_DATE + INTERVAL '30 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP),
(11, 3, 5, 'Lập trình viên Backend Node.js TypeScript', 'Xây dựng các dịch vụ mạng xã hội và ứng dụng thời gian thực với hàng triệu người dùng đồng thời.', 'Kinh nghiệm Node.js, TypeScript, PostgreSQL, Docker.', 'Làm việc tại VNG Campus Quận 7 với đầy đủ tiện ích.', 22000000, 38000000, 'TP. Hồ Chí Minh', 'middle', 'toanthoigian', 4, CURRENT_DATE + INTERVAL '24 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '11 days', CURRENT_TIMESTAMP),
(12, 3, 5, 'Kỹ sư Cloud AWS Kubernetes Senior', 'Thiết kế hạ tầng Cloud tự động hóa trên AWS và cụm Kubernetes quy mô lớn.', 'Từ 3 năm kinh nghiệm AWS, Kubernetes, Docker, GitOps.', 'Lương net hấp dẫn, thưởng cổ phiếu ESOP.', 35000000, 55000000, 'TP. Hồ Chí Minh', 'senior', 'ketnoi', 2, CURRENT_DATE + INTERVAL '29 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '9 days', CURRENT_TIMESTAMP),
(13, 3, 5, 'Lập trình viên Java Backend Junior', 'Tham gia phát triển cổng thanh toán và dịch vụ đồng bộ dữ liệu cho hệ sinh thái VNG.', '1 năm kinh nghiệm Java, Spring Boot, SQL và Git.', 'Bữa trưa miễn phí, phòng gym và yoga tại văn phòng.', 15000000, 24000000, 'TP. Hồ Chí Minh', 'junior', 'toanthoigian', 4, CURRENT_DATE + INTERVAL '21 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP),
(14, 3, 5, 'Lập trình viên React Tailwind UI Engineer', 'Thiết kế và lập trình hệ thống Design System thống nhất cho các sản phẩm của VNG.', 'Thành thạo React, TypeScript, Tailwind CSS và khả năng thiết kế giao diện tinh tế.', 'Làm việc từ xa 2 ngày/tuần, trang bị MacBook Pro.', 20000000, 34000000, 'TP. Hồ Chí Minh', 'middle', 'tuxa', 2, CURRENT_DATE + INTERVAL '26 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '6 days', CURRENT_TIMESTAMP),
(15, 3, 5, 'Thực tập sinh Kỹ sư Dữ liệu SQL Python', 'Hỗ trợ phân tích hành vi người dùng và xây dựng báo cáo dữ liệu với Python và PostgreSQL.', 'Nắm vững SQL, cơ bản Python và tư duy phân tích.', 'Trợ cấp 7 triệu/tháng, có mentor hướng dẫn 1-1.', 6000000, 9000000, 'TP. Hồ Chí Minh', 'thuctapsinh', 'toanthoigian', 4, CURRENT_DATE + INTERVAL '14 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP),
(16, 4, 6, 'Trưởng nhóm Kỹ thuật Java Microservices', 'Dẫn dắt nhóm 10 kỹ sư phát triển lõi thanh toán siêu ứng dụng MoMo với độ tin cậy 99.99%.', 'Từ 5 năm kinh nghiệm Java, Spring Boot, Microservices, PostgreSQL.', 'Thu nhập cao kèm gói ESOP và thưởng hiệu suất.', 45000000, 75000000, 'TP. Hồ Chí Minh', 'truongnhom', 'toanthoigian', 1, CURRENT_DATE + INTERVAL '32 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '10 days', CURRENT_TIMESTAMP),
(17, 4, 6, 'Lập trình viên Backend Java FinTech', 'Phát triển tính năng ví điện tử, chuyển tiền và tín dụng tiêu dùng.', 'Từ 2 năm kinh nghiệm Java, Spring Boot, SQL và thiết kế API an toàn.', 'Môi trường năng động, nghỉ phép 18 ngày/năm.', 24000000, 40000000, 'TP. Hồ Chí Minh', 'middle', 'toanthoigian', 5, CURRENT_DATE + INTERVAL '25 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP),
(18, 4, 6, 'Kỹ sư Tìm kiếm và Gợi ý Elasticsearch', 'Tối ưu công cụ tìm kiếm dịch vụ, ưu đãi và đối tác cho 30 triệu người dùng MoMo.', 'Kinh nghiệm thực chiến Elasticsearch, Java hoặc Python, xử lý dữ liệu tiếng Việt.', 'Thưởng tết 2-4 tháng lương, bảo hiểm cao cấp.', 30000000, 48000000, 'TP. Hồ Chí Minh', 'senior', 'ketnoi', 2, CURRENT_DATE + INTERVAL '23 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '6 days', CURRENT_TIMESTAMP),
(19, 4, 6, 'Lập trình viên Frontend React Remote', 'Phát triển cổng đối tác doanh nghiệp và công cụ phân tích giao dịch.', 'Từ 2 năm React, TypeScript, Tailwind CSS, làm việc độc lập tốt.', 'Làm việc từ xa toàn phần, hỗ trợ chi phí trang bị góc làm việc.', 22000000, 35000000, 'Cần Thơ', 'middle', 'tuxa', 2, CURRENT_DATE + INTERVAL '28 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP),
(20, 4, 6, 'Kỹ sư Tự động hóa Cloud AWS Docker', 'Xây dựng hạ tầng tự động mở rộng cho các chiến dịch khuyến mãi lớn của MoMo.', 'Từ 2 năm AWS, Docker, Kubernetes, Linux.', 'Chế độ đãi ngộ vượt trội và du lịch công ty hằng năm.', 26000000, 42000000, 'TP. Hồ Chí Minh', 'middle', 'toanthoigian', 2, CURRENT_DATE + INTERVAL '20 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP),
(21, 5, 7, 'Lập trình viên Java Core Thanh toán', 'Xây dựng hệ thống xử lý giao dịch VNPAY-QR và kết nối cổng thanh toán liên ngân hàng.', 'Từ 3 năm kinh nghiệm Java, Spring Boot, PostgreSQL, am hiểu giao dịch phân tán.', 'Thưởng thành tích hằng quý, môi trường ổn định.', 28000000, 46000000, 'Hà Nội', 'senior', 'toanthoigian', 3, CURRENT_DATE + INTERVAL '29 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '9 days', CURRENT_TIMESTAMP),
(22, 5, 7, 'Lập trình viên Fullstack Java React', 'Phát triển hệ thống quản trị đối soát giao dịch và báo cáo cho ngân hàng đối tác.', 'Kinh nghiệm Java Spring Boot, React TypeScript, SQL.', 'Tăng lương định kỳ hằng năm, hỗ trợ ăn trưa và gửi xe.', 19000000, 32000000, 'Hà Nội', 'middle', 'toanthoigian', 3, CURRENT_DATE + INTERVAL '24 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP),
(23, 5, 7, 'Lập trình viên Node.js Fresher', 'Tham gia xây dựng các microservice hỗ trợ tiện ích đặt vé và thương mại điện tử.', 'Nắm vững JavaScript/Node.js, Git, có kiến thức cơ bản SQL.', 'Đào tạo bài bản, thưởng các ngày lễ lớn.', 11000000, 16000000, 'Đà Nẵng', 'fresher', 'toanthoigian', 4, CURRENT_DATE + INTERVAL '18 days', 'dangtuyen', CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP),
(24, 1, 2, 'Kỹ sư Bảo mật Ứng dụng Java Cloud', 'Rà soát bảo mật hệ thống API, thực hiện DevSecOps cho các dự án ngân hàng Châu Âu.', 'Kinh nghiệm Java, Docker, AWS, hiểu biết OWASP Top 10.', 'Lương cao, môi trường quốc tế.', 30000000, 48000000, 'Hà Nội', 'senior', 'toanthoigian', 2, CURRENT_DATE + INTERVAL '25 days', 'choduyet', CURRENT_TIMESTAMP - INTERVAL '1 days', CURRENT_TIMESTAMP),
(25, 2, 3, 'Lập trình viên Fullstack TypeScript PostgreSQL', 'Xây dựng nền tảng quản trị dự án chuyển đổi số cho khối doanh nghiệp.', 'Thành thạo TypeScript, React, Node.js, PostgreSQL.', 'Chế độ đầy đủ, làm việc linh hoạt.', 21000000, 33000000, 'TP. Hồ Chí Minh', 'middle', 'ketnoi', 2, CURRENT_DATE + INTERVAL '21 days', 'choduyet', CURRENT_TIMESTAMP - INTERVAL '1 days', CURRENT_TIMESTAMP);

INSERT INTO vieclamkynang (mavieclam, makynang) VALUES
(1, 1), (1, 2), (1, 3), (1, 4),
(2, 5), (2, 6), (2, 14), (2, 15),
(3, 1), (3, 2), (3, 13), (3, 15),
(4, 7), (4, 8), (4, 11), (4, 15),
(5, 1), (5, 5), (5, 13), (5, 15),
(6, 1), (6, 2), (6, 12), (6, 3),
(7, 4), (7, 3), (7, 1), (7, 13),
(8, 9), (8, 3), (8, 7), (8, 15),
(9, 5), (9, 6), (9, 14),
(10, 3), (10, 13), (10, 7),
(11, 10), (11, 6), (11, 3), (11, 7),
(12, 11), (12, 8), (12, 7), (12, 15),
(13, 1), (13, 2), (13, 13), (13, 15),
(14, 5), (14, 6), (14, 14),
(15, 13), (15, 9), (15, 3),
(16, 1), (16, 2), (16, 12), (16, 3),
(17, 1), (17, 2), (17, 3), (17, 13),
(18, 4), (18, 1), (18, 9), (18, 12),
(19, 5), (19, 6), (19, 14),
(20, 11), (20, 7), (20, 8),
(21, 1), (21, 2), (21, 3), (21, 12),
(22, 1), (22, 2), (22, 5), (22, 6),
(23, 10), (23, 13), (23, 15),
(24, 1), (24, 7), (24, 11),
(25, 6), (25, 5), (25, 10), (25, 3);

INSERT INTO hosocv (mahosocv, manguoidung, tieudecv, duongdancv, tomtat, kynangcanhan, kinhnghiem, macdinh, ngaytao) VALUES
(1, 4, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', '4 năm kinh nghiệm xây dựng hệ thống Backend Java Spring Boot, PostgreSQL, Elasticsearch và Docker.', 'Java, Spring Boot, PostgreSQL, Elasticsearch, Docker, Microservices', '2022-2026: Senior Backend tại Công ty Phần mềm ABC; 2020-2022: Java Developer tại XYZ.', TRUE, CURRENT_TIMESTAMP - INTERVAL '15 days'),
(2, 4, 'CV Fullstack Java React - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-fullstack.pdf', 'Hồ sơ chuyên cho vị trí Fullstack Java Spring Boot kết hợp React TypeScript và Tailwind CSS.', 'Java, Spring Boot, React, TypeScript, Tailwind CSS, SQL', 'Tham gia 3 dự án thương mại điện tử và hệ thống quản trị doanh nghiệp.', FALSE, CURRENT_TIMESTAMP - INTERVAL '10 days'),
(3, 8, 'CV Frontend React TypeScript - Hoàng Gia Huy', 'https://storage.jobportal.vn/cv/hoang-gia-huy-frontend.pdf', '3 năm kinh nghiệm React 18, TypeScript, Tailwind CSS và tối ưu giao diện.', 'React, TypeScript, Tailwind CSS, Git', '2023-2026: Frontend Developer tại Studio Số.', TRUE, CURRENT_TIMESTAMP - INTERVAL '12 days'),
(4, 9, 'CV Backend Node.js & SQL - Bùi Mai Linh', 'https://storage.jobportal.vn/cv/bui-mai-linh-backend.pdf', '2 năm kinh nghiệm Node.js, PostgreSQL, Docker và xây dựng REST API.', 'Node.js, PostgreSQL, Docker, SQL, Git', '2024-2026: Backend Developer tại Startup FinTech.', TRUE, CURRENT_TIMESTAMP - INTERVAL '11 days');

INSERT INTO donungtuyen (madonungtuyen, mavieclam, manguoidung, mahosocv, tieudecv, duongdancv, thugioithieu, trangthai, ghichunhatuyendung, ngaytao, ngaycapnhat) VALUES
(1, 1, 4, 1, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', 'Tôi có 4 năm kinh nghiệm Java Spring Boot và PostgreSQL, rất mong được đóng góp cho FPT Software.', 'phongvan', 'Ứng viên phù hợp kỹ thuật, đã hẹn phỏng vấn vòng 1.', CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
(2, 6, 4, 1, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', 'Mong muốn thử sức ở kiến trúc Microservices chịu tải cao tại Viettel Solutions.', 'daxem', 'Hồ sơ đạt yêu cầu cơ bản, chờ xếp lịch đánh giá kiến trúc.', CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
(3, 17, 4, 1, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', 'Tôi quan tâm đến lĩnh vực FinTech và thanh toán tại MoMo.', 'denghi', 'Đã qua 2 vòng phỏng vấn, gửi thư đề nghị nhận việc.', CURRENT_TIMESTAMP - INTERVAL '6 days', CURRENT_TIMESTAMP - INTERVAL '1 days'),
(4, 21, 4, 1, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', 'Kinh nghiệm xử lý giao dịch và PostgreSQL tối ưu cho cổng thanh toán VNPAY.', 'danop', NULL, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(5, 22, 4, 2, 'CV Fullstack Java React - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-fullstack.pdf', 'Có thể đảm nhiệm cả Backend Java và Frontend React TypeScript.', 'trungtuyen', 'Ứng viên đã xác nhận nhận việc.', CURRENT_TIMESTAMP - INTERVAL '9 days', CURRENT_TIMESTAMP - INTERVAL '1 days'),
(6, 2, 8, 3, 'CV Frontend React TypeScript - Hoàng Gia Huy', 'https://storage.jobportal.vn/cv/hoang-gia-huy-frontend.pdf', 'Mong muốn đóng góp kinh nghiệm React và Tailwind CSS tại Đà Nẵng.', 'phongvan', 'Hẹn phỏng vấn trực tuyến với Tech Lead Frontend.', CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(7, 9, 8, 3, 'CV Frontend React TypeScript - Hoàng Gia Huy', 'https://storage.jobportal.vn/cv/hoang-gia-huy-frontend.pdf', 'Ứng tuyển vị trí Frontend React tại Hải Phòng.', 'daxem', 'Đang xem xét kinh nghiệm biểu đồ dữ liệu.', CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
(8, 14, 8, 3, 'CV Frontend React TypeScript - Hoàng Gia Huy', 'https://storage.jobportal.vn/cv/hoang-gia-huy-frontend.pdf', 'Yêu thích Design System và làm việc từ xa tại VNG.', 'trungtuyen', 'Hoàn tất phỏng vấn và chốt thư mời nhận việc.', CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(9, 19, 8, 3, 'CV Frontend React TypeScript - Hoàng Gia Huy', 'https://storage.jobportal.vn/cv/hoang-gia-huy-frontend.pdf', 'Sẵn sàng làm việc từ xa cho đội ngũ MoMo.', 'danop', NULL, CURRENT_TIMESTAMP - INTERVAL '1 days', CURRENT_TIMESTAMP - INTERVAL '1 days'),
(10, 11, 9, 4, 'CV Backend Node.js & SQL - Bùi Mai Linh', 'https://storage.jobportal.vn/cv/bui-mai-linh-backend.pdf', 'Có kinh nghiệm Node.js và PostgreSQL chịu tải tốt.', 'phongvan', 'Mời phỏng vấn vòng kỹ thuật.', CURRENT_TIMESTAMP - INTERVAL '6 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
(11, 23, 9, 4, 'CV Backend Node.js & SQL - Bùi Mai Linh', 'https://storage.jobportal.vn/cv/bui-mai-linh-backend.pdf', 'Mong muốn làm việc tại Đà Nẵng với vị trí Node.js.', 'tuchoi', 'Mức lương kỳ vọng vượt ngân sách vị trí Fresher.', CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
(12, 7, 4, 1, 'CV Java Spring Boot Senior - Phạm Quốc Bảo', 'https://storage.jobportal.vn/cv/pham-quoc-bao-java-senior.pdf', 'Có kinh nghiệm thiết kế chỉ mục Elasticsearch và đồng bộ Outbox.', 'danop', NULL, CURRENT_TIMESTAMP - INTERVAL '0 days', CURRENT_TIMESTAMP - INTERVAL '0 days');

INSERT INTO lichsutrangthai (madonungtuyen, trangthaicu, trangthaimoi, ghichu, nguoicapnhat, ngaytao) VALUES
(1, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '8 days'),
(1, 'danop', 'daxem', 'Nhà tuyển dụng đã mở xem CV', 2, CURRENT_TIMESTAMP - INTERVAL '6 days'),
(1, 'daxem', 'phongvan', 'Đặt lịch phỏng vấn vòng kỹ thuật', 2, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(2, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '7 days'),
(2, 'danop', 'daxem', 'Bộ phận nhân sự đã xem hồ sơ', 3, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(3, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '6 days'),
(3, 'danop', 'daxem', 'Đã tiếp nhận và đánh giá CV', 6, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(3, 'daxem', 'phongvan', 'Phỏng vấn chuyên môn cùng Engineering Manager', 6, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(3, 'phongvan', 'denghi', 'Gửi thư mời nhận việc chính thức', 6, CURRENT_TIMESTAMP - INTERVAL '1 days'),
(4, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(5, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '9 days'),
(5, 'danop', 'daxem', 'Đã xem hồ sơ', 7, CURRENT_TIMESTAMP - INTERVAL '7 days'),
(5, 'daxem', 'phongvan', 'Phỏng vấn kỹ thuật Fullstack', 7, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(5, 'phongvan', 'denghi', 'Gửi thư đề nghị', 7, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(5, 'denghi', 'trungtuyen', 'Ứng viên đã đồng ý nhận việc', 7, CURRENT_TIMESTAMP - INTERVAL '1 days'),
(6, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 8, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(6, 'danop', 'daxem', 'Đã xem CV', 2, CURRENT_TIMESTAMP - INTERVAL '4 days'),
(6, 'daxem', 'phongvan', 'Lên lịch phỏng vấn trực tuyến', 2, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(7, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 8, CURRENT_TIMESTAMP - INTERVAL '4 days'),
(7, 'danop', 'daxem', 'Nhà tuyển dụng đang đánh giá hồ sơ', 3, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(8, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 8, CURRENT_TIMESTAMP - INTERVAL '7 days'),
(8, 'danop', 'daxem', 'Đã xem hồ sơ', 5, CURRENT_TIMESTAMP - INTERVAL '6 days'),
(8, 'daxem', 'phongvan', 'Phỏng vấn nhóm Design System', 5, CURRENT_TIMESTAMP - INTERVAL '4 days'),
(8, 'phongvan', 'denghi', 'Gửi thư mời nhận việc chính thức', 5, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(8, 'denghi', 'trungtuyen', 'Đã ký hợp đồng thử việc', 5, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(9, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 8, CURRENT_TIMESTAMP - INTERVAL '1 days'),
(10, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 9, CURRENT_TIMESTAMP - INTERVAL '6 days'),
(10, 'danop', 'daxem', 'Đã xem CV', 5, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(10, 'daxem', 'phongvan', 'Mời phỏng vấn vòng 1', 5, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(11, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 9, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(11, 'danop', 'daxem', 'Đã xem hồ sơ', 7, CURRENT_TIMESTAMP - INTERVAL '4 days'),
(11, 'daxem', 'tuchoi', 'Chưa phù hợp ngân sách vị trí', 7, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(12, NULL, 'danop', 'Ứng viên nộp hồ sơ trực tuyến', 4, CURRENT_TIMESTAMP - INTERVAL '0 days');

INSERT INTO lichphongvan (malichphongvan, madonungtuyen, thoigian, diadiem, hinhthuc, duongdanphonghop, ghichu, trangthai, ngaytao) VALUES
(1, 1, CURRENT_TIMESTAMP + INTERVAL '2 days', 'Phòng họp Google Meet / FPT Tower', 'tructuyen', 'https://meet.google.com/fpt-java-senior-01', 'Chuẩn bị kiến thức Spring Boot, Transaction và tối ưu SQL.', 'dalenlich', CURRENT_TIMESTAMP - INTERVAL '3 days'),
(2, 6, CURRENT_TIMESTAMP + INTERVAL '3 days', 'Phòng họp Zoom - FPT Đà Nẵng', 'tructuyen', 'https://zoom.us/j/9988776655', 'Trao đổi kinh nghiệm React 18 và TypeScript.', 'dalenlich', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(3, 10, CURRENT_TIMESTAMP + INTERVAL '4 days', 'VNG Campus, Quận 7, TP. Hồ Chí Minh', 'tructiep', NULL, 'Mang theo laptop để trao đổi code trực tiếp cùng nhóm Backend.', 'dalenlich', CURRENT_TIMESTAMP - INTERVAL '3 days');

INSERT INTO viecdaluu (manguoidung, mavieclam, ngaytao) VALUES
(4, 1, CURRENT_TIMESTAMP - INTERVAL '8 days'),
(4, 7, CURRENT_TIMESTAMP - INTERVAL '4 days'),
(4, 16, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(8, 2, CURRENT_TIMESTAMP - INTERVAL '5 days'),
(8, 14, CURRENT_TIMESTAMP - INTERVAL '7 days');

INSERT INTO thongbao (mathongbao, manguoidung, tieude, noidung, loai, dadoc, ngaytao) VALUES
(1, 4, 'Lịch phỏng vấn mới từ FPT Software', 'Bạn đã được đặt lịch phỏng vấn cho vị trí Lập trình viên Java Spring Boot Senior.', 'phongvan', FALSE, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(2, 4, 'Thư mời nhận việc từ MoMo FinTech', 'Chúc mừng! Hồ sơ ứng tuyển vị trí Lập trình viên Backend Java FinTech đã chuyển sang trạng thái đề nghị nhận việc.', 'trangthaidon', FALSE, CURRENT_TIMESTAMP - INTERVAL '1 days'),
(3, 2, 'Có ứng viên mới nộp hồ sơ', 'Phạm Quốc Bảo đã ứng tuyển vào vị trí Lập trình viên Java Spring Boot Senior.', 'ungtuyenmoi', TRUE, CURRENT_TIMESTAMP - INTERVAL '8 days'),
(4, 3, 'Có ứng viên mới nộp hồ sơ', 'Phạm Quốc Bảo đã ứng tuyển vào vị trí Kỹ sư Dữ liệu và Tìm kiếm Elasticsearch.', 'ungtuyenmoi', FALSE, CURRENT_TIMESTAMP - INTERVAL '0 days');

INSERT INTO sukienoutbox (loaidoituong, madoituong, loaisukien, dulieu, trangthai, solanthulai, ngaytao)
SELECT 'vieclam', mavieclam, 'taomoi', '{"nguon":"dulieumau"}', 'choxuly', 0, CURRENT_TIMESTAMP
FROM vieclam
ORDER BY mavieclam;

SELECT setval('vaitro_mavaitro_seq', (SELECT COALESCE(MAX(mavaitro), 1) FROM vaitro));
SELECT setval('nguoidung_manguoidung_seq', (SELECT COALESCE(MAX(manguoidung), 1) FROM nguoidung));
SELECT setval('congty_macongty_seq', (SELECT COALESCE(MAX(macongty), 1) FROM congty));
SELECT setval('vieclam_mavieclam_seq', (SELECT COALESCE(MAX(mavieclam), 1) FROM vieclam));
SELECT setval('kynang_makynang_seq', (SELECT COALESCE(MAX(makynang), 1) FROM kynang));
SELECT setval('hosocv_mahosocv_seq', (SELECT COALESCE(MAX(mahosocv), 1) FROM hosocv));
SELECT setval('donungtuyen_madonungtuyen_seq', (SELECT COALESCE(MAX(madonungtuyen), 1) FROM donungtuyen));
SELECT setval('lichsutrangthai_malichsu_seq', (SELECT COALESCE(MAX(malichsu), 1) FROM lichsutrangthai));
SELECT setval('lichphongvan_malichphongvan_seq', (SELECT COALESCE(MAX(malichphongvan), 1) FROM lichphongvan));
SELECT setval('thongbao_mathongbao_seq', (SELECT COALESCE(MAX(mathongbao), 1) FROM thongbao));
SELECT setval('sukienoutbox_masukien_seq', (SELECT COALESCE(MAX(masukien), 1) FROM sukienoutbox));
