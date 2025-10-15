-- Vytvoření primární tabulky pro projekt Roman Ďuriš
-- Obsahuje průměrné mzdy, ceny potravin a HDP pro ČR (2006-2018)

CREATE TABLE t_roman_duris_project_SQL_primary_final AS
SELECT 
    AVG(cp.value) AS value_payroll,
    cpib.name AS industry_branch,
    cp.payroll_year,
    AVG(cprice.value) AS value_price,
    cpcat.name AS category,
    e.gdp
FROM czechia_payroll AS cp 
LEFT JOIN czechia_payroll_industry_branch AS cpib 
    ON cp.industry_branch_code = cpib.code 
JOIN czechia_price AS cprice
    ON EXTRACT(YEAR FROM cprice.date_from) = cp.payroll_year
JOIN czechia_price_category AS cpcat 
    ON cprice.category_code = cpcat.code 
JOIN economies AS e 
    ON cp.payroll_year = e.year 
WHERE e.country = 'Czech Republic'
AND cprice.region_code IS NULL 
AND cp.calculation_code = 200
AND cp.value_type_code = 5958
GROUP BY cpib.name, cp.payroll_year, cpcat.name, e.gdp;

-- Ověření dat
SELECT * FROM t_roman_duris_project_SQL_primary_final LIMIT 10;