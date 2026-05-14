CREATE DATABASE IF NOT EXISTS QLSinhVien;
USE QLSinhVien;

CREATE TABLE Department (
    DeptID   VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

CREATE TABLE Student (
    StudentID  VARCHAR(6) PRIMARY KEY,
    FullName   VARCHAR(50) NOT NULL,
    Gender     VARCHAR(10),
    BirthDate  DATE,
    DeptID     VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID   VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50) NOT NULL,
    Credits    INT NOT NULL
);

CREATE TABLE Enrollment (
    StudentID  VARCHAR(6),
    CourseID   VARCHAR(6),
    Score      DECIMAL(4,2),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID)  REFERENCES Course(CourseID)
);

INSERT INTO Department (DeptID, DeptName) VALUES
('IT', 'Information Technology'),
('BA', 'Business Administration'),
('GD', 'Graphic Design');

INSERT INTO Student (StudentID, FullName, Gender, BirthDate, DeptID) VALUES
('SV001', 'Nguyễn Văn An', 'Male', '2003-05-12', 'IT'),
('SV002', 'Trần Thị Bích', 'Female', '2004-01-20', 'IT'),
('SV003', 'Lê Hoàng Nam', 'Male', '2003-08-15', 'BA'),
('SV004', 'Phạm Minh Quân', 'Male', '2004-03-10', 'IT'),
('SV005', 'Hoàng Thị Diệu', 'Female', '2003-11-05', 'GD');

INSERT INTO Course (CourseID, CourseName, Credits) VALUES
('C00001', 'Database Systems', 3),
('C00002', 'Web Development', 3),
('C00003', 'Business Analysis', 4);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('SV001', 'C00001', 8.5),
('SV002', 'C00001', 9.0),
('SV004', 'C00001', 7.5),
('SV001', 'C00002', 8.0),
('SV003', 'C00003', 9.5);

CREATE VIEW ViewStudentBasic AS
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s JOIN Department d ON s.DeptID = d.DeptID;

CREATE INDEX idxFullName ON Student(FullName);

DELIMITER //
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptName
    FROM Student s JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //
DELIMITER ;

CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Department d LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptName;

DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT s.StudentID, s.FullName, e.Score, c.CourseName
    FROM Enrollment e
    JOIN Student s ON e.StudentID = s.StudentID
    JOIN Course c ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
    ORDER BY e.Score DESC LIMIT 1;
END //
DELIMITER ;

CREATE VIEW ViewITEnrollmentDB AS
SELECT e.StudentID, s.FullName, e.CourseID, e.Score
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptID = 'IT' AND e.CourseID = 'C00001'
WITH CHECK OPTION;

DELIMITER //
CREATE PROCEDURE UpdateScoreITDB(IN varStudentID VARCHAR(6), INOUT inoutNewScore DECIMAL(4,2))
BEGIN
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10.00;
    END IF;
    UPDATE ViewITEnrollmentDB 
    SET Score = inoutNewScore 
    WHERE StudentID = varStudentID;
END //
DELIMITER ;

-- Kiểm tra
SELECT * FROM ViewStudentBasic;
CALL GetStudentsIT();
SELECT * FROM ViewStudentCountByDept ORDER BY TotalStudents DESC LIMIT 1;
CALL GetTopScoreStudent('C00001');

SET @newScore = 11.5;
CALL UpdateScoreITDB('SV002', @newScore);
SELECT @newScore AS DiemSauCapNhat;
SELECT * FROM ViewITEnrollmentDB;