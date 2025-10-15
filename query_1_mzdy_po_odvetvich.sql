-- Otázka 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
-- Výpočet počtu poklesů mezd v jednotlivých odvětvích

SELECT 
    industry_branch,
    COUNT(*) FILTER (WHERE avg_payroll_current < avg_payroll_previous) AS drops
FROM (
    SELECT 
        industry_branch,
        payroll_year,
        value_payroll AS avg_payroll_current,
        LAG(value_payroll) 
        OVER (PARTITION BY industry_branch ORDER BY payroll_year) 
        AS avg_payroll_previous
    FROM t_roman_duris_project_sql_primary_final  
    GROUP BY industry_branch, payroll_year, value_payroll
) AS subquery
WHERE avg_payroll_previous IS NOT NULL
AND industry_branch IS NOT NULL 
GROUP BY industry_branch
ORDER BY drops DESC;