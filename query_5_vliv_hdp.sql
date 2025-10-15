-- Otázka 5: Má výška HDP vliv na změny ve mzdách a cenách potravin? 
-- Neboli, pokud HDP vzroste výrazněji v jednom roce, projeví se to 
-- na cenách potravin či mzdách ve stejném nebo následujícím roce?

SELECT 
    payroll_year AS year,
    ROUND(
        ((gdp - LAG(gdp) OVER (ORDER BY payroll_year)) / LAG(gdp) OVER (ORDER BY payroll_year))::numeric * 100, 2
    ) AS gdp_change_pct,
    ROUND(
        ((value_payroll - LAG(value_payroll) OVER (ORDER BY payroll_year)) / LAG(value_payroll) OVER (ORDER BY payroll_year))::numeric * 100, 2
    ) AS salary_change_pct,
    ROUND(
        ((AVG(value_price) - LAG(AVG(value_price)) OVER (ORDER BY payroll_year)) / LAG(AVG(value_price)) OVER (ORDER BY payroll_year))::numeric * 100, 2
    ) AS price_change_pct
FROM t_roman_duris_project_sql_primary_final
WHERE industry_branch IS NULL
GROUP BY payroll_year, gdp, value_payroll
ORDER BY payroll_year;