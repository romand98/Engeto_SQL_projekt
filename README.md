# SQL Projekt: Analýza mezd a cen potravin v České republice

**Autor:** Roman Duris  
**Databáze:** PostgreSQL  
**Období zpracování:** Říjen 2025

---

## O projektu

Tento projekt analyzuje ekonomickou situaci v České republice mezi lety 2006-2018 se zaměřením na vývoj platů a cenovou dostupnost základních potravin. Hlavním cílem je zodpovědět otázku, zda se životní úroveň českých občanů z pohledu kupní síly v tomto období zlepšila nebo zhoršila.

---

## Technické řešení

### Databázová struktura

Projekt pracuje se dvěma hlavními výstupními tabulkami:

#### `t_roman_duris_project_SQL_primary_final`
Centrální tabulka kombinující data o mzdách a cenách pro Českou republiku.

**Klíčové sloupce:**
- `value_payroll` - průměrná hrubá mzda (reálné hodnoty po inflačním přepočtu)
- `industry_branch` - odvětví ekonomické činnosti
- `payroll_year` - sledovaný rok
- `value_price` - průměrná cena potraviny
- `category` - název potravinové kategorie  
- `gdp` - hrubý domácí produkt ČR

**Vytvoření tabulky:**
```sql
-- Zdrojový skript: table_1_primary_final.sql
```

Tabulka vznikla spojením dat z:
- `czechia_payroll` (mzdová data)
- `czechia_price` (cenové údaje potravin)
- `economies` (makroekonomické indikátory)

**Aplikované filtry:**
- `calculation_code = 200` → výběr přepočtených mezd
- `value_type_code = 5958` → průměrné hodnoty
- `region_code IS NULL` → agregace za celou ČR

#### `t_roman_duris_project_SQL_secondary_final`
Pomocná tabulka s ekonomickými indikátory evropských států.

**Obsahuje:** rok, země, HDP, GINI koeficient, počet obyvatel  
**Období:** 2006-2018  
**Geografický rozsah:** Evropa

---

## Analytické výstupy

### Analýza 1: Mzdový vývoj napříč odvětvími

**Soubor:** `query_1_mzdy_po_odvetvich.sql`

**Metodika:**  
Použití window funkce `LAG()` pro výpočet meziročních změn mezd v každém odvětví. Následný součet poklesů pomocí `COUNT(*) FILTER`.

**Zjištění:**

V období 2006-2018 jsem identifikoval výrazné rozdíly ve stabilitě mzdového růstu mezi jednotlivými ekonomickými sektory.

**Nestabilní odvětví (4+ poklesy):**
- Těžba a dobývání: 4 meziroční poklesy
- Energetika (výroba a rozvod): 3 meziroční poklesy

**Odvětví se středním rizikem (2 poklesy):**
- Realitní činnosti
- Technické a vědecké profese
- Hotelnictví a gastronomie
- Státní správa

**Stabilní růst (0 poklesů):**
- Zpracovatelský průmysl
- Zdravotnictví
- Ostatní služby

**Interpretace:**  
Zatímco 84 % odvětví zaznamenalo alespoň jeden pokles, tři sektory vykazovaly kontinuální růst. Těžba a energetika jsou pravděpodobně citlivější na globální komoditní cykly. Zdravotnictví a průmysl těžily z dlouhodobých strukturálních trendů v české ekonomice.

---

### Analýza 2: Kupní síla základních komodit

**Soubor:** `query_2_dostupnost_potravin.sql`

**Metodika:**  
Výpočet množství základních potravin zakoupitelných za průměrnou mzdu v letech 2006 a 2018.

**Kvantifikované výsledky:**

```
Chléb konzumní kmínový:
2006: 1 212 kg    →    2018: 1 332 kg    (+120 kg, +9,9%)

Mléko polotučné pasterované:
2006: 1 353 litrů    →    2018: 1 617 litrů    (+264 l, +19,5%)
```

**Interpretace:**  
Data jednoznačně ukazují nárůst reálné kupní síly. Za průměrnou mzdu v roce 2018 bylo možné koupit téměř o pětinu více mléka než v roce 2006. Tento trend naznačuje, že tempo růstu mezd převyšovalo inflaci u základních potravin.

---

### Analýza 3: Cenová dynamika potravinových kategorií

**Soubor:** `query_3_nejpomalejsi_zdrazovani.sql`

**Metodika:**  
Výpočet průměrné meziroční procentuální změny cen pro každou kategoriu potravin pomocí CTE a agregace.

**Výsledek:**

Nejnižší průměrný cenový růst: **Cukr krystalový (-1,92 % ročně)**

**Interpretace:**  
Cukr je jedinou kategorií s průměrným deflačním vývojem. To může souviset s nadprodukcí na globálním trhu, změnami v evropské dotační politice nebo snížením spotřebitelské poptávky kvůli zdravotním trendům.

---

### Analýza 4: Kritická divergence mezd a cen

**Soubor:** `query_4_ceny_vs_mzdy.sql`

**Metodika:**  
Porovnání meziročních růstů průměrných cen potravin a průměrných mezd. Identifikace let s rozdílem přesahujícím 10 procentních bodů.

*Poznámka: pp (procentní body) = absolutní rozdíl mezi procenty, nikoli procentuální změna*

**Kritické roky:**

| Rok | Δ ceny | Δ mzdy | Rozdíl | Postavení |
|-----|--------|--------|--------|-----------|
| 2013 | +5,10% | -0,13% | +5,23 pp | Nejvyšší rozdíl |
| 2009 | -6,41% | +3,37% | -9,78 pp | Nejpříznivější |
| 2012 | +6,73% | +2,50% | +4,23 pp | Vyšší rozdíl |

**Závěr analýzy:**  
Hypotéza o existenci roku s rozdílem >10 pp nebyla potvrzena. Maximální zaznamenaný rozdíl byl 5,23 pp v roce 2013, kdy mzdy stagnovaly při mírném růstu cen. Rok 2009 naopak ukazuje příznivý efekt deflace při zachování mzdového růstu.

---

### Analýza 5: Makroekonomický kontext (HDP)

**Soubor:** `query_5_vliv_hdp.sql`

**Metodika:**  
Korelační analýza změn HDP, mezd a cen potravin. Identifikace vzájemných vztahů a časového zpoždění mezi ukazateli.

**Klíčová pozorování:**

**Vztah HDP ↔ Mzdy:**  
```
Rok 2007: HDP +5,57% → Mzdy +7,22%  [souběžný růst]
Rok 2017: HDP +5,17% → Mzdy +6,74%  [souběžný růst]
```
→ Silná pozitivní korelace - mzdy reagují ve stejném roce

**Vztah HDP ↔ Ceny potravin:**  
```
Roky 2012-13: HDP klesá → Ceny rostou +6,73% a +5,10%  [nesoulad]
Roky 2015-16: HDP roste → Ceny klesají -0,55% a -1,19%  [nesoulad]
```
→ Neprokázaná nebo slabá vazba

**Vysvětlení:**  
Mzdy reagují na HDP podle očekávání ekonomické teorie - silnější ekonomika generuje vyšší poptávku po práci a tlačí platy nahoru. Ceny potravin však ovlivňují primárně globální faktory (světové ceny komodit, počasí, měnové kurzy), které nemají přímou vazbu na domácí HDP.

---

## Shrnutí poznatků

### Klíčové indikátory období 2006-2018

1. **Reálný příjmový růst:** Kupní síla u sledovaných komodit vzrostla o 10-20%
2. **Odvětvové rozdíly:** 16% odvětví (3 z 19) udrželo čistý růstový trend
3. **Mírná inflace:** Žádný rok nevykazoval extrémní inflační tlak (>10 pp nad mzdy)
4. **Deflační výjimka:** Cukr jako jediná kategorie s dlouhodobým cenovým poklesem
5. **HDP jako prediktor:** Silná pro mzdy, slabá pro potraviny

### Ekonomický kontext

Analyzované období zahrnovalo finanční krizi 2008-2009 a následné oživení. Přesto data ukazují, že životní úroveň měřená dostupností základních potravin neklesla, ale naopak se zlepšila. To svědčí o relativní odolnosti české ekonomiky a pracovního trhu.

---

## Metodologické poznámky

### Datová kvalita a omezení

**Pozitivní aspekty:**
- Použití reálných (inflačně adjustovaných) mezd zajišťuje srovnatelnost
- Celorepublikové agregace eliminují regionální anomálie
- 13leté období poskytuje dostatečný vzorek pro trendovou analýzu

**Limitace:**
- Chybí regionální breakdown (Praha vs. regiony)
- GINI data neúplná pro některé evropské země
- Měnová heterogenita v HDP ztěžuje přímé mezinárodní srovnání
- Nezohledněny další složky spotřebního koše (bydlení, energie)

### Možná rozšíření

Pro hlubší pochopení tématu by bylo vhodné:
- Rozšířit potravinový koš o další kategorie
- Analyzovat regionální disparity v ČR
- Provést komparativní analýzu s V4 zeměmi
- Zkoumat vliv měnového kurzu na dovážené potraviny
- Studovat dopad legislativních změn (DPH, minimální mzda)

---

## Použité technologie

- **Databáze:** PostgreSQL
- **Nástroje:** DBeaver 25.2.2
- **SQL funkce:** Window functions (LAG, OVER), CTE (WITH), agregace, joiny
- **Objem dat:** ~800K řádků primární tabulka, ~700 řádků sekundární tabulka

---

**Projekt dokončen v říjnu 2025 jako součást kurzu Data Analytics.**
