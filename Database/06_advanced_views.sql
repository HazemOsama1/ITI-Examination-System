use ITI_Examination_System
go
/*VW_StudentProfile*/
create or alter view VW_StudentProfile
as 
select 
	s.ST_SSN ,
	s.Fname ,
	s.Lname ,
	s.gender,
	s.address,
	s.date_of_birth,
	s.Age,
	s.email,
	s.phone,
	t.track_name,
	b.branch_name,
	i.intake_name,
	d.department_name
from Student s 
	join Branch_track bt on 
		bt.branch_id= s.branch_id and
		bt.track_id=s.track_id
	join Branch b  on 
		b.branch_id= bt.branch_id
	join Track t   on 
		t.track_id=bt.track_id
	join Intake i  on 
		i.intake_id=s.intake_id
	join Department d on
		d.department_id=t.department_id
go
/* VW_ExamDetails
Output columns:
•	exam_id, exam_date, start_time, end_time, type, allowance_options
•	course_id, course_name
•	instructor_id, instructor_full_name
•	intake_id, intake_name
•	branch_id, branch_name
•	track_id, track_name
*/
create or alter view VW_ExamDetails 
as 
select 
	e.exam_id, 
	e.exam_date,	
	e.start_time, 
	e.end_time, 
	e.type, 
	e.allowance_options,
	c.course_id,
	c.course_name,
	i.ins_ssn as instructor_id,
	concat(i.fname,' ',i.lname) as instructor_full_name ,
	tk.intake_id,
	tk.intake_name,
	bt.branch_id,
	b.branch_name,
	bt.track_id,
	t.track_name
from Exam e
	join Course c on
		c.course_id=e.course_id
	join Instructor i on
		i.ins_ssn =e.instructor_id
	join Branch_track bt on
		bt.branch_id= e.branch_id and
		bt.track_id=e.track_id
	join Branch b on
		b.branch_id=bt.branch_id
	join Track t on
		t.track_id=bt.track_id
	join Intake tk on 
		tk.intake_id=e.intake_id
go
/* VW_ExamPaper
Output columns:
•	exam_id
•	question_id, question_text, type
•	question_degree
•	choice_id, choice_text, iscorrect (???? NULL ?? ?????? Text)
*/
create or alter view VW_ExamPaper
as
select 
	e.exam_id,
	q.question_id,
	q.question_text,
	q.type,
	eq.question_degree,
	qc.choice_id,
	qc.choice_text,
	qc.iscorrect
from Exam e 
	join Exam_questions eq 
		on e.exam_id =eq.exam_id 
	join questions q 
		on q.question_id= eq.question_id
	left join Question_choice qc 
		on q.question_id=qc.question_id
go
/*VW_TracksByDepartment
Output columns:
•	department_id, department_name
•	track_id, track_name
*/
create or alter view VW_TracksByDepartment
as
select 
	d.department_id,
	d.department_name,
	t.track_id,
	t.track_name
from Track t 
	join Department d 
		on d.department_id =t.department_id
go
/* VW_BranchesByDepartment
Output columns:
•	department_id, department_name
•	branch_id, branch_name
*/
create or alter view VW_BranchesByDepartment
as
select 
	d.department_id,
	d.department_name,
	b.branch_id,
	b.branch_name
from Branch b 
	join Department d 
		on d.department_id =b.department_id
go
/* VW_IntakesDetails
Output columns:
•	intake_id, intake_name, intake_year
•	branch_id, branch_name
•	track_id, track_name
•	department_id, department_name
*/
create or alter view VW_IntakesDetails
as
select 
		i.intake_id, 
		i.intake_name, 
		i.intake_year,
		bt.branch_id,
		b.branch_name,
		bt.track_id,
		t.track_name,
		b.department_id,
		d.department_name
from Intake i 
		join Branch_track bt 
			on bt.branch_id=i.branch_id and bt.track_id=i.track_id
		join Branch b 
			on b.branch_id=bt.branch_id
		join track t 
			on t.track_id=bt.track_id
		join Department d 
			on d.department_id = b.department_id
go
/*VW_QuestionPool
Output columns:
•	question_id, question_text, type
•	course_id, course_name
•	ins_ssn, instructor_full_name
*/
CREATE OR ALTER VIEW VW_QuestionPool
AS
SELECT
    q.question_id,
    q.question_text,
    q.type,
    c.course_id,
    c.course_name,
    i.ins_ssn,
    CONCAT(i.fname, ' ', i.lname) AS instructor_full_name
FROM questions q
JOIN Course c
    ON c.course_id = q.course_id
JOIN Instructor i
    ON i.ins_ssn = q.ins_ssn;
go
/*VW_InstructorCoursesByYear
Output columns:
•	ins_ssn
•	instructor_full_name
•	course_id, course_name
•	year
*/
CREATE OR ALTER VIEW VW_InstructorCoursesByYear
as
select 
	i.ins_ssn,
	concat(i.fname,' ',i.lname) as instructor_full_name,
	c.course_id,c.course_name,
	ic.year
from Instructor i 
	join Instructor_course ic 
		on i.ins_ssn=ic.ins_ssn
	join Course c 
		on c.course_id=ic.course_id
go
/*VW_QuestionChoices
Output columns:
•	question_id
•	choice_id, choice_text, iscorrect
*/
CREATE OR ALTER VIEW VW_QuestionChoices
AS
SELECT
    q.question_id,
    qc.choice_id,
    qc.choice_text,
    qc.iscorrect
FROM questions q
JOIN Question_choice qc
    ON q.question_id = qc.question_id;
go
/*VW_StudentExamResult
Output columns:
•	st_ssn
•	exam_id
•	student_total_mark (????? marks ?? Student_answers)
•	exam_total_mark (????? question_degree ?? Exam_questions)
•	percentage (???????)
*/
CREATE OR ALTER VIEW VW_StudentExamResult
AS
SELECT
    se.st_ssn,
    se.exam_id,
    SUM(sa.mark) AS student_total_mark,
    SUM(eq.question_degree) AS exam_total_mark
FROM student_exam se
JOIN Student_answers sa
    ON se.exam_id = sa.exam_id
   AND se.st_ssn = sa.st_ssn
JOIN Exam_questions eq
    ON eq.exam_id = se.exam_id
   AND eq.question_id = sa.question_id
GROUP BY
    se.st_ssn,
    se.exam_id;
go
/*VW_StudentUpcomingExams
Output columns:
•	st_ssn
•	exam_id, exam_date, start_time, end_time
•	course_name
•	instructor_full_name
•	type
*/
CREATE OR ALTER VIEW VW_StudentUpcomingExams
AS
SELECT 
	se.st_ssn,
	se.exam_id,
	e.exam_date,
	e.start_time,
	e.end_time,
	e.type,
	c.course_name,concat(i.fname,' ',i.lname) as instructor_full_name
from student_exam se 
	join Exam e 
		on e.exam_id=se.exam_id
	join Course c 
		on c.course_id =e.course_id
	join Instructor i 
		on i.ins_ssn=e.instructor_id
go
/*12) VW_TextAnswersQueue
Output columns:
•	exam_id, st_ssn, question_id
•	question_text
•	answer_text
•	mark (?? NULL ???? ??? ???????)
???? ??? ??????? ?? text ??? ?? ?????? ?? ??????
*/
CREATE OR ALTER VIEW VW_TextAnswersQueue
as
select 
	se.st_ssn,
	se.exam_id,
	q.question_id,
	q.question_text,
	sa.answer_text,
	sa.mark
from student_exam se 
	join Student_answers sa 
		on sa.exam_id=se.exam_id
	join questions q 
		on q.question_id=sa.question_id
where	q.type='text' 
		and sa.mark is null
