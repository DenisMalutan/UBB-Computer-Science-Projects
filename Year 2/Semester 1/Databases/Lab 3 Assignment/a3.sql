USE EquipmentStore2;
GO


-- Version Tracking table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DatabaseVersion')
BEGIN
    CREATE TABLE DatabaseVersion (
        VersionNo INT
    );
    INSERT INTO DatabaseVersion (VersionNo) VALUES (0);
END
GO




-- STORED PROCEDURES: DO & UNDO OPERATIONS 


-- a. Modify the type of a column
CREATE OR ALTER PROCEDURE sp_ModifyColumnType
AS BEGIN
    ALTER TABLE Customers ALTER COLUMN Email varchar(150) NOT NULL;
END
GO

CREATE OR ALTER PROCEDURE sp_UndoModifyColumnType
AS BEGIN
    ALTER TABLE Customers ALTER COLUMN Email varchar(100) NOT NULL;
END
GO


-- b. Add / remove a column
CREATE OR ALTER PROCEDURE sp_AddColumn
AS BEGIN
    ALTER TABLE Manufacturers ADD Website varchar(255);
END
GO

CREATE OR ALTER PROCEDURE sp_UndoAddColumn
AS BEGIN
    ALTER TABLE Manufacturers DROP COLUMN Website;
END
GO


-- c. Add / remove a DEFAULT constraint
CREATE OR ALTER PROCEDURE sp_AddDefaultConstraint
AS BEGIN
    ALTER TABLE Manufacturers ADD CONSTRAINT DF_Manufacturers_Country DEFAULT 'Unknown' FOR Country;
END
GO

CREATE OR ALTER PROCEDURE sp_UndoAddDefaultConstraint
AS BEGIN
    ALTER TABLE Manufacturers DROP CONSTRAINT DF_Manufacturers_Country;
END
GO




USE EquipmentStore2;
GO

-- g. Create / drop a table 
CREATE OR ALTER PROCEDURE sp_CreateTable
AS BEGIN
    CREATE TABLE Warranties (
        WarrantyID INT NOT NULL,
        EquipmentID INT NOT NULL,
        DurationMonths INT
    );
END
GO


-- Drop Table procedure
CREATE OR ALTER PROCEDURE sp_UndoCreateTable
AS 
BEGIN
    DROP TABLE IF EXISTS Warranties;
END
GO

-- Resync your version tracker back to 0
UPDATE DatabaseVersion SET VersionNo = 0;
GO



-- d. Add / remove a primary key
CREATE OR ALTER PROCEDURE sp_AddPrimaryKey
AS BEGIN
    ALTER TABLE Warranties ADD CONSTRAINT PK_Warranties PRIMARY KEY (WarrantyID);
END
GO

CREATE OR ALTER PROCEDURE sp_UndoAddPrimaryKey
AS BEGIN
    ALTER TABLE Warranties DROP CONSTRAINT PK_Warranties;
END
GO


-- e. Add / remove a candidate key (UNIQUE)
CREATE OR ALTER PROCEDURE sp_AddCandidateKey
AS BEGIN
    ALTER TABLE Warranties ADD CONSTRAINT UQ_Warranties_Equipment UNIQUE (EquipmentID);
END
GO

CREATE OR ALTER PROCEDURE sp_UndoAddCandidateKey
AS BEGIN
    ALTER TABLE Warranties DROP CONSTRAINT UQ_Warranties_Equipment;
END
GO


-- f. Add / remove a foreign key
CREATE OR ALTER PROCEDURE sp_AddForeignKey
AS BEGIN
    ALTER TABLE Warranties ADD CONSTRAINT FK_Warranties_Equipment 
    FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID);
END
GO

CREATE OR ALTER PROCEDURE sp_UndoAddForeignKey
AS BEGIN
    ALTER TABLE Warranties DROP CONSTRAINT FK_Warranties_Equipment;
END
GO


-- MAIN VERSIONING STORED PROCEDURE

-- Receives a target version parameter and upgrades or downgrades step-by-step
CREATE OR ALTER PROCEDURE sp_GoToVersion 
    @TargetVersion INT
AS
BEGIN
    DECLARE @CurrentVersion INT;
    
    -- Get current version
    SELECT TOP 1 @CurrentVersion = VersionNo FROM DatabaseVersion;

    -- Validate input
    IF @TargetVersion < 0 OR @TargetVersion > 7
    BEGIN
        PRINT 'Invalid version. Please supply a version number between 0 and 7.';
        RETURN;
    END

    -- If we are already at the target version
    IF @CurrentVersion = @TargetVersion
    BEGIN
        PRINT 'The database is already at version ' + CAST(@TargetVersion AS VARCHAR(10));
        RETURN;
    END

    -- UPGRADE LOOP (Target > Current)
    WHILE @CurrentVersion < @TargetVersion
    BEGIN
        IF @CurrentVersion = 0 EXEC sp_ModifyColumnType;
        ELSE IF @CurrentVersion = 1 EXEC sp_AddColumn;
        ELSE IF @CurrentVersion = 2 EXEC sp_AddDefaultConstraint;
        ELSE IF @CurrentVersion = 3 EXEC sp_CreateTable;
        ELSE IF @CurrentVersion = 4 EXEC sp_AddPrimaryKey;
        ELSE IF @CurrentVersion = 5 EXEC sp_AddCandidateKey;
        ELSE IF @CurrentVersion = 6 EXEC sp_AddForeignKey;
        
        SET @CurrentVersion = @CurrentVersion + 1;
        UPDATE DatabaseVersion SET VersionNo = @CurrentVersion;
        PRINT 'Upgraded to version: ' + CAST(@CurrentVersion AS VARCHAR(10));
    END

    -- DOWNGRADE LOOP (Target < Current)
    WHILE @CurrentVersion > @TargetVersion
    BEGIN
        IF @CurrentVersion = 7 EXEC sp_UndoAddForeignKey;
        ELSE IF @CurrentVersion = 6 EXEC sp_UndoAddCandidateKey;
        ELSE IF @CurrentVersion = 5 EXEC sp_UndoAddPrimaryKey;
        ELSE IF @CurrentVersion = 4 EXEC sp_UndoCreateTable;
        ELSE IF @CurrentVersion = 3 EXEC sp_UndoAddDefaultConstraint;
        ELSE IF @CurrentVersion = 2 EXEC sp_UndoAddColumn;
        ELSE IF @CurrentVersion = 1 EXEC sp_UndoModifyColumnType;
        
        SET @CurrentVersion = @CurrentVersion - 1;
        UPDATE DatabaseVersion SET VersionNo = @CurrentVersion;
        PRINT 'Downgraded to version: ' + CAST(@CurrentVersion AS VARCHAR(10));
    END

    PRINT 'Operation complete. Database is now at version ' + CAST(@TargetVersion AS VARCHAR(10));
END
GO












EXEC sp_GoToVersion 7;


SELECT * FROM DatabaseVersion;


EXEC sp_GoToVersion 0;


EXEC sp_GoToVersion 3;




