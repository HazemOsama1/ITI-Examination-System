CREATE OR ALTER TRIGGER trg_ValidateExamTotalDegree
ON dbo.Exam_questions
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @exam_id INT;
    SELECT @exam_id = exam_id FROM inserted;

    DECLARE @total_degree INT;
    DECLARE @max_degree INT;

    SELECT @total_degree = SUM(question_degree)
    FROM dbo.Exam_questions
    WHERE exam_id = @exam_id;

    SELECT @max_degree = c.max_degree
    FROM dbo.Exam e
    JOIN dbo.Course c ON c.course_id = e.course_id
    WHERE e.exam_id = @exam_id;

    IF @total_degree > @max_degree
    BEGIN
        RAISERROR('Total exam degree exceeds course max degree.',16,1);
        ROLLBACK TRANSACTION;
    END
END
GO
/*############################################################################*/

CREATE OR ALTER TRIGGER trg_PreventAnswerOutsideExamTime
ON dbo.Student_answers
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @exam_id INT;
    DECLARE @now DATETIME = GETDATE();
    DECLARE @start DATETIME;
    DECLARE @end DATETIME;

    SELECT @exam_id = exam_id FROM inserted;

    SELECT 
        @start = CAST(exam_date AS DATETIME) + CAST(start_time AS DATETIME),
        @end   = CAST(exam_date AS DATETIME) + CAST(end_time AS DATETIME)
    FROM dbo.Exam
    WHERE exam_id = @exam_id;

    IF @now < @start OR @now > @end
    BEGIN
        RAISERROR('Cannot submit answer outside exam time.',16,1);
        RETURN;
    END

    INSERT INTO dbo.Student_answers
    SELECT * FROM inserted;
END
GO
/*############################################################################*/

CREATE OR ALTER TRIGGER trg_PreventDeleteQuestionWithAnswers
ON dbo.questions
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_answers sa
        JOIN deleted d ON d.question_id = sa.question_id
    )
    BEGIN
        RAISERROR('Cannot delete question that has student answers.',16,1);
        RETURN;
    END

    DELETE q
    FROM dbo.questions q
    JOIN deleted d ON d.question_id = q.question_id;
END
GO

/*############################################################################*/

CREATE OR ALTER TRIGGER trg_PreventDeleteExamWithAnswers
ON dbo.Exam
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_answers sa
        JOIN deleted d ON d.exam_id = sa.exam_id
    )
    BEGIN
        RAISERROR('Cannot delete exam with student answers.',16,1);
        RETURN;
    END

    DELETE e
    FROM dbo.Exam e
    JOIN deleted d ON d.exam_id = e.exam_id;
END
GO

/*############################################################################*/
