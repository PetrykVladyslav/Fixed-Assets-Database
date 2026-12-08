--1
CREATE SEQUENCE GEN_Report_Number
    START WITH 1020
    INCREMENT BY 1
    MINVALUE 1000
    NO MAXVALUE
    CACHE 20;

DECLARE @new_report_number INT = NEXT VALUE FOR GEN_Report_Number;

INSERT INTO Reports (ID_report, date_creation, report_type, report_object)
VALUES (@new_report_number, GETDATE(), N'Звіт по обслуговуванню', N'Новий кран');

SELECT *
FROM Reports
WHERE ID_report = @new_report_number;

--2
CREATE SEQUENCE GEN_Inspection_Serial
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    NO MAXVALUE
    CYCLE;

DECLARE @serial_number INT = NEXT VALUE FOR GEN_Inspection_Serial;

INSERT INTO Inspection (ID_means, inspection_date, inspector_name, inspection_result)
VALUES (101, GETDATE(), N'Іваненко П.П.', CONCAT('Огляд №', @serial_number, ': Без зауважень'));

SELECT TOP 2 *
FROM Inspection
ORDER BY inspection_date DESC;