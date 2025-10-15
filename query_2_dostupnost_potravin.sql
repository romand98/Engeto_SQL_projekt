-- Otázka 2: Kolik je možné si koupit litrů mléka a kilogramů chleba 
-- za první a poslední srovnatelné období (2006 vs 2018)?

SELECT 
    category, 
    payroll_year AS year,
    ROUND(value_payroll / value_price) AS units_affordable
FROM t_roman_duris_project_sql_primary_final  
WHERE category IN ('Chléb konzumní kmínový', 'Mléko polotučné pasterované')
AND industry_branch IS NULL 
AND payroll_year IN (2006, 2018)
GROUP BY payroll_year, value_payroll, category, value_price
ORDER BY category;