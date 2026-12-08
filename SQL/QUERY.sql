-- Запити з предметної області.
--1
DECLARE @MatResponsPersonID INT = 86;
DECLARE @Date DATE = '2023-10-01';

SELECT 
    MRP.ID_mat_respons_person,
    MRP.surname,
    MRP.first_name,
    SUM(A.value_residual) AS total_residual_value
FROM 
    Materially_responsible_person MRP
JOIN 
    Main_means MM ON MRP.ID_mat_respons_person = MM.ID_mat_respons_person
JOIN 
    Amortization A ON MM.ID_means = A.ID_means
WHERE 
    MRP.ID_mat_respons_person = @MatResponsPersonID
    AND A.date_accrual <= @Date
    AND (MRP.date_end_work IS NULL OR MRP.date_end_work >= @Date)
GROUP BY 
    MRP.ID_mat_respons_person, MRP.surname, MRP.first_name;
--2
DECLARE @Datecheck DATE = '2023-10-01';

SELECT TOP 1
    m.ID_mat_respons_person,
    COUNT(*) AS TotalMeans
FROM 
    Main_means m
WHERE 
    m.date_income <= @Datecheck
GROUP BY 
    m.ID_mat_respons_person
ORDER BY 
    TotalMeans DESC;
--3
DECLARE @TypeID INT = 3;
DECLARE @Dates DATE = '2023-10-01';

SELECT 
    MM.ID_means,
    MM.name,
    A.value_residual
FROM 
    Main_means MM
JOIN 
    Amortization A ON MM.ID_means = A.ID_means
WHERE 
    MM.ID_type = @TypeID
    AND A.date_accrual <= @Dates
ORDER BY 
    A.value_residual DESC;
--4
DECLARE @TypeIDs INT = 1;

SELECT 
    MRP.ID_mat_respons_person,
    MRP.surname,
    MRP.first_name
FROM 
    Materially_responsible_person MRP
WHERE 
    NOT EXISTS (
        SELECT 1
        FROM Main_means MM
        WHERE MM.ID_mat_respons_person = MRP.ID_mat_respons_person
        AND MM.ID_type = @TypeIDs
    );
--5
SELECT
    mm.ID_means,
    mm.name,
	mm.ID_mat_respons_person,
	mm.date_purchase,
	hr.date_start

FROM
    Main_means mm
JOIN
    History_responsibility hr ON mm.ID_means = hr.ID_means
LEFT JOIN
    Materially_responsible_person mrp ON hr.ID_mat_respons_person = mrp.ID_mat_respons_person
WHERE
    hr.ID_mat_respons_person IS NULL;

--6
SELECT * 
FROM Main_means
WHERE prise > (SELECT AVG(prise) FROM Main_means);

--7
SELECT * 
FROM Main_means
WHERE ID_means IN (
    SELECT ID_means 
    FROM Amortization 
    WHERE amortization_percent > 10
);

--8
SELECT * 
FROM Type_main_means
WHERE ID_type IN (
    SELECT DISTINCT ID_type 
    FROM Main_means
);

--9
SELECT * 
FROM Type_main_means
WHERE ID_type IN (
    SELECT DISTINCT ID_type 
    FROM Main_means
);

--10
SELECT * 
FROM Main_means
WHERE name LIKE N'%Будівля%' OR name LIKE N'%Автотранспорт%';

--11
SELECT * 
FROM Type_main_means
WHERE name_type LIKE N'%Будівля%' OR name_type LIKE N'%Цех%';

--12
SELECT name, prise, date_purchase
FROM Main_means
WHERE prise <= 200000;

--13
SELECT
    mm.ID_means,
    mm.name,
    mm.date_purchase,
    mm.prise,
    tm.name_type,
    a.amortization_percent
FROM
    Main_means mm
JOIN
    Type_main_means tm ON mm.ID_type = tm.ID_type
LEFT JOIN
    History_responsibility hr ON mm.ID_means = hr.ID_means AND hr.date_end IS NULL
LEFT JOIN
    Amortization a ON mm.ID_means = a.ID_means
WHERE
    mm.date_purchase <= '2023-06-01'
    AND mm.prise > 250000.00
    AND (hr.ID_mat_respons_person IS NULL OR a.amortization_percent < 10.00)

--14
SELECT surname, first_name, patronymic
FROM Materially_responsible_person
ORDER BY surname ASC;

--15
SELECT tmm.name_type, AVG(mm.prise) AS avg_prise
FROM Main_means mm
INNER JOIN Type_main_means tmm ON mm.ID_type = tmm.ID_type
GROUP BY tmm.name_type
HAVING AVG(mm.prise) > 200000;

--16
SELECT mm.name, AVG(a.amortization_percent) AS avg_amortization
FROM Amortization a
INNER JOIN Main_means mm ON a.ID_means = mm.ID_means
GROUP BY mm.name
HAVING AVG(a.amortization_percent) > 5;

--17
SELECT YEAR(mrp.date_start_work) AS start_year, AVG(mm.prise) AS avg_prise
FROM Materially_responsible_person mrp
INNER JOIN Main_means mm ON mrp.ID_mat_respons_person = mm.ID_mat_respons_person
GROUP BY YEAR(mrp.date_start_work)
HAVING AVG(mm.prise) > 300000;

--18
SELECT m.ID_means, m.name, t.name_type, p.surname, p.first_name, a.amortization_percent, a.date_accrual
FROM Main_means m
JOIN Type_main_means t ON m.ID_type = t.ID_type
JOIN Materially_responsible_person p ON m.ID_mat_respons_person = p.ID_mat_respons_person
JOIN Amortization a ON m.ID_means = a.ID_means;
--19
SELECT m.ID_means, m.name
FROM Main_means m
LEFT JOIN Amortization a ON m.ID_means = a.ID_means
WHERE a.ID_amortization IS NULL;
--20
SELECT p.surname, p.first_name
FROM Materially_responsible_person p
LEFT JOIN Main_means m ON p.ID_mat_respons_person = m.ID_mat_respons_person
WHERE m.ID_means IS NULL;