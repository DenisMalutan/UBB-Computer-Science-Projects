USE EquipmentStore2;
GO


SELECT * FROM DatabaseVersion;

-- upgrade to v3
EXEC sp_GoToVersion 3;
--check
SELECT * FROM DatabaseVersion;
SELECT * FROM Manufacturers;

-- upgrade to v7
EXEC sp_GoToVersion 7;

-- check
EXEC sp_help 'Warranties'; 


EXEC sp_GoToVersion 0;


SELECT * FROM DatabaseVersion;


SELECT * FROM Warranties;