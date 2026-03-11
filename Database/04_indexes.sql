USE ITI_Examination_System;
GO
execute sp_helpindex'student'

/* =========================
   BRANCH / DEPARTMENT / TRACK
   ========================= */

    CREATE NONCLUSTERED INDEX IX_Branch_DepartmentId ON dbo.Branch(department_id);

    CREATE NONCLUSTERED INDEX IX_Track_DepartmentId ON dbo.Track(department_id);


/* =========================
   BRANCH_TRACK (junction)
   PK already on (branch_id, track_id)
   Add reverse index for queries starting with track_id
   ========================= */
    CREATE NONCLUSTERED INDEX IX_BranchTrack_Track_Branch ON dbo.Branch_track(track_id, branch_id);

/* =========================
   COURSE
   ========================= */
    CREATE NONCLUSTERED INDEX IX_Course_DepartmentId ON dbo.Course(department_id);


-- (???????) ?? ????? ?????? ????
    CREATE NONCLUSTERED INDEX IX_Course_CourseName ON dbo.Course(course_name);


/* =========================
   INSTRUCTOR
   ========================= */

-- (??????? ???) uniqueness ??? email ?? ?? ????? ?????
    CREATE UNIQUE NONCLUSTERED INDEX UX_Instructor_Email ON dbo.Instructor(email) WHERE email IS NOT NULL;


    CREATE NONCLUSTERED INDEX IX_Instructor_Name ON dbo.Instructor(lname, fname);


/* =========================
   INSTRUCTOR_COURSE
   PK on (ins_ssn, course_id, year)
   Add reverse index for course/year queries
   ========================= */
    CREATE NONCLUSTERED INDEX IX_InstructorCourse_Course_Year ON dbo.Instructor_course(course_id, [year]) INCLUDE (ins_ssn);

/* =========================
   INTAKE
   FK to Branch_track (branch_id, track_id)
   ========================= */
    CREATE NONCLUSTERED INDEX IX_Intake_BranchTrack ON dbo.Intake(branch_id, track_id);


    CREATE NONCLUSTERED INDEX IX_Intake_Name ON dbo.Intake(intake_name);


/* =========================
   STUDENT
   FKs: (branch_id, track_id) and intake_id
   ========================= */
    CREATE NONCLUSTERED INDEX IX_Student_BranchTrack ON dbo.Student(branch_id, track_id);


    CREATE NONCLUSTERED INDEX IX_Student_IntakeId ON dbo.Student(intake_id);


    CREATE NONCLUSTERED INDEX IX_Student_Name ON dbo.Student(Lname, Fname);


-- (??????? ???) uniqueness ??? email
    CREATE UNIQUE NONCLUSTERED INDEX UX_Student_Email ON dbo.Student(email) WHERE email IS NOT NULL;


/* =========================
   STUDENT_COURSE (junction)
   PK on (st_ssn, course_id)
   Add reverse index for course -> students
   ========================= */
    CREATE NONCLUSTERED INDEX IX_StudentCourse_Course_Student ON dbo.Student_course(course_id, st_ssn);

/* =========================
   QUESTIONS
   FKs: course_id, ins_ssn
   ========================= */
    CREATE NONCLUSTERED INDEX IX_Questions_CourseId ON dbo.questions(course_id);


    CREATE NONCLUSTERED INDEX IX_Questions_InstructorId ON dbo.questions(ins_ssn);


    CREATE NONCLUSTERED INDEX IX_Questions_Course_Type ON dbo.questions(course_id, [type]) INCLUDE (ins_ssn);


/* =========================
   QUESTION_CHOICE
   PK on (question_id, choice_id)
   Add filtered index to quickly find correct choice
   ========================= */
    CREATE NONCLUSTERED INDEX IX_QuestionChoice_Correct ON dbo.Question_choice(question_id) INCLUDE(choice_id)
    WHERE iscorrect = 1;


/* =========================
   EXAM
   FKs: intake_id, course_id, instructor_id, (branch_id, track_id)
   Queries: by date, by course, by intake, by instructor
   ========================= */
    CREATE NONCLUSTERED INDEX IX_Exam_CourseId ON dbo.Exam(course_id);


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Exam_InstructorId' AND object_id = OBJECT_ID('dbo.Exam'))
    CREATE NONCLUSTERED INDEX IX_Exam_InstructorId ON dbo.Exam(instructor_id);
GO

    CREATE NONCLUSTERED INDEX IX_Exam_IntakeId ON dbo.Exam(intake_id);


    CREATE NONCLUSTERED INDEX IX_Exam_BranchTrack ON dbo.Exam(branch_id, track_id);


    CREATE NONCLUSTERED INDEX IX_Exam_ExamDate ON dbo.Exam(exam_date) INCLUDE (start_time, end_time, course_id, intake_id, instructor_id);


/* =========================
   EXAM_QUESTIONS (junction)
   PK on (exam_id, question_id)
   Add reverse index for "in which exams is this question?"
   ========================= */
    CREATE NONCLUSTERED INDEX IX_ExamQuestions_Question_Exam ON dbo.Exam_questions(question_id, exam_id) INCLUDE (question_degree);


/* =========================
   STUDENT_EXAM (junction)
   PK on (st_ssn, exam_id)
   Add reverse index for exam -> students
   ========================= */
    CREATE NONCLUSTERED INDEX IX_StudentExam_Exam_Student ON dbo.student_exam(exam_id, st_ssn);


/* =========================
   STUDENT_ANSWERS
   Heavy table: filter by (st_ssn, exam_id), join by (question_id, choice_id)
   ========================= */
    CREATE NONCLUSTERED INDEX IX_StudentAnswers_StudentExam ON dbo.Student_answers(st_ssn, exam_id) INCLUDE (question_id, choice_id, mark, iscorrect);


    CREATE NONCLUSTERED INDEX IX_StudentAnswers_ExamQuestion ON dbo.Student_answers(exam_id, question_id) INCLUDE (st_ssn, choice_id, mark, iscorrect);


    CREATE NONCLUSTERED INDEX IX_StudentAnswers_QuestionChoice ON dbo.Student_answers(question_id, choice_id);


/* =========================
   USERS
   Search by username, and join by st_ssn/ins_ssn/intake_id
   ========================= */
    CREATE UNIQUE NONCLUSTERED INDEX UX_Users_Username ON dbo.Users(username) WHERE username IS NOT NULL;


    CREATE NONCLUSTERED INDEX IX_Users_Role ON dbo.Users([role]);

    CREATE NONCLUSTERED INDEX IX_Users_Student ON dbo.Users(st_ssn) WHERE st_ssn IS NOT NULL;


    CREATE NONCLUSTERED INDEX IX_Users_Instructor ON dbo.Users(ins_ssn) WHERE ins_ssn IS NOT NULL;


    CREATE NONCLUSTERED INDEX IX_Users_Intake ON dbo.Users(intake_id) WHERE intake_id IS NOT NULL;



