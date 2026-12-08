--1
CREATE VIEW v_ResidualValueByPersonOnDate
AS
SELECT
    mrp.ID_mat_respons_person,
    mrp.surname + ' ' + mrp.first_name + ' ' + mrp.patronymic AS FullName,
    a.ID_means,
    a.date_accrual,
    a.value_residual
FROM Amortization a
JOIN Main_means mm ON a.ID_means = mm.ID_means
JOIN 
    Materially_responsible_person mrp ON mm.ID_mat_respons_person = mrp.ID_mat_respons_person
WHERE a.date_accrual <= GETDATE();

-- Використання
SELECT
    FullName,
    SUM(value_residual) AS Total_Residual_Value
FROM v_ResidualValueByPersonOnDate
WHERE ID_mat_respons_person = 10
GROUP BY FullName;

--2
CREATE VIEW vAssetsWithResponsible AS
SELECT 
    mm.ID_means,
    mm.name AS AssetName,
    mrp.ID_mat_respons_person,
    mrp.surname + ' ' + mrp.first_name + ' ' + mrp.patronymic AS ResponsibleFullName
FROM 
    Main_means mm
JOIN 
    Materially_responsible_person mrp ON mm.ID_mat_respons_person = mrp.ID_mat_respons_person;

--Приклад
SELECT * FROM vAssetsWithResponsible WHERE ResponsibleFullName LIKE N'%Іван%';

--3
CREATE VIEW vAssetsCountPerResponsible AS
SELECT 
    mrp.ID_mat_respons_person,
    mrp.surname + ' ' + mrp.first_name + ' ' + mrp.patronymic AS ResponsibleFullName,
    COUNT(mm.ID_means) AS AssetCount
FROM 
    Materially_responsible_person mrp
LEFT JOIN 
    Main_means mm ON mrp.ID_mat_respons_person = mm.ID_mat_respons_person
GROUP BY 
    mrp.ID_mat_respons_person, mrp.surname, mrp.first_name, mrp.patronymic;

--Приклад
SELECT * FROM vAssetsCountPerResponsible ORDER BY AssetCount DESC;