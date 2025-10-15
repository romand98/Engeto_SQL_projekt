-- Vytvoření sekundární tabulky pro projekt Roman Ďuriš
-- Obsahuje makroekonomické ukazatele pro evropské státy (2006-2018)

CREATE TABLE t_roman_duris_project_SQL_secondary_final AS
SELECT 
    e.year,
    e.country,
    e.gdp,
    e.gini,
    e.population
FROM economies AS e 
JOIN countries AS c 
    ON c.country = e.country 
WHERE e.year BETWEEN 2006 AND 2018    
AND c.continent = 'Europe'
ORDER BY e.country, e.year;

-- Ověření dat
SELECT * FROM t_roman_duris_project_SQL_secondary_final LIMIT 10;