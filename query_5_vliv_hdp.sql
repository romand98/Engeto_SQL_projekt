-- ========================================
-- OTÁZKA 5: Vliv HDP na mzdy a ceny potravin
-- Autor: Roman Ďuriš
-- ========================================
-- Cíl: Analyzovat korelaci mezi změnami HDP a změnami mezd/cen
-- Metoda: Výpočet meziročních změn všech tří ukazatelů pro porovnání

SELECT 
    payroll_year AS year,
    
    -- 1. Meziroční změna HDP v procentech
    ROUND(
        (
            (gdp - LAG(gdp) OVER (ORDER BY payroll_year)) 
            / NULLIF(LAG(gdp) OVER (ORDER BY payroll_year), 0)
        )::numeric * 100, 
        2
    ) AS gdp_change_pct,
    
    -- 2. Meziroční změna průměrných mezd v procentech
    ROUND(
        (
            (value_payroll - LAG(value_payroll) OVER (ORDER BY payroll_year)) 
            / NULLIF(LAG(value_payroll) OVER (ORDER BY payroll_year), 0)
        )::numeric * 100, 
        2
    ) AS salary_change_pct,
    
    -- 3. Meziroční změna průměrných cen potravin v procentech
    ROUND(
        (
            (AVG(value_price) - LAG(AVG(value_price)) OVER (ORDER BY payroll_year)) 
            / NULLIF(LAG(AVG(value_price)) OVER (ORDER BY payroll_year), 0)
        )::numeric * 100, 
        2
    ) AS price_change_pct

FROM t_roman_duris_project_sql_primary_final
WHERE 
    -- Pouze celorepublikové údaje bez členění po odvětvích
    industry_branch IS NULL
GROUP BY 
    payroll_year, 
    gdp, 
    value_payroll
ORDER BY 
    payroll_year;