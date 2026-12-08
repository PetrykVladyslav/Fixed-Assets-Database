--1
-- Змінна для визначення типу операції: 'add' або 'remove'
DECLARE @operation NVARCHAR(10) = 'add'; -- або 'remove'

-- Параметри для операції 'add'
DECLARE 
    @ID_type INT = 2,
    @ID_mat_respons_person INT = 20,
    @name NVARCHAR(100) = N'Новий станок 1001',
    @date_purchase DATE = '2023-10-05',
    @ID_provider INT = 7,
    @prise DECIMAL(18,2) = 150000.00,
    @place_installation NVARCHAR(100) = N'Цех 2',
    @date_income DATE = '2023-10-10';

-- Параметр для операції 'remove'
DECLARE @ID_means INT = 1001;

BEGIN TRY
    BEGIN TRANSACTION;

    IF @operation = 'add'
    BEGIN
        IF @ID_type IS NULL OR @ID_mat_respons_person IS NULL OR @name IS NULL 
            OR @date_purchase IS NULL OR @ID_provider IS NULL OR @prise IS NULL 
            OR @place_installation IS NULL OR @date_income IS NULL
        BEGIN
            THROW 50001, 'Не всі обов’язкові параметри для додавання засобу вказані!', 1;
        END;

        DECLARE @new_ID_means INT;
        SELECT @new_ID_means = ISNULL(MAX(ID_means), 0) + 1 FROM Main_means;

        INSERT INTO Main_means (ID_means, ID_type, ID_mat_respons_person, ID_provider, name, date_purchase, prise, place_installation, date_income)
        VALUES (@new_ID_means, @ID_type, @ID_mat_respons_person, @ID_provider, @name, @date_purchase, @prise, @place_installation, @date_income);

        DECLARE @percent DECIMAL(5, 2);
        SELECT @percent = standart_amortization_percent FROM Type_main_means WHERE ID_type = @ID_type;

        INSERT INTO Amortization (ID_amortization, ID_means, ID_type, amortization_percent, date_accrual, value_residual)
        VALUES ((SELECT ISNULL(MAX(ID_amortization), 0) + 1 FROM Amortization), @new_ID_means, @ID_type, @percent, @date_income, @prise);

        INSERT INTO History_responsibility (ID_history, ID_means, ID_mat_respons_person, date_start, date_end)
        VALUES ((SELECT ISNULL(MAX(ID_history), 0) + 1 FROM History_responsibility), @new_ID_means, @ID_mat_respons_person, @date_income, NULL);

        DECLARE @report_id INT;
        SELECT @report_id = ISNULL(MAX(ID_report), 0) + 1 FROM Reports;

        INSERT INTO Reports (ID_report, date_creation, report_type, report_object)
        VALUES (@report_id, GETDATE(), N'Прийом', @name);

        INSERT INTO Details_report (ID_report_details, ID_means, ID_report)
        VALUES ((SELECT ISNULL(MAX(ID_report_details), 0) + 1 FROM Details_report), @new_ID_means, @report_id);

        INSERT INTO Responsibility_details_in_report (ID_detail_respons, ID_report, ID_mat_respons_person)
        VALUES ((SELECT ISNULL(MAX(ID_detail_respons), 0) + 1 FROM Responsibility_details_in_report), @report_id, @ID_mat_respons_person);
    END
    ELSE IF @operation = 'remove'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM Main_means WHERE ID_means = @ID_means)
        BEGIN
            THROW 50002, 'Основний засіб з вказаним ID не знайдено!', 1;
        END;

        DELETE FROM Responsibility_details_in_report
        WHERE ID_report IN (
            SELECT ID_report FROM Details_report WHERE ID_means = @ID_means
        );

        DELETE FROM Details_report WHERE ID_means = @ID_means;
        DELETE FROM Amortization WHERE ID_means = @ID_means;

        UPDATE History_responsibility
        SET date_end = GETDATE()
        WHERE ID_means = @ID_means AND date_end IS NULL;

        DELETE FROM History_responsibility WHERE ID_means = @ID_means;

        DELETE FROM Maintenance WHERE ID_means = @ID_means;
        DELETE FROM Inspection WHERE ID_means = @ID_means;
        DELETE FROM Main_means WHERE ID_means = @ID_means;

        DECLARE @removed_report_id INT;
        SELECT @removed_report_id = ISNULL(MAX(ID_report), 0) + 1 FROM Reports;

        INSERT INTO Reports (ID_report, date_creation, report_type, report_object)
        VALUES (@removed_report_id, GETDATE(), N'Списання', N'ID засобу: ' + CAST(@ID_means AS NVARCHAR));
    END
    ELSE
    BEGIN
        THROW 50003, 'Невірний тип операції! Використовуйте "add" або "remove".', 1;
    END;

    COMMIT TRANSACTION;
    PRINT 'Операція успішно завершена.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'ПОМИЛКА: ' + ERROR_MESSAGE();
END CATCH;

-- Підтвердження додавання засобу
SELECT * FROM Main_means WHERE name = N'Новий станок 1001';

-- Підтвердження створення звіту
SELECT * FROM Reports WHERE report_object LIKE N'%Новий станок%';

--2
-- Параметри для виконання
DECLARE @PersonID INT = 12;               -- ID особи, яку звільняємо
DECLARE @NewResponsiblePersonID INT = 5; -- ID нового відповідального (NULL якщо не передаємо)
DECLARE @ReleaseDate DATE = NULL;          -- Дата звільнення (NULL = поточна дата)

BEGIN TRY
    BEGIN TRAN;
    -- Якщо дата звільнення не задана — беремо поточну
    IF @ReleaseDate IS NULL
        SET @ReleaseDate = GETDATE();
    -- Якщо вказаний новий відповідальний
    IF @NewResponsiblePersonID IS NOT NULL
    BEGIN
        UPDATE Main_means
        SET ID_mat_respons_person = @NewResponsiblePersonID
        WHERE ID_mat_respons_person = @PersonID;
        DECLARE @NewHistoryID INT;
        SELECT @NewHistoryID = ISNULL(MAX(ID_history), 0) FROM History_responsibility;
        INSERT INTO History_responsibility (ID_history, ID_means, ID_mat_respons_person, date_start, date_end)
        SELECT 
            ROW_NUMBER() OVER (ORDER BY MM.ID_means) + @NewHistoryID,
            MM.ID_means,
            @NewResponsiblePersonID,
            @ReleaseDate,
            NULL
        FROM Main_means MM
        WHERE MM.ID_mat_respons_person = @NewResponsiblePersonID;
    END
    UPDATE Materially_responsible_person
    SET date_end_work = @ReleaseDate
    WHERE ID_mat_respons_person = @PersonID;
    UPDATE History_responsibility
    SET date_end = @ReleaseDate
    WHERE ID_mat_respons_person = @PersonID AND date_end IS NULL;

    COMMIT TRAN;
    PRINT 'Транзакція успішно виконана. Особа звільнена, активи передані (якщо потрібно).';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;
    PRINT 'ПОМИЛКА: ' + ERROR_MESSAGE();
END CATCH;

SELECT ID_mat_respons_person, date_end_work FROM Materially_responsible_person WHERE ID_mat_respons_person = 12; -- Перевірити date_end_work
SELECT ID_means, ID_mat_respons_person FROM Main_means WHERE ID_mat_respons_person = 5; -- Перевірити перепризначені активи
SELECT ID_means, ID_mat_respons_person, date_end FROM History_responsibility WHERE ID_mat_respons_person = 12; -- Перевірити, що date_end оновлено
--3
BEGIN TRANSACTION;
BEGIN TRY
    DECLARE @Counter INT = 1;
    DECLARE @TotalRows INT = 10000;
    -- Отримуємо реальні ID_means у тимчасову таблицю
    IF OBJECT_ID('tempdb..#AssetIDs') IS NOT NULL DROP TABLE #AssetIDs;
    SELECT ID_means INTO #AssetIDs FROM Main_means;
    WHILE @Counter <= @TotalRows
    BEGIN
        -- Генерація однієї вставки на кожній ітерації
        INSERT INTO Maintenance (ID_means, maintenance_date, description, cost)
        SELECT TOP 1 
            ID_means,
            DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()),
            CASE ABS(CHECKSUM(NEWID())) % 5
                WHEN 0 THEN 'Плановий техогляд'
                WHEN 1 THEN 'Заміна мастила'
                WHEN 2 THEN 'Чистка обладнання'
                WHEN 3 THEN 'Перевірка електропроводки'
                ELSE 'Калібрування'
            END,
            CAST(ABS(CHECKSUM(NEWID())) % 50000 + 500 AS DECIMAL(10,2))
        FROM #AssetIDs
        ORDER BY NEWID(); -- випадковий засіб
        SET @Counter += 1;
    END;
    COMMIT TRANSACTION;
    PRINT 'Успішно додано ' + CAST(@TotalRows AS VARCHAR) + ' записів у Maintenance.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    PRINT 'Помилка при масовому додаванні: ' + ERROR_MESSAGE();
    PRINT 'Скасовано всі зміни.';
END CATCH;
GO