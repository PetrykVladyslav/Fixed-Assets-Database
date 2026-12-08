--Функції
--1
GO
CREATE FUNCTION dbo.CalculateResidualValue (
    @initial_price DECIMAL(18, 2),
    @amortization_percent DECIMAL(5, 2),
    @years_used INT
)
RETURNS DECIMAL(18, 2)
AS
BEGIN
    DECLARE @residual_value DECIMAL(18, 2);
    SET @residual_value = @initial_price * POWER(1 - @amortization_percent / 100, @years_used);
    RETURN ROUND(@residual_value, 2);
END;
GO
--Виклик
SELECT 
    name,
    prise AS initial_price,
    dbo.CalculateResidualValue(prise, 10, 3) AS residual_value_after_3_years
FROM 
    Main_means;
--2
GO
CREATE FUNCTION dbo.IsEmployeeActive (
    @employee_id INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @is_active BIT;
    SELECT @is_active = CASE WHEN date_end_work IS NULL THEN 1 ELSE 0 END
    FROM Materially_responsible_person
    WHERE ID_mat_respons_person = @employee_id;
    RETURN @is_active;
END;
GO
--Виклик
SELECT 
    ID_mat_respons_person,
    surname,
    dbo.IsEmployeeActive(ID_mat_respons_person) AS is_active
FROM 
    Materially_responsible_person;
--3
GO
CREATE FUNCTION dbo.FormatEmployeeName (
    @surname NVARCHAR(50),
    @first_name NVARCHAR(50),
    @patronymic NVARCHAR(50)
)
RETURNS NVARCHAR(150)
AS
BEGIN
    RETURN RTRIM(LTRIM(@surname)) + ' ' + LEFT(@first_name, 1) + '.' + 
           CASE WHEN @patronymic IS NULL THEN '' ELSE ' ' + LEFT(@patronymic, 1) + '.' END;
END;
GO
--Виклик
SELECT 
    ID_mat_respons_person,
    dbo.FormatEmployeeName(surname, first_name, patronymic) AS short_name
FROM 
    Materially_responsible_person;
--4
GO
CREATE FUNCTION dbo.GetAssetsByType (
    @type_id INT
)
RETURNS TABLE
AS
RETURN (
    SELECT 
        ID_means,
        name,
        prise,
        place_installation
    FROM 
        Main_means
    WHERE 
        ID_type = @type_id
);
GO
--Виклик
SELECT * FROM dbo.GetAssetsByType(3);
--5
GO
CREATE FUNCTION dbo.GetAmortizationByDateRange (
    @start_date DATE,
    @end_date DATE
)
RETURNS TABLE
AS
RETURN (
    SELECT 
        A.ID_means,
        M.name,
        A.amortization_percent,
        A.value_residual,
        A.date_accrual
    FROM 
        Amortization A
    JOIN 
        Main_means M ON A.ID_means = M.ID_means
    WHERE 
        A.date_accrual BETWEEN @start_date AND @end_date
);
GO
--Виклик
SELECT * FROM dbo.GetAmortizationByDateRange('2023-01-01', '2023-12-31');

--Процедури
--1
CREATE PROCEDURE #LocalGetAssetsByType
    @type_id INT
AS
BEGIN
    SELECT name, place_installation
    FROM Main_means
    WHERE ID_type = @type_id;
END;
GO
EXEC #LocalGetAssetsByType 3;
GO
--2
CREATE PROCEDURE #LocalAssetsAfterDate
    @date DATE
AS
BEGIN
    SELECT * 
    FROM Main_means
    WHERE date_income > @date;
END;
GO
EXEC #LocalAssetsAfterDate '2022-01-01';
GO
--3
CREATE PROCEDURE #LocalHighResidualAssets
    @min_value DECIMAL(18, 2)
AS
BEGIN
    SELECT MM.ID_means, MM.name, A.value_residual
    FROM Main_means MM
    JOIN Amortization A ON MM.ID_means = A.ID_means
    WHERE A.value_residual > @min_value;
END;
GO
EXEC #LocalHighResidualAssets 50000;
GO
--4
CREATE PROCEDURE usp_AddMultipleAssets
    @Count INT,
    @TypeID INT,
    @ResponsiblePersonID INT,
    @ProviderID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @i INT = 1;
    DECLARE @MaxID INT;
    SELECT @MaxID = ISNULL(MAX(ID_means), 0) FROM Main_means;
    BEGIN TRY
        BEGIN TRANSACTION;
        WHILE @i <= @Count
        BEGIN
            SET @MaxID = @MaxID + 1;
            INSERT INTO Main_means (
                ID_means,
                ID_type,
                ID_mat_respons_person,
                ID_provider,
                name,
                date_purchase,
                prise,
                place_installation,
                date_income
            )
            VALUES (
                @MaxID,
                @TypeID,
                @ResponsiblePersonID,
                @ProviderID,
                CONCAT('Основний засіб #', @MaxID),
                DATEADD(DAY, -RAND() * 365 * 5, GETDATE()), -- Випадкова дата за останні 5 років
                ROUND(RAND() * 100000 + 5000, 2), -- Випадкова вартість (5000-105000)
                'Склад ' + CAST(CEILING(RAND() * 10) AS NVARCHAR(10)),
                GETDATE()
            );
            
            SET @i = @i + 1;
        END
        PRINT CONCAT('Успішно додано ', @Count, ' записів у таблицю Main_means.');
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        PRINT 'Помилка: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

EXEC usp_AddMultipleAssets 
    @Count = 10, 
    @TypeID = 3, 
    @ResponsiblePersonID = 5, 
    @ProviderID = 8;
GO
--5
CREATE OR ALTER PROCEDURE sp_GlobalAssetsWithResponsibles
AS
BEGIN
    SELECT MM.ID_means, MM.name, MRP.surname, MRP.first_name
    INTO ##Global_Assets
    FROM Main_means MM
    JOIN Materially_responsible_person MRP
    ON MM.ID_mat_respons_person = MRP.ID_mat_respons_person;
END;
GO

EXEC sp_GlobalAssetsWithResponsibles;
SELECT * FROM ##Global_Assets;
GO