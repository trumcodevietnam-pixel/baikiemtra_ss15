CREATE DATABASE baikiemtra_ss15;
USE baikiemtra_ss15;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY(student_id, subject_id),
    FOREIGN KEY(student_id) REFERENCES students(student_id),
    FOREIGN KEY(subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(student_id) REFERENCES students(student_id)
);
/*
Câu 1 (Trigger - 20đ): Nhà trường yêu cầu điểm số (score) nhập vào hệ thống
phải luôn hợp lệ (từ 0 đến 10). Hãy viết một Trigger có tên tg_check_score
chạy trước khi thêm (BEFORE INSERT) dữ liệu vào bảng grades.
○ Nếu người dùng nhập score < 0 thì tự động gán về 0.
○ Nếu người dùng nhập score > 10 thì tự động gán về 10.
*/
DELIMITER $$

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    END IF;
    IF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END $$
DELIMITER ;

/*
 Câu 2 (Transaction - 20đ): Viết một đoạn script sử dụng Transaction để thêm
một sinh viên mới. Yêu cầu đảm bảo tính trọn vẹn "All or Nothing" của dữ
liệu:
○ Bắt đầu Transaction.
○ Thêm sinh viên mới vào bảng students: student_id = 'SV02', full_name
= 'Ha Bich Ngoc'.
○ Cập nhật nợ học phí (total_debt) cho sinh viên này là 5,000,000.
○ Xác nhận (COMMIT) Transaction
*/
DELIMITER ;

START TRANSACTION;
INSERT INTO students(student_id, full_name)
VALUES('SV02','Ha Bich Ngoc');
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';
COMMIT;

/*
● Câu 3 (Trigger - 15đ): Để chống tiêu cực trong thi cử, mọi hành động sửa đổi
điểm số cần được ghi lại. Hãy viết Trigger tên tg_log_grade_update chạy sau
khi cập nhật (AFTER UPDATE) trên bảng grades.
○ Yêu cầu: Khi điểm số thay đổi, hãy tự động chèn một dòng vào bảng
grade_log với các thông tin: student_id, old_score (lấy từ OLD),
new_score (lấy từ NEW), và change_date là thời gian hiện tại (NOW()).
*/
DELIMITER $$

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    INSERT INTO grade_log(student_id,old_score,new_score,change_date)
    VALUES(OLD.student_id,OLD.score,NEW.score,NOW());
END $$

DELIMITER ;

/*
● Câu 4 (Transaction & Procedure cơ bản - 15đ): Viết một Stored Procedure
đơn giản tên sp_pay_tuition thực hiện việc đóng học phí cho sinh viên 'SV01'
với số tiền 2,000,000.
○ Bắt đầu Transaction.
○ Trừ 2,000,000 trong cột total_debt của bảng students (student_id =
'SV01').
○ Kiểm tra logic: Nếu sau khi trừ, total_debt < 0, hãy ROLLBACK để
hủy bỏ. Ngược lại, hãy COMMIT.
*/
DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_pay_tuition(
    IN s_student_id VARCHAR(5),
    IN tuition DECIMAL(10,2)
)
BEGIN
    DECLARE current_debt DECIMAL(10,2);
    START TRANSACTION;
    UPDATE students
    SET total_debt = total_debt - tuition
    WHERE student_id = s_student_id;
    
    SELECT total_debt
    INTO current_debt
    FROM students
    WHERE student_id = s_student_id;
    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END $$
DELIMITER ;
/*
Câu 5 (Trigger nâng cao - 30đ): Viết Trigger tên tg_prevent_pass_update.
○ Quy tắc nghiệp vụ: Sinh viên đã qua môn (Điểm cũ >= 4.0) thì không
được phép sửa điểm nữa để đảm bảo tính minh bạch.
○ Yêu cầu: Viết trigger BEFORE UPDATE trên bảng grades. Nếu điểm
cũ (OLD.score) >= 4.0, hãy hủy thao tác cập nhật bằng cách phát sinh
lỗi (Sử dụng SIGNAL SQLSTATE với thông báo lỗi tùy ý)
*/
DELIMITER $$

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sinh vien da qua mon khong duoc sua diem';
    END IF;
END $$
DELIMITER ;
INSERT INTO students
VALUES
('SV01','Nguyen Van A',7000000);

INSERT INTO subjects
VALUES
('MH01','Database',3);

INSERT INTO grades
VALUES
('SV01','MH01',8);
CALL sp_pay_tuition('SV01',2000000);
SELECT * FROM students;
SELECT * FROM grades;
SELECT * FROM grade_log;




