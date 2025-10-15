-- Otázka 3: Která kategorie potravin zdražuje nejpomaleji 
-- (nejnižší průměrné meziroční zdražování)?

WITH year_over_year_change AS (
    SELECT 
        payroll_year,
        category,
        ROUND(
            (
                100 * (AVG(value_price) - LAG(AVG(value_price)) OVER (PARTITION BY category ORDER BY payroll_year))
                / NULLIF(LAG(AVG(value_price)) OVER (PARTITION BY category ORDER BY payroll_year), 0)
            )::numeric, 2
        ) AS yearly_change_pct
    FROM t_roman_duris_project_sql_primary_final
    GROUP BY payroll_year, category 
)    
SELECT 
    category,
    ROUND(AVG(yearly_change_pct)::numeric, 2) AS avg_annual_growth_pct
FROM year_over_year_change    
GROUP BY category 
ORDER BY avg_annual_growth_pct 
LIMIT 1;