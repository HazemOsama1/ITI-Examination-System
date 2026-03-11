--1 view to show all branches

CREATE OR ALTER VIEW v_all_Branches
AS
SELECT * FROM dbo.Branch;
 
dbo.v_all_Branches

--2 view to show track per department and their branch name 

CREATE OR ALTER VIEW v_TrackPerDep
AS
SELECT D.department_name ,
T.track_name , B.branch_name 
FROM dbo.Track T
JOIN dbo.Department D
ON  D.department_id = T.department_id
JOIN DBO.Branch_Track BT
ON T.track_id = BT.Track_id
JOIN DBO. Branch B
ON BT.branch_id = B.branch_id;

--3 view to show how many students are in each branch

CREATE OR ALTER VIEW v_StudentsPerBranch
AS
SELECT 
    B.branch_name,
    T.track_name,
    COUNT(S.ST_SSN) AS TotalStudents
FROM dbo.Student S
JOIN dbo.Branch_track BT
    ON S.track_id = BT.track_id
JOIN dbo.Branch B
    ON BT.branch_id = B.branch_id
JOIN Track T 
    ON T.track_id = BT.track_id
GROUP BY B.branch_name, T.track_name; 


--4 view to give performance summary of average total score for each track Per Branch

CREATE OR ALTER VIEW v_TrackPerformanceSummary
AS
WITH StudentTotal AS (
    SELECT 
        S.ST_SSN,
        S.Track_ID,
        SUM(SA.mark) AS TotalScore
    FROM Student_answers SA
    JOIN student_exam SE 
        ON SA.exam_id = SE.exam_id
    JOIN Student s
        ON S.ST_SSN = SE.st_ssn
    GROUP BY S.ST_SSN, S.Track_ID
)
SELECT
    T.track_name,
    B.branch_name,
    AVG(ST.TotalScore) AS AverageTotalScore,
    MAX(ST.TotalScore) AS MaxTotalScore,
    MIN(ST.TotalScore) AS MinTotalScore
FROM StudentTotal ST
JOIN Track T
    ON ST.Track_ID = T.track_id
JOIN Branch_track BT
    ON BT.track_id = T.track_id
JOIN Branch B
    ON B.branch_id = BT.branch_id
GROUP BY T.track_name, B.branch_name;

--5 view to show student performance ranking
CREATE OR ALTER VIEW v_TrackPerformanceSummary
AS
WITH StudentTotal AS (
    SELECT 
        S.ST_SSN,
        U.username,
        SUM(SA.mark) AS TotalScore
    FROM Student_answers SA
    JOIN student_exam SE 
        ON SA.exam_id = SE.exam_id
    JOIN Student s
        ON S.ST_SSN = SE.st_ssn
    JOIN Users U
        ON U.st_ssn = s.ST_SSN
    GROUP BY S.ST_SSN, U.username
)

SELECT
    ST_SSN,
    Username,
    TotalScore,
    RANK() OVER (ORDER BY TotalScore DESC) AS RankPosition
FROM StudentTotal;

--6 view to show how many students are in each intake 

CREATE OR ALTER VIEW v_IntakeDistribution
AS
SELECT I.intake_id , Count(S.ST_SSN) AS NumberOfStudents
FROM Intake I
JOIN Student S
    ON I.intake_id = S.intake_id
GROUP BY I.intake_id;

--7 view to show all users 
CREATE OR ALTER VIEW v_adm_AllUsers 
AS
SELECT * FROM dbo.Users;

--8 view to show all users with instructor role
CREATE OR ALTER VIEW v_adm_AllInstructor
AS
select * from dbo.Users
WHERE Role = 'Instructor';

--9 view to show all users with manager role
CREATE OR ALTER VIEW v_adm_AllManager
AS
select * from dbo.Users
WHERE Role = 'Manager';

--10 view to show all users with student role
CREATE OR ALTER VIEW v_adm_AllStudent
AS
select *
from dbo.Users
WHERE Role = 'Student';

/*
11 view to show system activity summary ( total students , total instructors , total Courses ,
total Exams , total Departments , total Tracks )
*/

CREATE OR ALTER VIEW v_adm_SystemActivitySummary
AS
select 
	(select count(*) from dbo.Student) AS  TotalStudents ,
    (select Count(*) FROM dbo.Instructor) AS TotalInstructors ,
	(select count(*) from dbo.Course) AS   TotalCourses ,
    (select Count(*) From dbo.Exam) AS TotalExams   ,
	(select count(*) from dbo.Department) AS TotalDepartments  ,
    (select Count(*) FROM dbo.Track) AS TotalTracks;

--12 View to show database Usage stats()

CREATE OR ALTER VIEW v_adm_DatabaseUsageStats
AS
SELECT 'Exams Per Year' AS StatisticType , CAST(YEAR(exam_date) AS NVARCHAR(50)) AS Category , COUNT(*)  AS TotalCount
FROM dbo.Exam
GROUP BY YEAR(exam_date)

UNION ALL

SELECT  'Student Per Intake' AS StatisticType , CAST(I.intake_id AS NVARCHAR(50)) AS Category , COUNT(S.ST_SSN) AS TotalCount
FROM dbo.Student S 
JOIN dbo.Intake I
ON S.Intake_ID = I.intake_id
GROUP BY I.intake_id

UNION ALL

SELECT 'Total Answers Stored' AS StatisticType , 'All Years' AS Category , COUNT(*) AS TotalCount
from dbo.Student_answers

--13 View To show each instructor and the courses he is teaching
CREATE OR ALTER VIEW v_Ins_InstructorCourses
AS
SELECT I.ins_ssn , U.UserName , C.course_name
FROM Instructor I 
JOIN Users U 
    ON I.ins_ssn = U.ins_ssn
JOIN Instructor_course IC 
    ON  I.ins_ssn = IC.ins_ssn
JOIN Course C 
    ON IC.course_id = C.course_id;

-- 14 view to show exams by each instructor with more details

CREATE OR ALTER VIEW v_Ins_InstructorExams 
AS 
SELECT 
I.fname + ' ' + I.lname AS InstructorName , C.course_name  , E.exam_id ,
YEAR(E.exam_date) AS YearOfExam , E.allowance_options AS AllowedDuration ,
CASE 
    WHEN E.exam_date < CAST(GETDATE() AS DATE) THEN 'Completed'
    ELSE 'Upcoming'
END AS ExamStatus
FROM Instructor I
JOIN Instructor_course IC 
    ON I.ins_ssn = IC.ins_ssn
JOIN Course C 
    ON IC.course_id = C.course_id 
JOIN Exam E 
    ON E.course_id = C.course_id;

/* 
15 Show all questions instructor can select for their 
courses, 
with type and degree.
*/

ALTER TABLE Questions
ADD question_text VARCHAR(500);

CREATE OR ALTER VIEW v_Ins_QuestionsBankByInstructor 
AS 
SELECT I.ins_ssn , U.Username AS InstructorName ,
C.course_id , C.course_name , Q.question_id , Q.question_text, Q.type
FROM Instructor I
JOIN Users U 
    ON I.ins_ssn = U.ins_ssn
JOIN Instructor_course IC 
    ON I.ins_ssn = IC.ins_ssn
JOIN Course C 
    ON IC.course_id = C.course_id
JOIN Questions Q 
    ON Q.course_id = C.course_id

--16 View to shows the student final score for exams

CREATE OR ALTER VIEW v_Stu_StudentExamResults
AS

WITH StudentExamTotal AS (
    SELECT
        SA.st_ssn AS StudentID,
        SA.exam_id,
        SUM(SA.mark) AS TotalScore
    FROM Student_answers SA
    GROUP BY SA.st_ssn, SA.exam_id
)
SELECT
    S.ST_SSN,
    S.fname + ' ' + lname as StudentFullName,
    C.course_name,
    YEAR(E.exam_date) AS [Year],
    SETT.TotalScore AS FinalScore,
    C.min_degree,
    CASE
        WHEN SETT.TotalScore >= C.min_degree THEN 'Pass'
        ELSE 'Fail'
    END AS Status
FROM StudentExamTotal SETT
JOIN Student S 
    ON SETT.StudentID = S.ST_SSN
JOIN Exam E 
    ON SETT.exam_id = E.exam_id
JOIN Course C 
    ON E.course_id = C.course_id;


-- 17 View that allows student to see what they got wrong 


