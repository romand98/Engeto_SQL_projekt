-- Otázka 4: Existuje rok, ve kterém byl meziroční nárůst cen potravin 
-- výrazně vyšší než růst mezd (více než 10 %)?

WITH yearly_food_price_growth AS (
    SELECT 
        payroll_year,
        ROUND(
            (
                100 * (AVG(value_price) - LAG(AVG(value_price)) OVER (ORDER BY payroll_year))
                / NULLIF(LAG(AVG(value_price)) OVER (ORDER BY payroll_year), 0)
            )::numeric, 2
        ) AS food_price_growth_pct
    FROM t_roman_duris_project_sql_primary_final
    GROUP BY payroll_year
),
yearly_wage_growth AS (
    SELECT 
        payroll_year,
        ROUND(
            (
                100 * (value_payroll - LAG(value_payroll) OVER (ORDER BY payroll_year))
                / NULLIF(LAG(value_payroll) OVER (ORDER BY payroll_year), 0)
            )::numeric, 2
        ) AS wage_growth_pct
    FROM t_roman_duris_project_sql_primary_final
    WHERE industry_branch IS NULL 
    GROUP BY payroll_year, value_payroll 
)
SELECT 
    yfpg.payroll_year AS year,
    yfpg.food_price_growth_pct,
    ywg.wage_growth_pct,
    ROUND(yfpg.food_price_growth_pct - ywg.wage_growth_pct, 2) AS growth_diff_pct
FROM yearly_food_price_growth AS yfpg
JOIN yearly_wage_growth AS ywg ON ywg.payroll_year = yfpg.payroll_year 
GROUP BY yfpg.payroll_year, ywg.wage_growth_pct, yfpg.food_price_growth_pct  
ORDER BY yfpg.payroll_year;