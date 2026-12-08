--1
SELECT 
    ID_means,
    name,
    place_installation,
    prise
FROM 
    Main_means
WHERE 
    date_purchase >= '2021-01-01';

CREATE NONCLUSTERED INDEX IX_MainMeans_DatePurchase_Include
ON Main_means(date_purchase)
INCLUDE (name, place_installation, prise)

--2
CREATE NONCLUSTERED INDEX IX_Amortization_Filtered_HighAmort
ON Amortization(amortization_percent)
INCLUDE (value_residual, ID_means)
WHERE amortization_percent > 7;

SELECT 
    ID_means, 
    value_residual, 
    amortization_percent 
FROM 
    Amortization
WHERE 
    amortization_percent > 7;