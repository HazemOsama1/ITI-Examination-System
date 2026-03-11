USE ITI_Examination_System;
GO
SET NOCOUNT ON;

BEGIN TRY
BEGIN TRAN;

------------------------------------------------------------
-- 1) Department
------------------------------------------------------------
INSERT INTO dbo.Department(department_id, department_name)
VALUES
(1, N'Computer Science'),
(2, N'Information Systems'),
(3, N'Cyber Security');

------------------------------------------------------------
-- 2) Branch (FK -> Department)
------------------------------------------------------------
INSERT INTO dbo.Branch(branch_id, branch_name, department_id)
VALUES
(1, N'Cairo', 1),
(2, N'Alex', 2),
(3, N'Mansoura', 3);

------------------------------------------------------------
-- 3) Track (FK -> Department)  -- ??? ??? ??? department_id
------------------------------------------------------------
INSERT INTO dbo.Track(track_id, track_name, department_id)
VALUES
(1, N'Data Engineering', 1),
(2, N'Full Stack .NET', 1),
(3, N'Business Intelligence', 2),
(4, N'ERP Systems', 2),
(5, N'Network Security', 3),
(6, N'Penetration Testing', 3);

------------------------------------------------------------
-- 4) Branch_track (FK -> Branch, Track)
------------------------------------------------------------
INSERT INTO dbo.Branch_track(branch_id, track_id)
VALUES
(1,1),(1,2),(1,5),
(2,3),(2,4),(2,6),
(3,1),(3,6);

------------------------------------------------------------
-- 5) Course (FK -> Department) + (description)
------------------------------------------------------------
INSERT INTO dbo.Course(course_id, course_name, [description], max_degree, min_degree, department_id)
VALUES
(101, N'Database Fundamentals', N'ERD, SQL, Constraints, Transactions', 100, 50, 1),
(102, N'Advanced SQL Server',    N'SP, Views, Triggers, Indexing',      100, 50, 1),
(103, N'Python for Data',        N'Pandas, NumPy, Data Cleaning',       100, 50, 1),

(201, N'Business Analysis',      N'Requirements, SRS, UML basics',      100, 50, 2),
(202, N'Data Warehousing',       N'Stars, ETL, DW concepts',            100, 50, 2),

(301, N'Network Security',       N'Crypto basics, attacks, defenses',   100, 50, 3),
(302, N'Web Security',           N'OWASP, hardening, secure dev',       100, 50, 3);

------------------------------------------------------------
-- 6) Instructor
------------------------------------------------------------
INSERT INTO dbo.Instructor(ins_ssn, fname, lname, gender, [address], date_of_birth, email, phone)
VALUES
(9001, N'Ahmed',  N'Salem',   N'M', N'Cairo',    '1988-03-10', N'ahmed.salem@iti.com', 01000000001),
(9002, N'Mona',   N'Hassan',  N'F', N'Giza',     '1990-07-22', N'mona.hassan@iti.com', 01000000002),
(9003, N'Khaled', N'Ali',     N'M', N'Alex',     '1985-11-05', N'khaled.ali@iti.com',  01000000003),
(9004, N'Sara',   N'Fathy',   N'F', N'Mansoura', '1992-01-19', N'sara.fathy@iti.com',  01000000004);

------------------------------------------------------------
-- 7) Instructor_course (??? ????? ???) - year ???? DATE
------------------------------------------------------------
INSERT INTO dbo.Instructor_course(ins_ssn, course_id, [year])
VALUES
(9001, 101, 2025),
(9001, 102, 2025),
(9002, 103, 2025),
(9003, 301, 2025),
(9004, 302, 2025),
(9002, 201, 2025),
(9002, 202, 2025);


------------------------------------------------------------
-- 8) Intake (FK -> Branch_track)
------------------------------------------------------------
INSERT INTO dbo.Intake(intake_id, intake_name, intake_year, branch_id, track_id)
VALUES
(1, N'Intake 45 - DE Cairo',  N'2025', 1, 1),
(2, N'Intake 45 - FS Cairo',  N'2025', 1, 2),
(3, N'Intake 45 - BI Alex',   N'2025', 2, 3),
(4, N'Intake 45 - PT Alex',   N'2025', 2, 6),
(5, N'Intake 45 - DE Mans',   N'2025', 3, 1);

------------------------------------------------------------
-- 9) Student (FK -> Branch_track, FK -> Intake)
------------------------------------------------------------
INSERT INTO dbo.Student(ST_SSN, Fname, Lname, gender, [address], date_of_birth, email, phone, track_id, branch_id, intake_id)
VALUES
(10001, N'Mohamed', N'Ashraf', N'M', N'Cairo',    '2003-02-10', N'mohamed1@mail.com', N'01011111111', 1, 1, 1),
(10002, N'Youssef', N'Adel',   N'M', N'Cairo',    '2002-08-01', N'youssef@mail.com',  N'01011111112', 1, 1, 1),
(10003, N'Noha',    N'Kamal',  N'F', N'Cairo',    '2003-05-16', N'noha@mail.com',     N'01011111113', 1, 1, 1),
(10004, N'Omar',    N'Hany',   N'M', N'Cairo',    '2002-12-20', N'omar@mail.com',     N'01011111114', 2, 1, 2),
(10005, N'Mariam',  N'Samir',  N'F', N'Cairo',    '2003-09-08', N'mariam@mail.com',   N'01011111115', 2, 1, 2),

(10006, N'Karim',   N'Tarek',  N'M', N'Alex',     '2002-03-03', N'karim@mail.com',    N'01011111116', 3, 2, 3),
(10007, N'Huda',    N'Magdy',  N'F', N'Alex',     '2003-11-11', N'huda@mail.com',     N'01011111117', 3, 2, 3),
(10008, N'Mazen',   N'Said',   N'M', N'Alex',     '2002-06-06', N'mazen@mail.com',    N'01011111118', 6, 2, 4),
(10009, N'Asmaa',   N'Farag',  N'F', N'Alex',     '2003-01-30', N'asmaa@mail.com',    N'01011111119', 6, 2, 4),

(10010, N'Ahmed',   N'Lotfy',  N'M', N'Mansoura', '2002-04-14', N'lotfy@mail.com',    N'01011111120', 1, 3, 5),
(10011, N'Reem',    N'Nasr',   N'F', N'Mansoura', '2003-07-07', N'reem@mail.com',     N'01011111121', 1, 3, 5);

------------------------------------------------------------
-- 10) Student_course (???????: ????? ???? ?? ????)
------------------------------------------------------------
INSERT INTO dbo.Student_course(st_ssn, course_id)
VALUES
(10001,101),(10002,101),(10003,101),
(10004,102),(10005,102),
(10006,201),(10007,201),
(10008,301),(10009,301),
(10010,101),(10011,101);

------------------------------------------------------------
-- 11) questions (FK -> Course, Instructor) + question_text
------------------------------------------------------------
INSERT INTO dbo.questions(question_id, question_text, best_answer, [type], ins_ssn, course_id)
VALUES
-- Course 101 (DB) - Instructor 9001
(5001, N'What is a Primary Key?',        N'Uniquely identifies each row in a table.', N'Text', 9001, 101),
(5002, N'Which statement creates a table?', NULL, N'MCQ', 9001, 101),
(5003, N'Truncate removes all rows and cannot be rolled back (in SQL Server).', NULL, N'TF',  9001, 101),
(5004, N'What does FOREIGN KEY enforce?', N'Referential integrity between tables.', N'Text', 9001, 101),
(5005, N'Which join returns only matching rows?', NULL, N'MCQ', 9001, 101),

-- Course 301 (Network Security) - Instructor 9003
(5101, N'Which is a symmetric encryption algorithm?', NULL, N'MCQ', 9003, 301),
(5102, N'Phishing is a social engineering attack.',   NULL, N'TF',  9003, 301),
(5103, N'Define CIA triad.', N'Confidentiality, Integrity, Availability.', N'Text', 9003, 301);

------------------------------------------------------------
-- 12) Question_choice (MCQ/TF choices)
------------------------------------------------------------
-- Q5002 (MCQ)
INSERT INTO dbo.Question_choice(question_id, choice_id, choice_text, iscorrect)
VALUES
(5002, 1, N'CREATE TABLE', 1),
(5002, 2, N'ALTER VIEW',   0),
(5002, 3, N'DROP INDEX',   0),
(5002, 4, N'UPDATE JOIN',  0);

-- Q5003 (TF)
INSERT INTO dbo.Question_choice(question_id, choice_id, choice_text, iscorrect)
VALUES
(5003, 1, N'True',  1),
(5003, 2, N'False', 0);

-- Q5005 (MCQ)
INSERT INTO dbo.Question_choice(question_id, choice_id, choice_text, iscorrect)
VALUES
(5005, 1, N'INNER JOIN', 1),
(5005, 2, N'LEFT JOIN',  0),
(5005, 3, N'FULL JOIN',  0),
(5005, 4, N'CROSS JOIN', 0);

-- Q5101 (MCQ)
INSERT INTO dbo.Question_choice(question_id, choice_id, choice_text, iscorrect)
VALUES
(5101, 1, N'AES', 1),
(5101, 2, N'RSA', 0),
(5101, 3, N'ECC', 0),
(5101, 4, N'DSA', 0);

-- Q5102 (TF)
INSERT INTO dbo.Question_choice(question_id, choice_id, choice_text, iscorrect)
VALUES
(5102, 1, N'True',  1),
(5102, 2, N'False', 0);

------------------------------------------------------------
-- 13) Exam (FKs -> Course, Instructor, Intake, Branch_track)
------------------------------------------------------------
INSERT INTO dbo.Exam(exam_id, start_time, end_time, exam_date, [type], allowance_options, intake_id, course_id, instructor_id, branch_id, track_id)
VALUES
(7001, '2026-02-20T10:00:00', '2026-02-20T11:30:00', '2026-02-20', N'exam', 0, 1, 101, 9001, 1, 1),
(7002, '2026-02-21T12:00:00', '2026-02-21T13:00:00', '2026-02-21', N'exam', 1, 4, 301, 9003, 2, 6);

------------------------------------------------------------
-- 14) Exam_questions (??? ????? ????????? + ???? ?? ????)
------------------------------------------------------------
-- Exam 7001 (DB): 5 ????? (2 MCQ + 1 TF + 2 Text)
INSERT INTO dbo.Exam_questions(exam_id, question_id, question_degree)
VALUES
(7001, 5001, 20),
(7001, 5002, 20),
(7001, 5003, 10),
(7001, 5004, 25),
(7001, 5005, 25);

-- Exam 7002 (Security): 3 ?????
INSERT INTO dbo.Exam_questions(exam_id, question_id, question_degree)
VALUES
(7002, 5101, 40),
(7002, 5102, 20),
(7002, 5103, 40);

------------------------------------------------------------
-- 15) student_exam (?????? ?????? ??????? ???)
------------------------------------------------------------
INSERT INTO dbo.student_exam(st_ssn, exam_id)
VALUES
-- Intake 1 (DE Cairo) students for 7001
(10001,7001),(10002,7001),(10003,7001),

-- Intake 4 (PT Alex) students for 7002
(10008,7002),(10009,7002);

------------------------------------------------------------
-- 16) Student_answers (????? ??????)
------------------------------------------------------------
-- Exam 7001 - Student 10001
INSERT INTO dbo.Student_answers(answer_id, answer_text, iscorrect, mark, st_ssn, exam_id, question_id, choice_id)
VALUES
(90001, N'Primary key uniquely identifies rows.', NULL, 18, 10001, 7001, 5001, NULL),   -- Text
(90002, NULL, 1, 20, 10001, 7001, 5002, 1),                                            -- MCQ correct
(90003, NULL, 1, 10, 10001, 7001, 5003, 1),                                            -- TF correct
(90004, N'It enforces referential integrity.', NULL, 22, 10001, 7001, 5004, NULL),      -- Text
(90005, NULL, 1, 25, 10001, 7001, 5005, 1);                                            -- MCQ correct

-- Exam 7001 - Student 10002 (??? ???)
INSERT INTO dbo.Student_answers(answer_id, answer_text, iscorrect, mark, st_ssn, exam_id, question_id, choice_id)
VALUES
(90006, N'Identifies row uniquely.', NULL, 16, 10002, 7001, 5001, NULL),
(90007, NULL, 0, 0,  10002, 7001, 5002, 2),     -- ???
(90008, NULL, 1, 10, 10002, 7001, 5003, 1),
(90009, N'Integrity between tables using references.', NULL, 20, 10002, 7001, 5004, NULL),
(90010, NULL, 1, 25, 10002, 7001, 5005, 1);

-- Exam 7002 - Student 10008
INSERT INTO dbo.Student_answers(answer_id, answer_text, iscorrect, mark, st_ssn, exam_id, question_id, choice_id)
VALUES
(90101, NULL, 1, 40, 10008, 7002, 5101, 1),  -- AES
(90102, NULL, 1, 20, 10008, 7002, 5102, 1),  -- True
(90103, N'Confidentiality, Integrity, Availability', NULL, 35, 10008, 7002, 5103, NULL);

------------------------------------------------------------
-- 17) Users (accounts)  -- ???? constraint ???? role
------------------------------------------------------------
-- Admin + Training manager (???? st_ssn/ins_ssn)
INSERT INTO dbo.Users(user_id, username, [password], [role], st_ssn, ins_ssn, intake_id)
VALUES
(1, N'admin', N'admin123', N'admin', NULL, NULL, NULL),
(2, N'tm1',   N'tm123',    N'training_manager', NULL, NULL, 1);

-- Instructors
INSERT INTO dbo.Users(user_id, username, [password], [role], st_ssn, ins_ssn, intake_id)
VALUES
(10, N'ins9001', N'pass9001', N'instructor', NULL, 9001, NULL),
(11, N'ins9003', N'pass9003', N'instructor', NULL, 9003, NULL);

-- Students
INSERT INTO dbo.Users(user_id, username, [password], [role], st_ssn, ins_ssn, intake_id)
VALUES
(20, N'st10001', N'pass10001', N'student', 10001, NULL, 1),
(21, N'st10002', N'pass10002', N'student', 10002, NULL, 1),
(22, N'st10008', N'pass10008', N'student', 10008, NULL, 4);

COMMIT;
PRINT '? Test data inserted successfully.';
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT '? Error happened. Transaction rolled back.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO
