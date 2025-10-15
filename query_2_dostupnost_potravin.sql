-- ========================================
-- OTÁZKA 2: Kupní síla základních potravin
-- Autor: Roman Ďuriš
-- ========================================
-- Cíl: Spočítat, kolik kg chleba a litrů mléka lze koupit 
--      za průměrnou mzdu v letech 2006 a 2018

SELECT 
    payroll_year AS year,
    category,
    -- Výpočet: průměrná mzda / cena = množství jednotek
    ROUND(value_payroll / value_price) AS units_affordable
FROM t_roman_duris_project_sql_primary_final  
WHERE 
    -- Filtr: pouze celorepublikový průměr (bez rozdělení po odvětvích)
    industry_branch IS NULL 
    -- Filtr: pouze sledované potraviny
    AND category IN ('Chléb konzumní kmínový', 'Mléko polotučné pasterované')
    -- Filtr: pouze roky 2006 a 2018 pro srovnání
    AND payroll_year IN (2006, 2018)
GROUP BY 
    category, 
    payroll_year, 
    value_payroll, 
    value_price
ORDER BY 
    category,
    year;