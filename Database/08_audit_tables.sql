CREATE TABLE dbo.Student_Audit
(
    audit_id INT IDENTITY PRIMARY KEY,
    st_ssn INT,
    action_type NVARCHAR(10),   -- INSERT / UPDATE / DELETE
    action_date DATETIME DEFAULT GETDATE(),
    action_user NVARCHAR(100),  -- SYSTEM_USER
    old_data NVARCHAR(MAX),
    new_data NVARCHAR(MAX)
);
GO
/*############################################################################*/
CREATE OR ALTER TRIGGER trg_Student_Audit
ON dbo.Student
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO dbo.Student_Audit (st_ssn, action_type, action_user, new_data)
    SELECT 
        i.ST_SSN,
        'INSERT',
        SYSTEM_USER,
        CONCAT(
            'Name=', i.Fname, ' ', i.Lname,
            ', Branch=', i.branch_id,
            ', Track=', i.track_id,
            ', Intake=', i.intake_id
        )
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM deleted);

    -- DELETE
    INSERT INTO dbo.Student_Audit (st_ssn, action_type, action_user, old_data)
    SELECT 
        d.ST_SSN,
        'DELETE',
        SYSTEM_USER,
        CONCAT(
            'Name=', d.Fname, ' ', d.Lname,
            ', Branch=', d.branch_id,
            ', Track=', d.track_id,
            ', Intake=', d.intake_id
        )
    FROM deleted d
    WHERE NOT EXISTS (SELECT 1 FROM inserted);

    -- UPDATE
    INSERT INTO dbo.Student_Audit (st_ssn, action_type, action_user, old_data, new_data)
    SELECT
        i.ST_SSN,
        'UPDATE',
        SYSTEM_USER,
        CONCAT('Old Branch=', d.branch_id, ', Old Track=', d.track_id),
        CONCAT('New Branch=', i.branch_id, ', New Track=', i.track_id)
    FROM inserted i
    JOIN deleted d ON i.ST_SSN = d.ST_SSN;
END
GO
/*############################################################################*/
CREATE TABLE dbo.Exam_Audit
(
    audit_id INT IDENTITY PRIMARY KEY,
    exam_id INT,
    action_type NVARCHAR(10),
    action_date DATETIME DEFAULT GETDATE(),
    action_user NVARCHAR(100),
    old_data NVARCHAR(MAX),
    new_data NVARCHAR(MAX)
);
GO
/*############################################################################*/
CREATE OR ALTER TRIGGER trg_Exam_Audit
ON dbo.Exam
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO dbo.Exam_Audit (exam_id, action_type, action_user, new_data)
    SELECT 
        i.exam_id,
        'INSERT',
        SYSTEM_USER,
        CONCAT('Course=', i.course_id, ', Date=', i.exam_date)
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM deleted);

    -- DELETE
    INSERT INTO dbo.Exam_Audit (exam_id, action_type, action_user, old_data)
    SELECT 
        d.exam_id,
        'DELETE',
        SYSTEM_USER,
        CONCAT('Course=', d.course_id, ', Date=', d.exam_date)
    FROM deleted d
    WHERE NOT EXISTS (SELECT 1 FROM inserted);

    -- UPDATE
    INSERT INTO dbo.Exam_Audit (exam_id, action_type, action_user, old_data, new_data)
    SELECT
        i.exam_id,
        'UPDATE',
        SYSTEM_USER,
        CONCAT('Old Time=', d.start_time, '-', d.end_time),
        CONCAT('New Time=', i.start_time, '-', i.end_time)
    FROM inserted i
    JOIN deleted d ON i.exam_id = d.exam_id;
END
GO
/*############################################################################*/
CREATE TABLE dbo.StudentAnswer_Audit
(
    audit_id INT IDENTITY PRIMARY KEY,
    answer_id INT,
    st_ssn INT,
    exam_id INT,
    question_id INT,
    action_type NVARCHAR(10),
    action_date DATETIME DEFAULT GETDATE(),
    action_user NVARCHAR(100),
    old_mark INT,
    new_mark INT
);
GO
/*############################################################################*/
CREATE OR ALTER TRIGGER trg_StudentAnswer_Audit
ON dbo.Student_answers
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO dbo.StudentAnswer_Audit
    (answer_id, st_ssn, exam_id, question_id, action_type, action_user, new_mark)
    SELECT 
        i.answer_id,
        i.st_ssn,
        i.exam_id,
        i.question_id,
        'INSERT',
        SYSTEM_USER,
        i.mark
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM deleted);

    -- UPDATE
    INSERT INTO dbo.StudentAnswer_Audit
    (answer_id, st_ssn, exam_id, question_id, action_type, action_user, old_mark, new_mark)
    SELECT 
        i.answer_id,
        i.st_ssn,
        i.exam_id,
        i.question_id,
        'UPDATE',
        SYSTEM_USER,
        d.mark,
        i.mark
    FROM inserted i
    JOIN deleted d ON i.answer_id = d.answer_id;
END
GO