--1
-- INSTEAD OF UPDATE
CREATE TRIGGER trg_InsteadOfUpdate_MainMeans_PriseCheck
ON Main_means
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS (SELECT * FROM inserted WHERE prise < 0)
    BEGIN
        RAISERROR('Ціна основного засобу не може бути від’ємною!', 16, 1);
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        -- Виконуємо фактичне оновлення, якщо перевірка пройшла
        UPDATE Main_means
        SET prise = i.prise
        FROM inserted i
        WHERE Main_means.ID_means = i.ID_means;
    END
END;
GO

UPDATE Main_means
SET prise = -1000
WHERE ID_means = 1053;
GO

--2
CREATE OR ALTER TRIGGER trg_DDL_Changes
ON DATABASE
FOR CREATE_TABLE, DROP_TABLE, ALTER_TABLE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @event NVARCHAR(MAX) = EVENTDATA().value('(/EVENT_INSTANCE/TSQLCommand/CommandText)[1]', 'NVARCHAR(MAX)');
    DECLARE @objectName NVARCHAR(255) = EVENTDATA().value('(/EVENT_INSTANCE/ObjectName)[1]', 'NVARCHAR(255)');
    DECLARE @eventType NVARCHAR(100) = EVENTDATA().value('(/EVENT_INSTANCE/EventType)[1]', 'NVARCHAR(100)');
    PRINT 'DDL команда була виконана: ' + @event;
    PRINT 'Тип події: ' + @eventType + ', Об’єкт: ' + @objectName;
    IF @eventType = 'DROP_TABLE' AND @objectName = 'Providers'
    BEGIN
        RAISERROR('Видалення таблиці Providers заборонено політикою бази даних!', 16, 1);
        -- Команду буде скасовано
    END
END;
GO

-- Приклади
CREATE TABLE Test_Assets (
    ID INT PRIMARY KEY,
    Name NVARCHAR(100)
);
ALTER TABLE Test_Assets ADD WarrantyPeriod INT;
ALTER TABLE Test_Assets
ALTER COLUMN Name NVARCHAR(255);
GO
ALTER TABLE Test_Assets
DROP COLUMN WarrantyPeriod;
GO
DROP TABLE Test_Assets;
DROP TABLE Providers; 

--3
-- AFTER INSERT
CREATE TABLE Log_Assets_Insert (
    LogID INT IDENTITY PRIMARY KEY,
    ID_means INT,
    Name NVARCHAR(100),
    InsertedAt DATETIME DEFAULT GETDATE()
);
GO

CREATE TRIGGER trg_AfterInsert_MainMeans
ON Main_means
AFTER INSERT
AS
BEGIN
    INSERT INTO Log_Assets_Insert (ID_means, Name)
    SELECT ID_means, name
    FROM inserted;
END;
GO

INSERT INTO Main_means (ID_means, ID_type, ID_mat_respons_person, ID_provider, name, date_purchase, prise, place_installation, date_income)
VALUES (1053, 1, 2, 1, N'Принтер Canon LBP6000', '2022-11-10', 5400.00, N'Кабінет 102', '2022-11-15');
SELECT * FROM Log_Assets_Insert WHERE ID_means = 1053;
GO

--4
-- INSTEAD OF DELETE
ALTER TABLE Main_means ADD is_deleted BIT DEFAULT 0;
GO

CREATE TRIGGER trg_InsteadOfDelete_MainMeans
ON Main_means
INSTEAD OF DELETE
AS
BEGIN
    UPDATE Main_means
    SET is_deleted = 1
    WHERE ID_means IN (SELECT ID_means FROM deleted);
END;
GO
DELETE FROM Main_means WHERE ID_means = 1053;
SELECT is_deleted FROM Main_means WHERE ID_means = 1053;
GO

--5
-- AFTER UPDATE
CREATE TRIGGER trg_AfterUpdate_MainMeans_LogChanges
ON Main_means
AFTER UPDATE
AS
BEGIN
    IF UPDATE(prise) -- Перевіряємо, чи було оновлено поле 'prise'
    BEGIN
        INSERT INTO Log_Assets_Insert (ID_means, Name, InsertedAt)
        SELECT ID_means, 'Ціну змінено.' ,GETDATE()
        FROM inserted;
    END
END;
GO

UPDATE Main_means
SET prise = 6000.00
WHERE ID_means = 1005;
SELECT * FROM Log_Assets_Insert WHERE ID_means = 1005;
GO