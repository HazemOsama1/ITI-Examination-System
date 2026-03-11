SELECT
    eq.exam_id,
    q.question_id,
    q.[type],
    eq.question_degree,
    q.question_text,
    qc.choice_id,
    qc.choice_text,
    qc.iscorrect
FROM dbo.Exam_questions eq
JOIN dbo.questions q
    ON eq.question_id = q.question_id
LEFT JOIN dbo.Question_choice qc
    ON q.question_id = qc.question_id
where exam_id=7001
ORDER BY eq.exam_id, q.question_id, qc.choice_id;
