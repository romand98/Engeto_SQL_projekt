-- ========================================
-- OTÁZKA 4: Kritické roky s velkým rozdílem růstu cen vs. mezd
-- Autor: Roman Ďuriš
-- ========================================
-- Cíl: Zjistit, zda existuje rok s rozdílem > 10 procentních bodů
-- Metoda: Výpočet meziročního růstu cen i mezd, následné porovnání

-- Část A: Meziroční růst průměrných cen potravin
WITH rust_cen_potravin AS (
    SELECT 
        payroll_year AS rok,
        AVG(value_price) AS prumerna_cena,
        -- Předchozí rok pro výpočet změny
        LAG(AVG(value_price)) OVER (ORDER BY payroll_year) AS cena_predchozi,
        -- Procentuální změna cen
        ROUND(
            (
                100.0 * (AVG(value_price) - LAG(AVG(value_price)) OVER (ORDER BY payroll_year))
                / NULLIF(LAG(AVG(value_price)) OVER (ORDER BY payroll_year), 0)
            )::numeric, 
            2
        ) AS food_price_growth_pct
    FROM t_roman_duris_project_sql_primary_final
    GROUP BY payroll_year
),
-- Část B: Meziroční růst průměrných mezd
rust_mezd AS (
    SELECT 
        payroll_year AS rok,
        value_payroll AS prumerna_mzda,
        -- Předchozí rok pro výpočet změny
        LAG(value_payroll) OVER (ORDER BY payroll_year) AS mzda_predchozi,
        -- Procentuální změna mezd
        ROUND(
            (
                100.0 * (value_payroll - LAG(value_payroll) OVER (ORDER BY payroll_year))
                / NULLIF(LAG(value_payroll) OVER (ORDER BY payroll_year), 0)
            )::numeric, 
            2
        ) AS wage_growth_pct
    FROM t_roman_duris_project_sql_primary_final
    -- Pouze celorepublikový průměr
    WHERE industry_branch IS NULL 
    GROUP BY payroll_year, value_payroll 
)
-- Část C: Spojení a výpočet rozdílu
SELECT 
    ceny.rok AS year,
    ceny.food_price_growth_pct,
    mzdy.wage_growth_pct,
    -- Rozdíl v procentních bodech (pp)
    ROUND(ceny.food_price_growth_pct - mzdy.wage_growth_pct, 2) AS growth_diff_pct
FROM rust_cen_potravin AS ceny
INNER JOIN rust_mezd AS mzdy 
    ON ceny.rok = mzdy.rok 
WHERE 
    ceny.food_price_growth_pct IS NOT NULL 
    AND mzdy.wage_growth_pct IS NOT NULL
ORDER BY ceny.rok;