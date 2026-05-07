DROP DATABASE IF EXISTS StudentDB;
CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
	('IT','Information Technology'),
	('BA','Business Administration'),
	('ACC','Accounting');

INSERT INTO Student VALUES
	('S00001','Nguyen An','Male','2003-05-10','IT'),
	('S00002','Tran Binh','Male','2003-06-15','IT'),
	('S00003','Le Hoa','Female','2003-08-20','BA'),
	('S00004','Pham Minh','Male','2002-12-12','ACC'),
	('S00005','Vo Lan','Female','2003-03-01','IT'),
	('S00006','Do Hung','Male','2002-11-11','BA'),
	('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
	('S00008','Tran Phuc','Male','2003-09-09','IT');
    
    
INSERT INTO Course (CourseID, CourseName, Credits) VALUES
	('CS101', 'Introduction to Programming', 3),
	('DB201', 'Database Systems', 4),
	('MGT11', 'Principles of Management', 3),
	('ACC01', 'Financial Accounting', 3),
	('MAT01', 'Advanced Mathematics', 3);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
	('S00001', 'CS101', 8.5),
	('S00001', 'DB201', 7.0),
	('S00002', 'CS101', 9.0),
	('S00002', 'MAT01', 6.5),
	('S00005', 'CS101', 7.5),
	('S00005', 'DB201', 9.5),
	('S00008', 'MAT01', 8.0),

	('S00003', 'MGT11', 8.0),
	('S00003', 'MAT01', 7.5),
	('S00006', 'MGT11', 5.5),
	('S00006', 'ACC01', 6.0),

	('S00004', 'ACC01', 9.0),
	('S00004', 'MAT01', 4.5),
	('S00007', 'ACC01', 7.0),
	('S00007', 'MGT11', 8.5);
-- PHẦN A CƠ BẢN

CREATE OR REPLACE VIEW `ViewStudentBasic` AS
SELECT
	S. `StudentID`  AS `Mã Sinh viên`,
    S. `FullName` 	AS `Tên sinh viên`,
    D. `DeptName`   AS  `Tên căn hộ`
FROM `student` S 
INNER JOIN `department` D ON D. `DeptID`  = S. `DeptID`;

SELECT * FROM `ViewStudentBasic`;

-- CAÂU 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX `idxFullName` ON `student`(`FullName`);

-- CÂU 3: Viết Stored Procedure GetStudentsIT (không có tham số).

DELIMITER // 
CREATE PROCEDURE GetStudentsIT()
BEGIN 
	SELECT S.*,
    D.`DeptName`
    FROM `student` S
    INNER JOIN `department` D ON D.`DeptID` = S. `DeptID`
    WHERE D. `DeptName` = 'Information Technology';
END //
DELIMITER ;

CALL GetStudentsIT();

-- PHẦN B KHÁ: 3 Đ-
-- CÂU 4: 
-- A Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents (số lượng sinh viên của mỗi khoa).
CREATE OR REPLACE VIEW `ViewStudentCountByDept` AS
SELECT
	D.`DeptName`,
    COUNT(S. `StudentID`) AS `TotalStudents`
    FROM `student` S
    LEFT JOIN `department` D ON D.`DeptID` = S.`DeptID`
    GROUP BY D.`DeptName`;
    
SELECT * FROM `ViewStudentCountByDept`;

-- B b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT * FROM `viewstudentcountbydept`
WHERE `TotalStudents` = (SELECT MAX(`TotalStudents`) FROM `viewstudentcountbydept`);

-- CÂU 5:
-- A: Viết Stored Procedure GetTopScoreStudent với tham số: IN varCourseID VARCHAR(6).

DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(
	IN `varCourseID` VARCHAR(6))
BEGIN 
	SELECT 
    S. `StudentID`,
    S.`FullName`,
    S.`Gender`,
    E.`Score`,
    C. `CourseName`
    FROM `student` S 
    LEFT JOIN `enrollment` E ON E.`StudentID` = S.`StudentID`
    LEFT JOIN `course` C ON C. `CourseID` = E. `CourseID`
    GROUP BY S. `StudentID`, S.`FullName`, S.`Gender`, E.`Score` , C. `CourseName`
    HAVING E.`Score` = (SELECT MAX(`Score`) FROM `enrollment`
						WHERE `CourseID` = `varCourseID`);
END //

DELIMITER ;

DROP PROCEDURE IF EXISTS GetTopScoreStudent;

CALL GetTopScoreStudent('DB201');

-- PHẦN C
-- CÂU 6: Quản lý việc cập nhật điểm cho môn Database Systems (C00001) theo các quy tắc sau:
CREATE OR REPLACE VIEW `ViewITEnrollmentDB` AS
SELECT 
	E.`StudentID`,
    S. `FullName`,
    S. `Gender`,
    E. `Score`
FROM `enrollment` E 
JOIN `student` S ON S. `StudentID`  = E. `StudentID`
WHERE E. `CourseID` = 'DB201' AND S. `DeptID` = 'IT'
WITH CHECK OPTION ;
    
SELECT * FROM `ViewITEnrollmentDB`;


DELIMITER //
CREATE PROCEDURE UpdateScoreITDB(
	IN `varStudentID` VARCHAR(6),
    INOUT `inoutNewScore` DECIMAL (4, 2))
BEGIN 
	DECLARE `Session` DECIMAL(4, 2);
    
    SET `Session` = `inoutNewScore`;
    
	IF `Session` > 10 THEN 
		SET `Session` = 10;
	END IF;
    
	UPDATE `viewitenrollmentdb`
	SET `Score` = `Session`
	WHERE `StudentID` = `varStudentID`;
	
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS UpdateScoreITDB;

CALL UpdateScoreITDB('S00001', 9.00);
