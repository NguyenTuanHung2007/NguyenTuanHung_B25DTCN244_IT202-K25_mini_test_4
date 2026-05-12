DROP DATABASE IF EXISTS db_minitest_4;
CREATE DATABASE db_minitest_4;
USE db_minitest_4;

CREATE TABLE Students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK(credits > 0)
);

CREATE TABLE Grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK(score BETWEEN 0 AND 10),
    PRIMARY KEY(student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (subject_id) REFERENCES Subjects(subject_id)
);

CREATE TABLE Grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

INSERT INTO Students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyễn Văn An', 5000000.00),
('SV02', 'Trần Thị Bích', 0.00),
('SV03', 'Lê Hoàng Nam', 12000000.00),
('SV04', 'Phạm Minh Đức', 0.00),
('SV05', 'Vũ Thùy Linh', 2500000.00);

INSERT INTO Subjects (subject_id, subject_name, credits) VALUES
('SUB01', 'Toán Cao Cấp', 3),
('SUB02', 'Cơ Sở Dữ Liệu', 4),
('SUB03', 'Lập Trình Java', 4),
('SUB04', 'Tiếng Anh Chuyên Ngành', 2),
('SUB05', 'Mạng Máy Tính', 3);

INSERT INTO Grades (student_id, subject_id, score) VALUES
('SV01', 'SUB01', 8.5),
('SV01', 'SUB02', 7.0),
('SV02', 'SUB01', 9.0),
('SV02', 'SUB03', 8.0),
('SV03', 'SUB02', 4.5),
('SV03', 'SUB05', 6.0),
('SV04', 'SUB03', 10.0),
('SV04', 'SUB04', 9.5),
('SV05', 'SUB01', 5.5),
('SV05', 'SUB05', 7.5);

-- Câu 1
DELIMITER //
	CREATE TRIGGER tg_check_score
	BEFORE INSERT ON Grades
	FOR EACH ROW
	BEGIN
		IF NEW.score < 0 THEN
			SET NEW.score = 0;
		ELSEIF NEW.score > 10 THEN
			SET NEW.score = 10;
		END IF;
	END
// DELIMITER ;

-- Câu 2
START TRANSACTION;
INSERT INTO Students (student_id, full_name) 
VALUES ('SV06', 'Ha Bich Ngoc');

UPDATE Students 
SET total_debt = 5000000.00 
WHERE student_id = 'SV06';
COMMIT;

-- Câu 3
DELIMITER //
	CREATE TRIGGER tg_log_grade_update
	AFTER UPDATE ON Grades
	FOR EACH ROW
	BEGIN
		IF OLD.score <> NEW.score THEN
			INSERT INTO Grade_log (student_id, old_score, new_score, change_date) 
			VALUES (NEW.student_id, OLD.score, NEW.score, NOW());
		END IF;
	END 
// DELIMITER ;

-- Câu 4
DELIMITER //
	CREATE PROCEDURE sp_pay_tuition ()
	BEGIN
		DECLARE v_current_debt DECIMAL(10, 2);
		
		START TRANSACTION;
		UPDATE Students
		SET total_debt = total_debt - 2000000
		WHERE student_id = 'SV01';

		SELECT total_debt INTO v_current_debt
		FROM Students
		WHERE student_id = 'SV01';

		IF v_current_debt < 0 THEN
			ROLLBACK;
		ELSE
			COMMIT;
		END IF;
	END 
// DELIMITER ;
