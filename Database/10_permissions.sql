-- Creating logins

CREATE LOGIN admin WITH PASSWORD = 'admin123';
CREATE LOGIN tm1 WITH PASSWORD = 'tm123';
CREATE LOGIN ins9001 WITH PASSWORD = 'pass9001';
CREATE LOGIN ins9003 WITH PASSWORD = 'pass9003';
CREATE LOGIN st10001 WITH PASSWORD = 'pass10001';
CREATE LOGIN st10002 WITH PASSWORD = 'pass10002';
CREATE LOGIN st10008 WITH PASSWORD = 'pass10008';

-- Creating Users

CREATE USER admin FOR LOGIN admin;
CREATE USER tm1 FOR LOGIN tm1;
CREATE USER ins9001 FOR LOGIN ins9001;
CREATE USER ins9003 FOR LOGIN ins9003;
CREATE USER st10001 FOR LOGIN st10001;
CREATE USER st10002 FOR LOGIN st10002;
CREATE USER st10008 FOR LOGIN st10008;

-- Creating Roles

CREATE ROLE student_role;
CREATE ROLE instructor_role;
CREATE ROLE training_manager_role;
CREATE ROLE admin_role;

-- Assigning Users to Roles
 

-- Admin
ALTER ROLE admin_role ADD MEMBER admin;

-- Training Manager
ALTER ROLE training_manager_role ADD MEMBER tm1;

-- Instructors
ALTER ROLE instructor_role ADD MEMBER ins9001;
ALTER ROLE instructor_role ADD MEMBER ins9003;

-- Students
ALTER ROLE student_role ADD MEMBER st10001;
ALTER ROLE student_role ADD MEMBER st10002;
ALTER ROLE student_role ADD MEMBER st10008;




----------- Specifying the privileges of each role -------------------

-- Admin
GRANT CONTROL ON DATABASE::Final_Project TO admin_role;


-- Training Manager


GRANT EXECUTE ON dbo.sp_Login TO training_manager_role;
GRANT EXECUTE ON dbo.sp_Exam_AssignStudent TO training_manager_role;


GRANT SELECT ON dbo.v_all_Branches TO training_manager_role;
GRANT SELECT ON dbo.v_IntakeDistribution TO training_manager_role;
GRANT SELECT ON dbo.v_StudentsPerBranch TO training_manager_role;
GRANT SELECT ON dbo.v_TrackPerDep TO training_manager_role;
GRANT SELECT ON dbo.v_TrackPerformanceSummary TO training_manager_role;
GRANT SELECT ON dbo.VW_InstructorCoursesByYear TO training_manager_role;
GRANT SELECT ON dbo.VW_IntakesDetails TO training_manager_role;
GRANT SELECT ON dbo.VW_BranchesByDepartment TO training_manager_role;

--Instructors


GRANT EXECUTE ON dbo.sp_Login TO instructor_role;
GRANT EXECUTE ON dbo.sp_Question_Add TO instructor_role;
GRANT EXECUTE ON dbo.sp_Choice_Add TO instructor_role;
GRANT EXECUTE ON dbo.sp_Exam_Create TO instructor_role;
GRANT EXECUTE ON dbo.sp_Exam_Create TO instructor_role;
GRANT EXECUTE ON dbo.sp_Exam_AddQuestion TO instructor_role;
GRANT EXECUTE ON dbo.sp_Exam_ValidateTotalDegree TO instructor_role;
GRANT EXECUTE ON dbo.sp_Exam_AssignStudent TO instructor_role;



GRANT SELECT ON dbo.v_Ins_InstructorCourses TO instructor_role;
GRANT SELECT ON dbo.v_Ins_InstructorExams TO instructor_role;
GRANT SELECT ON dbo.v_Ins_QuestionsBankByInstructor TO instructor_role;
GRANT SELECT ON dbo.VW_QuestionChoices TO instructor_role;
GRANT SELECT ON dbo.VW_QuestionPool TO instructor_role;
GRANT SELECT ON dbo.VW_ExamDetails TO instructor_role;
GRANT SELECT ON dbo.VW_ExamPaper TO instructor_role;
GRANT SELECT ON dbo.VW_TextAnswersQueue TO instructor_role;


-- Students


GRANT EXECUTE ON dbo.sp_Login TO student_role;

GRANT EXECUTE ON dbo.sp_Student_GetUpcomingExams TO student_role;
GRANT EXECUTE ON dbo.sp_Student_GetExamPaper TO student_role;
GRANT EXECUTE ON dbo.sp_Student_SubmitAnswer TO student_role;
GRANT EXECUTE ON dbo.sp_Student_SubmitExam TO student_role;


GRANT SELECT ON dbo.VW_StudentProfile TO student_role;
GRANT SELECT ON dbo.VW_StudentUpcomingExams TO student_role;
GRANT SELECT ON dbo.VW_StudentExamResult TO student_role;
GRANT SELECT ON dbo.v_Stu_StudentExamResults TO student_role;



