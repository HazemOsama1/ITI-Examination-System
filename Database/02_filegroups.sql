--#add new file group
ALTER DATABASE ITI_Examination_System
ADD FILEGROUP FG_AUDIT;
GO
ALTER DATABASE ITI_Examination_System
ADD FILEGROUP FG_INDEX;
GO
--#create the filegroup and assign it on the path
ALTER DATABASE ITI_Examination_System
ADD FILE
(
    NAME = 'FinalProject_Audit_File',
    FILENAME = 'D:\intro to database\final project\FinalProject_Audit.ndf',  
    SIZE = 20MB,
    FILEGROWTH = 10MB
)
TO FILEGROUP FG_AUDIT;
GO
ALTER DATABASE ITI_Examination_System
ADD FILE
(
    NAME = 'FinalProject_Index_File',
    FILENAME = 'D:\intro to database\final project\FinalProject_Index_File.ndf',
    SIZE = 50MB,
    FILEGROWTH = 20MB
)
TO FILEGROUP FG_INDEX;
GO


--drop index to transfer it to the new file FG_AUDIT
ALTER TABLE dbo.Student_Audit
DROP CONSTRAINT PK__Student___5AF33E33464191CA;
GO

ALTER TABLE dbo.Exam_Audit
DROP CONSTRAINT PK__Exam_Aud__5AF33E33DD8FD798;
GO

ALTER TABLE dbo.StudentAnswer_Audit
DROP CONSTRAINT PK__StudentA__5AF33E33683BB46F;
GO

-- Create Clustered Index ???? ??? FG_AUDIT
CREATE CLUSTERED INDEX CX_Student_Audit
ON dbo.Student_Audit(audit_id)
ON FG_AUDIT;
GO

CREATE CLUSTERED INDEX CX_Student_Audit
ON dbo.Exam_Audit(audit_id)
ON FG_AUDIT;
GO

CREATE CLUSTERED INDEX CX_Student_Audit
ON dbo.StudentAnswer_Audit(audit_id)
ON FG_AUDIT;
GO


--check if the table transfer of not
SELECT 
    t.name AS table_name,
    fg.name AS filegroup_name
FROM sys.tables t
JOIN sys.indexes i 
    ON t.object_id = i.object_id
JOIN sys.filegroups fg
    ON i.data_space_id = fg.data_space_id
WHERE fg.name = 'FG_AUDIT'
  AND i.index_id IN (0,1);
go
/*############################################################################*/
/*############################################################################*/
/*############################################################################*/
/*############################################################################*/
/*############################################################################*/
/*############################################################################*/
/*############################################################################*/
execute sp_helpindex'student_exam';
go
/*############################################################################*/
DROP INDEX IX_StudentExam_Exam_Student ON dbo.student_exam;
GO
CREATE NONCLUSTERED INDEX IX_StudentExam_Exam_Student
ON dbo.student_exam(exam_id, st_ssn)
ON FG_INDEX;
GO
/*############################################################################*/
DROP INDEX IX_ExamQuestions_Question_Exam ON dbo.Exam_questions;
GO
CREATE NONCLUSTERED INDEX IX_ExamQuestions_Question_Exam
ON dbo.Exam_questions(question_id, exam_id)
ON FG_INDEX;
GO
/*############################################################################*/
DROP INDEX IX_StudentAnswers_StudentExam ON dbo.Student_answers;
GO
CREATE NONCLUSTERED INDEX IX_StudentAnswers_StudentExam
ON dbo.Student_answers(st_ssn, exam_id)
ON FG_INDEX;
GO

/*############################################################################*/

SELECT 
    t.name  AS table_name,
    i.name  AS index_name,
    fg.name AS filegroup_name
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
JOIN sys.filegroups fg ON fg.data_space_id = i.data_space_id
WHERE t.name = 'Student_answers'
  AND i.type_desc = 'NONCLUSTERED';
/*
--- Moving index: [IX_ExamQuestions_Question_Exam] on [dbo].[Exam_questions]
--- Moving index: [IX_StudentExam_Exam_Student] on [dbo].[student_exam]
--- Moving index: [IX_StudentAnswers_StudentExam] on [dbo].[Student_answers]
--- Moving index: [IX_StudentAnswers_ExamQuestion] on [dbo].[Student_answers]
--- Moving index: [IX_StudentAnswers_QuestionChoice] on [dbo].[Student_answers]
Selected indexes moved to FG_INDEX.
*/








