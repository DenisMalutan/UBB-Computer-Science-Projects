use sem_2026_2027

SELECT * FROM Spies
SELECT * From Tasks
select * FROM Missions

-- Find the missions which have a difficulty between 1 and 6
SELECT *
FROM Missions
where difficulty BETWEEN 1 and 6

--   Find the mission description for which we have task assigned to spy with ID 1
-- Eliminate the duplicates
SELECT DISTINCT Missions.description
FROM Tasks, Missions
where Tasks.spyId = 1 and Tasks.mid = Missions.mid
-- vs
SELECT DISTINCT Mis.description
FROM Tasks T, Missions Mis
where T.spyId = 1 and T.mid = Mis.mid


SELECT *
FROM Tasks, Missions

-- find all the spies whos real name start with 'A' 
-- has at least four letters in their names
-- compute over eighteen and body mass index

SELECT over18 = (age - 18), weight/ (height* height) AS BMI, 
AGE*5
FROM Spies
WHERE realname LIKE 'A___%' 


--find the spies whose code name is not null or have a 
-- task assigned for mission 100, show the spy ids
SELECT id
FROM Spies
WHERE codeName IS NOT NULL
UNION 
SELECT spyid
FROM Tasks
WHERE mid = 100

-- Find the ids of the spies who have a task assigned
-- for an Online mission and they do not have a task 
-- for mission 200
SELECT spyId
FROM Tasks T, Missions M
WHERE M.location = 'Online' AND T.mid = M.mid
EXCEPT 
SELECT spyId
FROM Tasks
WHERE mid = 200

SELECT spyId
FROM Tasks T, Missions M
WHERE M.location = 'Online' AND T.mid = M.mid
AND M.mid != 200


-- Find the ids of the spies who have a task assigned
-- for an Online mission and they have a task 
-- for mission 200
SELECT spyId
FROM Tasks T, Missions M
WHERE M.location = 'Online' AND T.mid = M.mid
INTERSECT 
SELECT spyId
FROM Tasks
WHERE mid = 200

SELECT spyId
FROM Tasks T, Missions M
WHERE M.location = 'Online' AND T.mid = M.mid 
AND M.mid = 200

--find the real names of the spies  that haven t been signed 
--a task for mission 200
SELECT realname
FROM Spies
WHERE ID NOT IN (
	SELECT spyId
	FROM Tasks
	Where mid=200
	)

--a task for mission 200
SELECT realname
FROM Spies S
WHERE not exists(
	SELECT spyId
	FROM Tasks T
	Where mid=200 and S.id=T.spyId 
	)

-- Find all spies older than some spy named Sam
SELECT *
FROM Spies s1
WHERE s1.age > ANY (
	SELECT s2.age
	FROM Spies s2
	Where s2.codeName = 'Sam'
)
-- Find all spies older than all spies named Sam
SELECT *
FROM Spies s1
WHERE s1.age > ALL (
	SELECT s2.age
	FROM Spies s2
	Where s2.codeName = 'Sam'
)


SELECT * 
FROM Spies S INNER JOIN Tasks T ON 
	S.id = T.spyId INNER JOIN Missions M
	ON T.mid = M.mid
--VS
SELECT * 
FROM Spies S, Tasks T, Missions M
WHERE S.id = T.spyId AND T.mid = M.mid


-- Aggregation operators
-- COUNT(*)
-- COUNT/ SUM/ AVG([DISTINCT] A)
-- MIN / MAX(A)

SELECT count(*)*2, MAX(difficulty), MIN(difficulty)
FROM Missions
WHERE mid > 100

-- Find the description of the most difficult mission
SELECT mid, description
FROM Missions
WHERE difficulty >= ALL (
	SELECT difficulty
	FROM Missions
	WHERE difficulty IS NOT NULL
)

SELECT mid, description
FROM Missions
WHERE difficulty = (
	SELECT MAX(difficulty)
	FROM Missions
	WHERE difficulty IS NOT NULL
)

-- For each mission location find the number of tasks 
-- associated and the average salary for a task
SELECT count(*) AS no_tasks, avg_salary = AVG(salary)
From Missions M,Tasks T
Where M.mid = T.mid 
GROUP BY M.location 
HAVING SUM(salary) > 2000











