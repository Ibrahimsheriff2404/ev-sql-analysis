-- EV Market Analysis in SQL (SQLite)
-- Dataset: Washington State Electric Vehicle Population (data.wa.gov)
-- Table: ev_data (raw import, 304,258 rows; cleaning is done inside the queries)

SELECT COUNT(*) AS total_rows
FROM ev_data;


SELECT *
FROM ev_data
LIMIT 5;


-- Q1: BEV vs PHEV split

SELECT
    "Electric Vehicle Type" AS ev_type,
    COUNT(*) AS vehicles,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ev_data), 2) AS pct
FROM ev_data
GROUP BY "Electric Vehicle Type";


-- Q2 and Q3: Top 10 makes and market share

SELECT
    Make,
    COUNT(*) AS vehicles,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ev_data), 2) AS share_pct
FROM ev_data
GROUP BY Make
ORDER BY vehicles DESC
LIMIT 10;

-- Q4: Registrations per model year

SELECT
    "Model Year" AS model_year,
    COUNT(*) AS vehicles
FROM ev_data
GROUP BY "Model Year"
ORDER BY model_year;

-- Q5: Average range by make (BEV only, zeros ignored)

SELECT
    Make,
    ROUND(AVG(NULLIF("Electric Range", 0)), 2) AS avg_range,
    COUNT(NULLIF("Electric Range", 0)) AS vehicles_with_range
FROM ev_data
WHERE "Electric Vehicle Type" LIKE 'Battery%'
GROUP BY Make
HAVING vehicles_with_range >= 100
ORDER BY avg_range DESC
LIMIT 10;

-- Q6: Top 10 counties and share of total
SELECT
    County,
    COUNT(*) AS vehicles,
    ROUND(100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM ev_data
         WHERE County IS NOT NULL AND County <> ''), 2) AS share_pct
FROM ev_data
WHERE County IS NOT NULL AND County <> ''
GROUP BY County
ORDER BY vehicles DESC
LIMIT 10;

-- Q7: Year-over-year growth in registrations (model years up to 2025)
WITH yearly AS (
    SELECT "Model Year" AS model_year, COUNT(*) AS vehicles
    FROM ev_data
    WHERE "Model Year" <= 2025
    GROUP BY "Model Year"
),
growth AS (
    SELECT
        model_year,
        vehicles,
        LAG(vehicles) OVER (ORDER BY model_year) AS prev_year,
        ROUND(100.0 * (vehicles - LAG(vehicles) OVER (ORDER BY model_year))
              / LAG(vehicles) OVER (ORDER BY model_year), 1) AS yoy_pct
    FROM yearly
)
SELECT * FROM growth
WHERE model_year >= 2016
ORDER BY model_year;

-- Q8: Range data coverage by model year
SELECT
    "Model Year" AS model_year,
    COUNT(*) AS vehicles,
    SUM(CASE WHEN "Electric Range" > 0 THEN 1 ELSE 0 END) AS with_range,
    ROUND(100.0 * SUM(CASE WHEN "Electric Range" > 0 THEN 1 ELSE 0 END)
          / COUNT(*), 1) AS pct_with_range
FROM ev_data
WHERE "Model Year" >= 2019
GROUP BY "Model Year"
ORDER BY model_year;

-- Q9: Best-selling model within each top-5 make
WITH top_makes AS (
    SELECT Make FROM ev_data
    GROUP BY Make
    ORDER BY COUNT(*) DESC
    LIMIT 5
),
model_counts AS (
    SELECT Make, Model, COUNT(*) AS vehicles
    FROM ev_data
    WHERE Make IN (SELECT Make FROM top_makes)
    GROUP BY Make, Model
),
ranked AS (
    SELECT Make, Model, vehicles,
           ROW_NUMBER() OVER (PARTITION BY Make ORDER BY vehicles DESC) AS rnk
    FROM model_counts
)
SELECT Make, Model, vehicles
FROM ranked
WHERE rnk = 1
ORDER BY vehicles DESC;

-- Q10: Top 10 cities in King County
SELECT
    City,
    COUNT(*) AS vehicles,
    ROUND(100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM ev_data WHERE County = 'King'), 2) AS pct_of_king
FROM ev_data
WHERE County = 'King'
GROUP BY City
ORDER BY vehicles DESC
LIMIT 10;
