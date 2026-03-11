/*database creation*/
create database Final_Project
go
use ITI_Examination_System
go

--edit student table
ALTER TABLE Student
ADD CONSTRAINT FK_Student_Branch
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id);

ALTER TABLE Student
ADD CONSTRAINT FK_Student_Track
    FOREIGN KEY (track_id) REFERENCES Track(track_id);
ALTER TABLE Student
ADD Age AS DATEDIFF(YEAR, date_of_birth, GETDATE());

ALTER TABLE Student
ADD CONSTRAINT CK_Student_Phone_11Digits
CHECK
(
    phone IS NULL
    OR (
        LEN(phone) = 11
        AND phone NOT LIKE '%[^0-9]%'
    )
);
GO


--edit table instructor
ALTER TABLE instructor
ADD Age AS DATEDIFF(YEAR, date_of_birth, GETDATE());

ALTER TABLE Instructor
ADD CONSTRAINT CK_Instructor_Phone_Digits
CHECK
(
    phone IS NULL
    OR (
        LEN(phone) = 11
        AND phone NOT LIKE '%[^0-9]%'
    )
);
GO

--edit table Question_choice
ALTER TABLE Question_choice
ADD CONSTRAINT CK_QuestionChoice_IsCorrect
CHECK (iscorrect IN (0, 1));


--edit table Student_answers
ALTER TABLE Student_answers
ADD CONSTRAINT CK_StudentAnswers_IsCorrect
CHECK (iscorrect IN (0, 1));


--edit table exam
ALTER TABLE Exam
ADD total_time_minutes AS DATEDIFF(MINUTE, start_time, end_time);

--edit table users

ALTER TABLE Users
ADD CONSTRAINT CK_Users_Role
CHECK (role IN ('admin', 'training_manager', 'instructor', 'student'));

ALTER TABLE Users
ADD CONSTRAINT CK_Users_Role_Identity
CHECK
(
    (role = 'student'          AND st_ssn IS NOT NULL AND ins_ssn IS NULL)
 OR (role = 'instructor'       AND ins_ssn IS NOT NULL AND st_ssn IS NULL)
 OR (role IN ('admin','training_manager') AND st_ssn IS NULL AND ins_ssn IS NULL)
);
GO

--edit table course
ALTER TABLE Course
ALTER COLUMN min_degree INT NOT NULL;
GO          

ALTER TABLE Course
ALTER COLUMN max_degree INT NOT NULL;
GO

ALTER TABLE Course
ADD CONSTRAINT CK_Course_Degrees_Validation
CHECK
(
    min_degree >= 0
    AND max_degree >= 0
    AND max_degree >= min_degree
);
GO

