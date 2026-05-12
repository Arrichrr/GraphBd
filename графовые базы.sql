USE master;
GO
IF DB_ID('StepikGraphDB') IS NOT NULL DROP DATABASE StepikGraphDB;
CREATE DATABASE StepikGraphDB;
GO
USE StepikGraphDB;
GO

--1
CREATE TABLE Student (
    id INT NOT NULL PRIMARY KEY,
    name NVARCHAR(50) NOT NULL,
    email NVARCHAR(100)
) AS NODE;

CREATE TABLE Lesson (
    id INT NOT NULL PRIMARY KEY,
    title NVARCHAR(100) NOT NULL,
    topic NVARCHAR(50)
) AS NODE;

CREATE TABLE Course (
    id INT NOT NULL PRIMARY KEY,
    title NVARCHAR(100) NOT NULL,
    category NVARCHAR(30)
) AS NODE;
GO

--2
drop table EnrolledIn

CREATE TABLE EnrolledIn (
    enrollment_date DATE,
    progress_percent DECIMAL(5,2)
) AS EDGE;
ALTER TABLE EnrolledIn ADD CONSTRAINT EC_EnrolledIn CONNECTION (Student TO Lesson);
GO

CREATE TABLE NextLesson (
    step_order INT,
    duration_min INT
) AS EDGE;
ALTER TABLE NextLesson ADD CONSTRAINT EC_NextLesson CONNECTION (Lesson TO Lesson);
GO

CREATE TABLE BelongsTo (
    module_number INT,
    is_required BIT DEFAULT 1
) AS EDGE;
ALTER TABLE BelongsTo ADD CONSTRAINT EC_BelongsTo CONNECTION (Lesson TO Course);
GO

--3
INSERT INTO Student (id, name, email) VALUES
(1, N'Иван Петров', 'ivan@mail.ru'), (2, N'Мария Сидорова', 'maria@mail.ru'),
(3, N'Алексей Иванов', 'alex@mail.ru'), (4, N'Ольга Кузнецова', 'olga@mail.ru'),
(5, N'Дмитрий Смирнов', 'dmitry@mail.ru'), (6, N'Елена Попова', 'elena@mail.ru'),
(7, N'Сергей Волков', 'sergey@mail.ru'), (8, N'Анна Новикова', 'anna@mail.ru'),
(9, N'Павел Морозов', 'pavel@mail.ru'), (10, N'Татьяна Лебедева', 'tanya@mail.ru');
GO

INSERT INTO Lesson (id, title, topic) VALUES
(1, N'Введение в SQL', N'Базы'), (2, N'Основы SELECT', N'Запросы'),
(3, N'Оператор WHERE', N'Фильтрация'), (4, N'JOIN и связи', N'Связи'),
(5, N'Агрегатные функции', N'Аналитика'), (6, N'Подзапросы', N'Сложные запросы'),
(7, N'Индексы', N'Оптимизация'), (8, N'Transactions', N'ACID'),
(9, N'Хранимые процедуры', N'Программирование'), (10, N'Визуализация данных', N'BI');
GO

INSERT INTO Course (id, title, category) VALUES
(1, N'SQL с нуля', N'Database'), (2, N'Продвинутый SQL', N'Database'),
(3, N'Аналитика данных', N'Data Science'), (4, N'Python для анализа', N'Data Science'),
(5, N'Machine Learning Basics', N'AI'), (6, N'Веб-разработка', N'Web'),
(7, N'DevOps практики', N'IT Ops'), (8, N'Кибербезопасность', N'Security'),
(9, N'Мобильная разработка', N'Mobile'), (10, N'Управление проектами', N'Management');
GO

--4
INSERT INTO NextLesson ($from_id, $to_id, step_order, duration_min) VALUES
((SELECT $node_id FROM Lesson WHERE id=1), (SELECT $node_id FROM Lesson WHERE id=2), 1, 45),
((SELECT $node_id FROM Lesson WHERE id=2), (SELECT $node_id FROM Lesson WHERE id=3), 2, 60),
((SELECT $node_id FROM Lesson WHERE id=3), (SELECT $node_id FROM Lesson WHERE id=4), 3, 75),
((SELECT $node_id FROM Lesson WHERE id=4), (SELECT $node_id FROM Lesson WHERE id=5), 4, 50),
((SELECT $node_id FROM Lesson WHERE id=5), (SELECT $node_id FROM Lesson WHERE id=6), 5, 80),
((SELECT $node_id FROM Lesson WHERE id=6), (SELECT $node_id FROM Lesson WHERE id=7), 6, 90),
((SELECT $node_id FROM Lesson WHERE id=7), (SELECT $node_id FROM Lesson WHERE id=8), 7, 60),
((SELECT $node_id FROM Lesson WHERE id=8), (SELECT $node_id FROM Lesson WHERE id=9), 8, 70),
((SELECT $node_id FROM Lesson WHERE id=9), (SELECT $node_id FROM Lesson WHERE id=10), 9, 55);
GO

INSERT INTO EnrolledIn ($from_id, $to_id, enrollment_date, progress_percent) VALUES
((SELECT $node_id FROM Student WHERE id=1), (SELECT $node_id FROM Lesson WHERE id=1), '2025-01-10', 100.0),
((SELECT $node_id FROM Student WHERE id=1), (SELECT $node_id FROM Lesson WHERE id=2), '2025-01-15', 85.0),
((SELECT $node_id FROM Student WHERE id=2), (SELECT $node_id FROM Lesson WHERE id=3), '2025-02-01', 50.0),
((SELECT $node_id FROM Student WHERE id=3), (SELECT $node_id FROM Lesson WHERE id=4), '2025-02-10', 30.0),
((SELECT $node_id FROM Student WHERE id=4), (SELECT $node_id FROM Lesson WHERE id=5), '2025-03-01', 100.0),
((SELECT $node_id FROM Student WHERE id=5), (SELECT $node_id FROM Lesson WHERE id=6), '2025-03-15', 70.0),
((SELECT $node_id FROM Student WHERE id=6), (SELECT $node_id FROM Lesson WHERE id=7), '2025-04-01', 20.0),
((SELECT $node_id FROM Student WHERE id=7), (SELECT $node_id FROM Lesson WHERE id=8), '2025-04-10', 100.0),
((SELECT $node_id FROM Student WHERE id=8), (SELECT $node_id FROM Lesson WHERE id=9), '2025-05-01', 40.0),
((SELECT $node_id FROM Student WHERE id=9), (SELECT $node_id FROM Lesson WHERE id=10), '2025-05-10', 90.0);
GO

INSERT INTO BelongsTo ($from_id, $to_id, module_number, is_required) VALUES
((SELECT $node_id FROM Lesson WHERE id=1), (SELECT $node_id FROM Course WHERE id=1), 1, 1),
((SELECT $node_id FROM Lesson WHERE id=2), (SELECT $node_id FROM Course WHERE id=1), 1, 1),
((SELECT $node_id FROM Lesson WHERE id=3), (SELECT $node_id FROM Course WHERE id=1), 1, 1),
((SELECT $node_id FROM Lesson WHERE id=4), (SELECT $node_id FROM Course WHERE id=2), 2, 1),
((SELECT $node_id FROM Lesson WHERE id=5), (SELECT $node_id FROM Course WHERE id=2), 2, 1),
((SELECT $node_id FROM Lesson WHERE id=6), (SELECT $node_id FROM Course WHERE id=3), 3, 1),
((SELECT $node_id FROM Lesson WHERE id=7), (SELECT $node_id FROM Course WHERE id=3), 3, 1),
((SELECT $node_id FROM Lesson WHERE id=8), (SELECT $node_id FROM Course WHERE id=5), 4, 1),
((SELECT $node_id FROM Lesson WHERE id=9), (SELECT $node_id FROM Course WHERE id=5), 4, 1),
((SELECT $node_id FROM Lesson WHERE id=10), (SELECT $node_id FROM Course WHERE id=3), 5, 0);
GO

--5
--1. "Студенты на уроках категории Database"
SELECT 
    s.id AS IdFirst, s.name AS First, CONCAT(N'ch', s.id) AS [first image name],
    c.id AS IdSecond, c.title AS Second, CONCAT(N'course', c.id) AS [second image name],
    l.title AS LessonTitle, ei.progress_percent AS Weight
FROM dbo.Student AS s, dbo.EnrolledIn AS ei, dbo.Lesson AS l, dbo.BelongsTo AS bt, dbo.Course AS c
WHERE MATCH(s-(ei)->l-(bt)->c) AND c.category = N'Database';

--2. "Последовательные уроки (цепочка из 3 шагов)"
SELECT 
    l1.id AS IdFirst, l1.title AS First, CONCAT(N'lesson', l1.id) AS [first image name],
    l2.id AS IdSecond, l2.title AS Second, CONCAT(N'lesson', l2.id) AS [second image name],
    l3.title AS ThirdLesson, nl1.duration_min AS Duration
FROM dbo.Lesson AS l1, dbo.NextLesson AS nl1, dbo.Lesson AS l2, dbo.NextLesson AS nl2, dbo.Lesson AS l3
WHERE MATCH(l1-(nl1)->l2-(nl2)->l3) AND nl1.step_order <= 6;

--3. "Студенты с прогрессом >50% и их следующий урок"
SELECT 
    s.id AS IdFirst, s.name AS First, CONCAT(N'ch', s.id) AS [first image name],
    l2.id AS IdSecond, l2.title AS Second, CONCAT(N'lesson', l2.id) AS [second image name],
    l1.title AS CurrentLesson, ei.progress_percent AS Weight
FROM dbo.Student AS s, dbo.EnrolledIn AS ei, dbo.Lesson AS l1, dbo.NextLesson AS nl, dbo.Lesson AS l2
WHERE MATCH(s-(ei)->l1-(nl)->l2) AND ei.progress_percent > 50.0;

SELECT 
    c.id AS IdFirst, c.title AS First, CONCAT(N'Course', c.id) AS [first image name],
    s.id AS IdSecond, s.name AS Second, CONCAT(N'Student', s.id) AS [second image name],
    l.title AS LessonTitle, bt.module_number AS Module
FROM dbo.Course AS c, dbo.BelongsTo AS bt, dbo.Lesson AS l, dbo.EnrolledIn AS ei, dbo.Student AS s
WHERE MATCH(c<-(bt)-l<-(ei)-s) AND c.category = N'Data Science';

SELECT 
    l1.id AS IdFirst, l1.title AS First, CONCAT(N'Lesson', l1.id) AS [first image name],
    c.id AS IdSecond, c.title AS Second, CONCAT(N'Course', c.id) AS [second image name],
    l2.title AS NextLesson, nl.step_order AS StepOrder
FROM dbo.Lesson AS l1, dbo.NextLesson AS nl, dbo.Lesson AS l2, dbo.BelongsTo AS bt, dbo.Course AS c
WHERE MATCH(l1-(nl)->l2-(bt)->c) AND l1.topic = N'Запросы';
--6
WITH PathCTE AS (
    SELECT
        l_start.title AS StartLesson,
        STRING_AGG(l_next.title, ' -> ') WITHIN GROUP (GRAPH PATH) AS LearningPath,
        LAST_VALUE(l_next.title) WITHIN GROUP (GRAPH PATH) AS LastNode,
        COUNT(l_next.id) WITHIN GROUP (GRAPH PATH) AS StepsCount
    FROM Lesson AS l_start,
         NextLesson FOR PATH AS nl,
         Lesson FOR PATH AS l_next
    WHERE MATCH(SHORTEST_PATH(l_start(-(nl)->l_next)+))
      AND l_start.title = N'Введение в SQL'
)
SELECT StartLesson, LearningPath, LastNode, StepsCount
FROM PathCTE
WHERE LastNode = N'Хранимые процедуры';

SELECT 
    l_start.title AS StartLesson,
    STRING_AGG(l_next.title, ' -> ') WITHIN GROUP (GRAPH PATH) AS ShortPath,
    LAST_VALUE(l_next.title) WITHIN GROUP (GRAPH PATH) AS LastNode,
    SUM(nl.duration_min) WITHIN GROUP (GRAPH PATH) AS TotalMinutes
FROM Lesson AS l_start,
     NextLesson FOR PATH AS nl,
     Lesson FOR PATH AS l_next
WHERE MATCH(SHORTEST_PATH(l_start(-(nl)->l_next){1,3}))
  AND l_start.title = N'Введение в SQL';
GO

select @@servername