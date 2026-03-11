use ITI_Examination_System
go
create or alter proc sp_Login
				@username nvarchar(50),
				@password nvarchar(50)
as
begin
    SET NOCOUNT ON;
if @username is null or TRIM(@username)=''
begin
	RAISERROR('Username is required.', 16, 1);
	return;
end
if @password is null or TRIM(@password)=''
begin
	RAISERROR('password is required.', 16, 1);
	return;
end
if not exists(select 1 from Users u where @username=u.username and @password=u.password)
begin
	RAISERROR('invalid username and password.', 16, 1);
	return;
end
    SELECT
        u.user_id,
        u.username,
        u.[role],
        u.st_ssn,
        u.ins_ssn,
        u.intake_id
    FROM dbo.Users u
    WHERE u.username = @username
      AND u.[password] = @password;
END
GO  
/*############################################################################*/
CREATE OR ALTER PROC dbo.sp_Student_Add
      @id int
    , @first_name nvarchar(50)
    , @last_name nvarchar(50)
    , @gender nvarchar(50)
    , @student_address nvarchar(50)
    , @birthdate date
    , @email nvarchar(50)
    , @phone char(11)
    , @track_id int
    , @branch_id int
    , @intake_id int
AS
BEGIN
    SET NOCOUNT ON;

    -- 1) PK exists
    IF EXISTS (SELECT 1 FROM dbo.Student WHERE ST_SSN = @id)
    BEGIN
        RAISERROR('Student already exists (ST_SSN duplicated).', 16, 1);
        RETURN;
    END

    -- 2) Branch+Track exists in Branch_track
    IF NOT EXISTS (
        SELECT 1 FROM dbo.Branch_track
        WHERE branch_id = @branch_id AND track_id = @track_id
    )
    BEGIN
        RAISERROR('Invalid branch/track combination (not found in Branch_track).', 16, 1);
        RETURN;
    END

    -- 3) Intake exists
    IF NOT EXISTS (SELECT 1 FROM dbo.Intake WHERE intake_id = @intake_id)
    BEGIN
        RAISERROR('Invalid intake_id (not found).', 16, 1);
        RETURN;
    END

    -- 4)Ensure intake matches same branch/track 
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Intake i
        WHERE i.intake_id = @intake_id
          AND i.branch_id = @branch_id
          AND i.track_id  = @track_id
    )
    BEGIN
        RAISERROR('intake_id does not match the given branch_id/track_id.', 16, 1);
        RETURN;
    END

    INSERT INTO dbo.Student
    (
        ST_SSN, Fname, Lname, gender, address, date_of_birth,
        email, phone, track_id, branch_id, intake_id
    )
    VALUES
    (
        @id, @first_name, @last_name, @gender, @student_address, @birthdate,
        @email, @phone, @track_id, @branch_id, @intake_id
    );

    -- Return the inserted row (useful for testing)
    SELECT *
    FROM dbo.Student
    WHERE ST_SSN = @id;
END
GO
/*############################################################################*/
--•	sp_Question_Add 
CREATE OR ALTER PROC dbo.sp_Question_Add
      @question_id INT
    , @question_text NVARCHAR(MAX)
    , @type NVARCHAR(50)          -- mcq / text
    , @best_answer NVARCHAR(MAX) = NULL
    , @ins_ssn INT
    , @course_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Required fields
    IF @question_text IS NULL OR TRIM(@question_text)=''
    BEGIN
        RAISERROR('Question text is required.',16,1);
        RETURN;
    END

    IF @type NOT IN ('mcq','text')
    BEGIN
        RAISERROR('Invalid question type (mcq / text only).',16,1);
        RETURN;
    END

    -- PK check
    IF EXISTS (SELECT 1 FROM dbo.questions WHERE question_id=@question_id)
    BEGIN
        RAISERROR('Question already exists.',16,1);
        RETURN;
    END

    -- FK checks
    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id=@course_id)
    BEGIN
        RAISERROR('Invalid course_id.',16,1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Instructor WHERE ins_ssn=@ins_ssn)
    BEGIN
        RAISERROR('Invalid instructor.',16,1);
        RETURN;
    END

    INSERT INTO dbo.questions
    (question_id,question_text,type,best_answer,ins_ssn,course_id)
    VALUES
    (@question_id,@question_text,@type,@best_answer,@ins_ssn,@course_id);

    SELECT * FROM dbo.questions WHERE question_id=@question_id;
END
GO
EXEC dbo.sp_Question_Add
    @question_id = 1,
    @question_text = 'What is SQL?',
    @type = 'mcq',
    @best_answer = NULL,
    @ins_ssn = 9001,
    @course_id = 101;
go
/*############################################################################*/

--sp_Choice_Add
CREATE OR ALTER PROC dbo.sp_Choice_Add
      @question_id INT
    , @choice_id INT
    , @choice_text NVARCHAR(50)
    , @iscorrect INT      -- 1 = correct , 0 = wrong
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.questions WHERE question_id = @question_id)
    BEGIN
        RAISERROR('Question not found.',16,1);
        RETURN;
    END

    IF EXISTS (
        SELECT 1 FROM dbo.Question_choice
        WHERE question_id=@question_id AND choice_id=@choice_id
    )
    BEGIN
        RAISERROR('Choice already exists.',16,1);
        RETURN;
    END

    INSERT INTO dbo.Question_choice
    (question_id, choice_id, choice_text, iscorrect)
    VALUES
    (@question_id, @choice_id, @choice_text, @iscorrect);

    SELECT *
    FROM dbo.Question_choice
    WHERE question_id=@question_id AND choice_id=@choice_id;
END
GO
EXEC dbo.sp_Choice_Add
    @question_id = 1,
    @choice_id = 2,
    @choice_text = 'Structured Query Language',
    @iscorrect = 1;
go
/*############################################################################*/
----sp_Exam_Create
CREATE OR ALTER PROC dbo.sp_Exam_Create
      @exam_id INT
    , @exam_date DATE
    , @start_time TIME
    , @end_time TIME
    , @type NVARCHAR(50)
    , @allowance_options NVARCHAR(100)
    , @course_id INT
    , @instructor_id INT
    , @branch_id INT
    , @track_id INT
    , @intake_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @exam_date IS NULL
    BEGIN
        RAISERROR('Exam date is required.',16,1);
        RETURN;
    END

    IF @start_time >= @end_time
    BEGIN
        RAISERROR('End time must be after start time.',16,1);
        RETURN;
    END

    IF @type NOT IN ('exam','corrective')
    BEGIN
        RAISERROR('Invalid exam type.',16,1);
        RETURN;
    END


    IF EXISTS (SELECT 1 FROM dbo.Exam WHERE exam_id=@exam_id)
    BEGIN
        RAISERROR('Exam already exists.',16,1);
        RETURN;
    END


    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id=@course_id)
    BEGIN
        RAISERROR('Invalid course_id.',16,1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Instructor WHERE ins_ssn=@instructor_id)
    BEGIN
        RAISERROR('Invalid instructor.',16,1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Branch_track
        WHERE branch_id=@branch_id AND track_id=@track_id
    )
    BEGIN
        RAISERROR('Invalid branch/track combination.',16,1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Intake
        WHERE intake_id=@intake_id
          AND branch_id=@branch_id
          AND track_id=@track_id
    )
    BEGIN
        RAISERROR('Intake does not match branch/track.',16,1);
        RETURN;
    END

    INSERT INTO dbo.Exam
    (exam_id, exam_date, start_time, end_time, type,
     allowance_options, course_id, instructor_id,
     branch_id, track_id, intake_id)
    VALUES
    (@exam_id, @exam_date, @start_time, @end_time, @type,
     @allowance_options, @course_id, @instructor_id,
     @branch_id, @track_id, @intake_id);

    SELECT * FROM dbo.Exam WHERE exam_id=@exam_id;

END
GO
EXEC dbo.sp_Exam_Create
    @exam_id = 5,
    @exam_date = '2026-03-01',
    @start_time = '09:00',
    @end_time = '12:00',
    @type = 'exam',
    @allowance_options = 1,
    @course_id = 101,
    @instructor_id = 9001,
    @branch_id = 1,
    @track_id = 1,
    @intake_id = 1;
go
/*############################################################################*/
-- sp_Exam_AddQuestion
CREATE OR ALTER PROC dbo.sp_Exam_AddQuestion
      @exam_id INT
    , @question_id INT
    , @question_degree INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @question_degree <= 0
    BEGIN
        RAISERROR('Question degree must be greater than zero.',16,1);
        RETURN;
    END


    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE exam_id=@exam_id)
    BEGIN
        RAISERROR('Exam not found.',16,1);
        RETURN;
    END


    IF NOT EXISTS (SELECT 1 FROM dbo.questions WHERE question_id=@question_id)
    BEGIN
        RAISERROR('Question not found.',16,1);
        RETURN;
    END



    IF EXISTS (
        SELECT 1 FROM dbo.Exam_questions
        WHERE exam_id=@exam_id AND question_id=@question_id
    )
    BEGIN
        RAISERROR('Question already added to this exam.',16,1);
        RETURN;
    END

    INSERT INTO dbo.Exam_questions
    (exam_id, question_id, question_degree)
    VALUES
    (@exam_id, @question_id, @question_degree);

    SELECT *
    FROM dbo.Exam_questions
    WHERE exam_id=@exam_id AND question_id=@question_id;

END
GO
EXEC dbo.sp_Exam_AddQuestion
    @exam_id = 5,
    @question_id = 1,
    @question_degree = 10;
go
/*############################################################################*/
--- sp_Exam_ValidateTotalDegree
CREATE OR ALTER PROC dbo.sp_Exam_ValidateTotalDegree
    @exam_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE exam_id=@exam_id)
    BEGIN
        RAISERROR('Exam not found.',16,1);
        RETURN;
    END

    DECLARE @actual_total INT;

    SELECT @actual_total = SUM(question_degree)
    FROM dbo.Exam_questions
    WHERE exam_id=@exam_id;

    IF @actual_total IS NULL
        SET @actual_total = 0;

    PRINT 'Total Degree of Exam:';
    SELECT @actual_total AS total_degree;

END
GO

EXEC dbo.sp_Exam_ValidateTotalDegree
    @exam_id = 5;
go
/*############################################################################*/
--sp_Exam_AssignStudent
CREATE OR ALTER PROC dbo.sp_Exam_AssignStudent
    @st_ssn INT,
    @exam_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE st_ssn=@st_ssn)
    BEGIN
        RAISERROR('Student not found.',16,1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE exam_id=@exam_id)
    BEGIN
        RAISERROR('Exam not found.',16,1);
        RETURN;
    END

    IF EXISTS (
        SELECT 1 FROM dbo.student_exam
        WHERE st_ssn=@st_ssn AND exam_id=@exam_id
    )
    BEGIN
        RAISERROR('Student already assigned to this exam.',16,1);
        RETURN;
    END

    DECLARE @exam_date DATE;

    SELECT @exam_date = exam_date
    FROM dbo.Exam
    WHERE exam_id=@exam_id;

    IF @exam_date < CAST(GETDATE() AS DATE)
    BEGIN
        RAISERROR('Cannot assign student. Exam already started or finished.',16,1);
        RETURN;
    END

    INSERT INTO dbo.student_exam
    (st_ssn, exam_id)
    VALUES
    (@st_ssn, @exam_id);

    SELECT *
    FROM dbo.student_exam
    WHERE st_ssn=@st_ssn AND exam_id=@exam_id;

END
GO
EXEC dbo.sp_Exam_AssignStudent
    @st_ssn = 10002,
    @exam_id = 5;

go
/*############################################################################*/
---- sp_Student_GetUpcomingExams
CREATE PROCEDURE dbo.sp_Student_GetUpcomingExams
    @st_ssn INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE ST_SSN=@st_ssn)
    BEGIN
        RAISERROR('Student not found.',16,1);
        RETURN;
    END

    SELECT 
        e.exam_id,
        e.exam_date,
        e.start_time,
        e.end_time,
        e.type
    FROM dbo.student_exam se
    JOIN dbo.Exam e 
        ON e.exam_id = se.exam_id
    WHERE se.st_ssn = @st_ssn
      AND e.exam_date >= CAST(GETDATE() AS DATE);

END
GO
EXEC dbo.sp_Student_GetUpcomingExams
    @st_ssn = 10001;
go
/*############################################################################*/
---sp_Student_GetExamPaper
CREATE OR ALTER PROC dbo.sp_Student_GetExamPaper
    @st_ssn INT,
    @exam_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @exam_date DATE,
            @start_time TIME,
            @end_time TIME;

    IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE ST_SSN=@st_ssn)
    BEGIN
        RAISERROR('Student not found.',16,1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 
        FROM dbo.student_exam
        WHERE st_ssn=@st_ssn AND exam_id=@exam_id
    )
    BEGIN
        RAISERROR('Student not assigned to this exam.',16,1);
        RETURN;
    END

    SELECT 
        @exam_date = exam_date,
        @start_time = start_time,
        @end_time = end_time
    FROM dbo.Exam
    WHERE exam_id = @exam_id;

    IF @exam_date > CAST(GETDATE() AS DATE)
    BEGIN
        RAISERROR('Exam has not started yet.',16,1);
        RETURN;
    END

    IF @exam_date = CAST(GETDATE() AS DATE)
       AND CAST(GETDATE() AS TIME) > @end_time
    BEGIN
        RAISERROR('Exam time is over.',16,1);
        RETURN;
    END

    SELECT 
        ROW_NUMBER() OVER (ORDER BY q.question_id) AS question_number,
        q.question_id,
        q.question_text,
        q.type,
        eq.question_degree,
        qc.choice_id,
        qc.choice_text
    FROM dbo.Exam_questions eq
    JOIN dbo.questions q
        ON q.question_id = eq.question_id
     left JOIN dbo.Question_choice qc
        ON qc.question_id = q.question_id
    WHERE eq.exam_id = @exam_id
    ORDER BY q.question_id;

END
GO
/*############################################################################*/
--sp_Student_SubmitAnswer
CREATE OR ALTER PROC dbo.sp_Student_SubmitAnswer
      @st_ssn INT
    , @exam_id INT
    , @question_id INT
    , @choice_id INT
AS
BEGIN
    SET NOCOUNT ON;

    /*  ?????? ???? ???????? */
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.student_exam
        WHERE st_ssn = @st_ssn
          AND exam_id = @exam_id
    )
    BEGIN
        RAISERROR('Student is not assigned to this exam.',16,1);
        RETURN;
    END

    /*  ?????? ??? ???????? ? ????? */
    DECLARE @question_degree INT;

    SELECT @question_degree = question_degree
    FROM dbo.Exam_questions
    WHERE exam_id = @exam_id
      AND question_id = @question_id;

    IF @question_degree IS NULL
    BEGIN
        RAISERROR('Question is not part of this exam.',16,1);
        RETURN;
    END

    /*  ???????? ???? ?????? ? ?? ??/??? */
    DECLARE @iscorrect INT;

    SELECT @iscorrect = iscorrect
    FROM dbo.Question_choice
    WHERE question_id = @question_id
      AND choice_id = @choice_id;

    IF @iscorrect IS NULL
    BEGIN
        RAISERROR('Invalid choice for this question.',16,1);
        RETURN;
    END

    /*  ???? ?????? */
    DECLARE @mark INT;
    IF @iscorrect = 1
        SET @mark = @question_degree;
    ELSE
        SET @mark = 0;

    /* ?? ????? ????? ?????? ?????? -> UPDATE */
    IF EXISTS (
        SELECT 1
        FROM dbo.Student_answers
        WHERE st_ssn = @st_ssn
          AND exam_id = @exam_id
          AND question_id = @question_id
    )
    BEGIN
        UPDATE dbo.Student_answers
        SET 
            choice_id = @choice_id,
            iscorrect = @iscorrect,
            mark      = @mark,
            answer_text = NULL
        WHERE st_ssn = @st_ssn
          AND exam_id = @exam_id
          AND question_id = @question_id;
    END
    ELSE
    BEGIN
        /* INSERT  */
        DECLARE @new_id INT;
        SELECT @new_id = ISNULL(MAX(answer_id),0) + 1
        FROM dbo.Student_answers;

        INSERT INTO dbo.Student_answers
            (answer_id, answer_text, iscorrect, mark, st_ssn, exam_id, question_id, choice_id)
        VALUES
            (@new_id, NULL, @iscorrect, @mark, @st_ssn, @exam_id, @question_id, @choice_id);
    END

    /*  ??? ??????? */
    SELECT *
    FROM dbo.Student_answers
    WHERE st_ssn = @st_ssn
      AND exam_id = @exam_id
      AND question_id = @question_id;
END
GO
/*############################################################################*/
----sp_Student_SubmitExam
CREATE OR ALTER PROC dbo.sp_Student_SubmitExam
    @st_ssn INT,
    @exam_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.student_exam
        WHERE st_ssn=@st_ssn
          AND exam_id=@exam_id
    )
    BEGIN
        RAISERROR('Student not assigned to this exam.',16,1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_answers
        WHERE st_ssn=@st_ssn
          AND exam_id=@exam_id
    )
    BEGIN
        RAISERROR('Student has not answered any questions.',16,1);
        RETURN;
    END

    SELECT 
        @st_ssn AS student_id,
        @exam_id AS exam_id,
        SUM(mark) AS total_mark
    FROM dbo.Student_answers
    WHERE st_ssn=@st_ssn
      AND exam_id=@exam_id;

END
GO

EXEC dbo.sp_Student_SubmitExam
    @st_ssn = 10002,
    @exam_id = 7001;
go

