-- ========================================
-- OTÁZKA 1: Vývoj mezd v jednotlivých odvětvích
-- Autor: Roman Ďuriš
-- ========================================
-- Cíl: Zjistit, kolikrát mzdy v daném odvětví klesly oproti předchozímu roku
-- Metoda: Porovnání meziročních hodnot pomocí window funkce LAG

-- Výpočet meziročních změn v mzdách
WITH mezdy_s_predchozim_rokem AS (
    SELECT 
        industry_branch AS odvetvi,
        payroll_year AS rok,
        value_payroll AS mzda_aktualni,
        -- Získání mzdy z předchozího roku pro každé odvětví
        LAG(value_payroll) OVER (
            PARTITION BY industry_branch 
            ORDER BY payroll_year
        ) AS mzda_predchozi
    FROM t_roman_duris_project_sql_primary_final  
    WHERE industry_branch IS NOT NULL
    GROUP BY industry_branch, payroll_year, value_payroll
)
-- Spočítání poklesů pro každé odvětví
SELECT 
    odvetvi AS industry_branch,
    -- Počet let, kdy byla mzda nižší než předchozí rok
    COUNT(*) FILTER (WHERE mzda_aktualni < mzda_predchozi) AS drops
FROM mezdy_s_predchozim_rokem
WHERE mzda_predchozi IS NOT NULL  -- První rok nemá předchůdce
GROUP BY odvetvi
ORDER BY drops DESC, odvetvi;