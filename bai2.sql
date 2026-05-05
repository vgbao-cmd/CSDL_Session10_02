CREATE DATABASE Session010;
USE Session010;

CREATE TABLE Patients (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Phone VARCHAR(20),
    Age INT,
    Address VARCHAR(255)
);

DELIMITER //

CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('Patient ', i),
            CONCAT('090', LPAD(i,7,'0')),
            FLOOR(RAND()*100),
            'Ho Chi Minh City'
        );

        SET i = i + 1;
    END WHILE;
END //

DELIMITER ;

CALL SeedPatients();

EXPLAIN SELECT * 
FROM Patients 
WHERE Phone = '0900000123';

CREATE INDEX idx_phone ON Patients(Phone);

EXPLAIN SELECT * 
FROM Patients 
WHERE Phone = '0900000123';

DROP INDEX idx_phone ON Patients;

SET @start = NOW();

INSERT INTO Patients (Full_Name, Phone, Age, Address)
VALUES 
('Test1','0909990001',25,'HN'),
('Test2','0909990002',25,'HN'),
('Test3','0909990003',25,'HN');
-- (lặp đủ 1000 dòng)

SET @end = NOW();

SELECT TIMESTAMPDIFF(MICROSECOND, @start, @end) AS Time_No_Index;

CREATE INDEX idx_phone ON Patients(Phone);

SET @start = NOW();
/*
Không có index → chỉ ghi dữ liệu vào bảng
Không cần cập nhật cấu trúc phụ

 → Nhanh
*/

INSERT INTO Patients (Full_Name, Phone, Age, Address)
VALUES 
('Test1','0908880001',25,'HN'),
('Test2','0908880002',25,'HN'),
('Test3','0908880003',25,'HN');
-- (lặp đủ 1000 dòng)

SET @end = NOW();

SELECT TIMESTAMPDIFF(MICROSECOND, @start, @end) AS Time_With_Index;
/*
DB phải:
Ghi dữ liệu vào bảng
Cập nhật thêm index tree

 → Tốn thời gian hơn
*/

/*
Patient_ID: khóa chính → định danh mỗi bệnh nhân
Phone: sẽ dùng để test tìm kiếm → rất quan trọng cho INDEX
Bảng này chưa có index ngoài primary key


WHILE: lặp 500.000 lần
Phone: tạo số điện thoại giả → đảm bảo unique tương đối
RAND(): tạo tuổi ngẫu nhiên

Giải thích EXPLAIN
Cột	Ý nghĩa
type = ALL	Quét toàn bộ bảng
rows ≈ 500000	Phải đọc gần hết dữ liệu

*/

/*
Ưu điểm của Index
Tăng tốc độ truy vấn dữ liệu
Đặc biệt hiệu quả với bảng lớn
Giảm số dòng cần quét
🔹 Nhược điểm
Làm chậm thao tác ghi:
INSERT
UPDATE
DELETE
Tốn thêm bộ nhớ

*/