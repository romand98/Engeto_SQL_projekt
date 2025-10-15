-- ========================================
-- OTÁZKA 3: Kategorie s nejnižším průměrným zdražováním
-- Autor: Roman Ďuriš
-- ========================================
-- Cíl: Identifikovat potravinu s nejpomalejším meziročním růstem cen
-- Metoda: Výpočet průměrného meziročního růstu pro všechny kategorie

-- Krok 1: Výpočet meziročních procentuálních změn cen
WITH meziroci_zmeny_cen AS (
    SELECT 
        category AS kategorie,
        payroll_year AS rok,
        AVG(value_price) AS prumerna_cena,
        -- Cena z předchozího roku pro výpočet změny
        LAG(AVG(value_price)) OVER (
            PARTITION BY category 
            ORDER BY payroll_year
        ) AS prumerna_cena_predchozi,
        -- Výpočet procentuální změny: (nová - stará) / stará * 100
        ROUND(
            (
                100.0 * (AVG(value_price) - LAG(AVG(value_price)) OVER (
                    PARTITION BY category ORDER BY payroll_year
                ))
                / NULLIF(LAG(AVG(value_price)) OVER (
                    PARTITION BY category ORDER BY payroll_year
                ), 0)
            )::numeric, 
            2
        ) AS zmena_procent
    FROM t_roman_duris_project_sql_primary_final
    GROUP BY category, payroll_year
)
-- Krok 2: Průměr meziročních změn pro každou kategorii
SELECT 
    kategorie AS category,
    ROUND(AVG(zmena_procent)::numeric, 2) AS avg_annual_growth_pct
FROM meziroci_zmeny_cen    
WHERE zmena_procent IS NOT NULL  -- Vyloučení prvního roku bez předchůdce
GROUP BY kategorie 
-- Seřazení od nejnižšího růstu (nebo největšího poklesu)
ORDER BY avg_annual_growth_pct ASC
LIMIT 1;  -- Pouze kategorie s nejnižším růstem