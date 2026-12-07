
UPDATE students AS s
SET class_id = target_class.class_id
FROM (VALUES
    ('7А', '7Д', 'Ученик 19'),
    ('7А', '7Д', 'Ученик 20'),
    ('7Б', '7Г', 'Ученик 20')
) AS transfers (source_name, target_name, student_name)
JOIN classes AS source_class
    ON source_class.class_name = transfers.source_name
    AND source_class.school_year = '2026-2027'
JOIN classes AS target_class
    ON target_class.class_name = transfers.target_name
    AND target_class.school_year = source_class.school_year
WHERE s.class_id = source_class.class_id
    AND s.first_name = transfers.student_name;

-- 1. Класс с наибольшим количеством учеников.
WITH class_sizes AS (
    SELECT c.class_id, c.class_name, c.school_year,
           COUNT(s.student_id) AS student_count
    FROM classes AS c
    LEFT JOIN students AS s ON s.class_id = c.class_id
    GROUP BY c.class_id, c.class_name, c.school_year
)
SELECT class_name, school_year, student_count
FROM class_sizes
WHERE student_count = (SELECT MAX(student_count) FROM class_sizes)
ORDER BY school_year, class_name;

-- 2. Предмет с наименьшей средней оценкой по школе.
WITH subject_averages AS (
    SELECT s.subject_name, AVG(g.grade_value) AS average_grade
    FROM subjects AS s
    JOIN lessons AS l ON l.subject_id = s.subject_id
    JOIN grades AS g ON g.lesson_id = l.lesson_id
    GROUP BY s.subject_id, s.subject_name
)
SELECT subject_name, ROUND(average_grade, 2) AS average_grade
FROM subject_averages
WHERE average_grade = (SELECT MIN(average_grade) FROM subject_averages)
ORDER BY subject_name;

-- 3. Количество полных лет работы каждого учителя на текущую дату.
SELECT teacher_id, last_name, first_name, middle_name, hire_date,
       EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date))::INTEGER AS years_worked
FROM teachers
ORDER BY last_name, first_name, teacher_id;

-- 4. Месяц с наибольшим количеством дней рождения учеников (1 — январь).
WITH birthdays_by_month AS (
    SELECT EXTRACT(MONTH FROM birth_date)::INTEGER AS birth_month,
           COUNT(*) AS birthday_count
    FROM students
    GROUP BY birth_month
)
SELECT birth_month, birthday_count
FROM birthdays_by_month
WHERE birthday_count = (SELECT MAX(birthday_count) FROM birthdays_by_month)
ORDER BY birth_month;


UPDATE lessons AS l
SET room = '302'
FROM classes AS c
WHERE l.class_id = c.class_id
    AND c.class_name = '7А'
    AND c.school_year = '2026-2027'
    AND l.day_of_week = 1
    AND l.lesson_number = '1'
    AND l.room = '301';

-- 5. Кабинет с наименьшим количеством занятий среди указанных в расписании.
WITH lessons_by_room AS (
    SELECT room, COUNT(*) AS lesson_count
    FROM lessons
    WHERE room IS NOT NULL AND room <> ''
    GROUP BY room
)
SELECT room, lesson_count
FROM lessons_by_room
WHERE lesson_count = (SELECT MIN(lesson_count) FROM lessons_by_room)
ORDER BY room;
