-- 1 a scalar function
-- Create a function to number the missions between two
-- difficulty scores given as parameter

GO
CREATE FUNCTION countMissions(@startScore INT, @endScore INT)
RETURNS INT AS
BEGIN
DECLARE @count INT = 0
SELECT @count = Count(*) FROM Missions
WHERE difficulty BETWEEN @startScore AND @endScore
RETURN @count
END
GO
-- run the code

Print(dbo.countMissions(4, 10)) -- Execute this line


-- b) inline table-valued function
-- create a function which should return the missions locations found for the spy id = 1

GO
CREATE FUNCTION ufMissionsLocation(@spyid INT)
RETURNS TABLE AS
RETURN
	SELECT location
	FROM Missions m, Tasks t
	WHERE spyId = @spyId AND m.mid = t.mid
GO
SELECT *
FROM ufMissionsLocation(1)

-- to make it more efficient -> use joins
-- ALTER the function above with a better function
GO
ALTER FUNCTION ufMissionsLocation(@spyid INT)
RETURNS TABLE AS
RETURN
	SELECT location
	--FROM Missions m, Tasks t
	--WHERE spyId = @spyId AND m.mid = t.mid
	FROM Missions m INNER JOIN Tasks t ON m.mid = t.mid
	WHERE spyId = @spyId
GO
SELECT *
FROM ufMissionsLocation(1)





-- c) multi-statement table valued function
-- create a function that should return the task description, spyid and mid for all spies
-- with a certain age given as parameter
-- if there are no tasks found - return a suitable message
GO
CREATE FUNCTION taskSpies(@age INT)
RETURNS @result Table (taskDescription VARCHAR(200), spyId INT, mid INT) 
AS
BEGIN
	INSERT INTO @result
	SELECT taskDesc, spyId, mid
	FROM Tasks t INNER JOIN Spies s ON t.spyId = s.id
	WHERE s.age = @age 
	IF @@row_count = 0
	INSERT INTO @result VALUES ('No tasks found', 0, 0)
	RETURN
END
GO

--

SELECT *
FROM taskSpies(22)



-- VIEWS
-- virtual tables
-- tuples are not stored in memory

-- create a view which returns the
GO
CREATE VIEW missionLoc AS
SELECT m.location, count(*) AS nrTasks
FROM Missions m INNER JOIN Tasks t ON m.mid = t.mid
GROUP BY m.location
HAVING count(*) >= 2

SELECT * FROM missionLoc



-- System catalog
-- sys.objects
-- sys.messages
-- sys.tables
-- ..

SELECT * 
FROM sys.messages

SELECT * 
FROM sys.objects
-- info about all objects




-- TRIGGERS


SELECT * FROM Books
SELECT * FROM BooksBoughtLog
SELECT * FROM BooksSoldLog

GO
CREATE TRIGGER deleteBook
ON Books
FOR delete
AS BEGIN
	INSERT INTO BooksBoughtLog
	SELECT deleted.title, GETDATE(), deleted.quantity
	FROM deleted
END
GO


delete from Books Where bid = 100




--

CREATE TRIGGER whenUpdateBook
ON Books
FOR UPDATE
AS BEGIN
SET NOCOUNT ON
INSERT INTO BooksBoughtLog
SELECT inserted.title, GETDATE(), inserted.quantity - deleted.quantity
FROM inserted i INNER JOIN deteled d ON i.bid = d.bid
WEHRE i.quantity > d.quantity

INSERT INTO BooksSoldLog
SELECT i.title, GETDATE(), d.quantity - i.quantity
FROM inserted i INNER JOIN deleted d
ON i.bid = d.bid
WHERE d.qauntity > i.qauntity
END
GO

drop trigger whenUpdateBook

UPDATE Books
SET quantity = quantity * 0.9
WHERE bid = 37;

-- 