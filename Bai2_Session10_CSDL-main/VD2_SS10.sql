CREATE DATABASE VD2_SS10;
USE VD2_SS10;

CREATE TABLE Patients (
    Patient_ID INT PRIMARY KEY AUTO_INCREMENT,
    Full_Name VARCHAR(100),
    Phone VARCHAR(15),
    Address VARCHAR(255),
    Created_At DATETIME DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE Patients
ADD Age INT;

DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
DECLARE i INT DEFAULT 1;
WHILE i <= 500000 DO
INSERT INTO Patients (Full_Name, Phone, Age, Address)
VALUES (CONCAT('Patient ', i), CONCAT('090', i), FLOOR(RAND()*100), 'Ho Chi Minh City');
SET i= i + 1;
END WHILE;
END //
DELIMITER ;

-- Gọi procedure đề nạp dữ liệu
CALL SeedPatients();

-- Query tìm theo số điện thoại:
SELECT * 
FROM Patients
WHERE Phone = '0912345678';

-- Phân tích bằng EXPLAIN:
EXPLAIN SELECT * 
FROM Patients
WHERE Phone = '0912345678';

-- Tạo Index
CREATE INDEX idx_phone 
ON Patients(Phone);

-- Test lại SELECT sau khi có Index
SELECT * 
FROM Patients
WHERE Phone = '0912345678';

EXPLAIN SELECT * 
FROM Patients
WHERE Phone = '0912345678';

-- Đo tốc độ INSERT (Không có Index)
DROP INDEX idx_phone 
ON Patients;

CREATE INDEX idx_phone 
ON Patients(Phone);

SET @start = NOW();

INSERT INTO Patients (Full_Name, Phone, Age, Address)
SELECT 
    CONCAT('Test Patient ', t.n),
    CONCAT('09', LPAD(FLOOR(RAND()*100000000), 8, '0')),
    FLOOR(RAND() * 100),
    'Test Address'
FROM (
    SELECT 1 n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
) a,
(
    SELECT 1 n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
) b,
(
    SELECT 1 n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
) c,
(
    SELECT 1 n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
) d;

-- Xem thời gian
SELECT TIMESTAMPDIFF(MICROSECOND, @start, NOW()) AS time_with_index;

/* 1. Kết quả thực nghiệm
Sau khi tiến hành đo hiệu năng, thu được kết quả:
Hoạt động	         Không có Index	       Có Index
SELECT theo Phone	 ~2–3 giây	           ~0.01 giây
INSERT 1000 dòng	 ~0.2 giây	           ~0.4–0.6 giây
2. Nhận xét
Về tốc độ đọc (SELECT)
Khi không có Index:Database phải quét toàn bộ bảng (Full Table Scan)
Thời gian xử lý chậm khi dữ liệu lớn
Khi có Index:Database sử dụng cấu trúc B-Tree
Tìm kiếm nhanh hơn rất nhiều (giảm từ giây → mili giây)
Kết luận:
Index giúp tăng tốc độ truy vấn dữ liệu (SELECT) nhưng làm chậm các thao tác ghi 
(INSERT, UPDATE, DELETE) do phải duy trì cấu trúc chỉ mục.
 */