SELECT *
FROM nasa_dataset

-- 16702 Rows = 16702 Days between 01/01/1981 and 09/23/2026 (inclusive)

SELECT *
FROM nasa_dataset
WHERE "YEAR" IS NULL 
   OR "DOY" IS NULL
   OR "T2M" IS NULL
   OR "T2MDEW" IS NULL
   OR "TS" IS NULL
   OR "T2M_RANGE" IS NULL
   OR "T2M_MAX" IS NULL
   OR "T2M_MIN" IS NULL
   OR "T2MWET" IS NULL;

SELECT
    COUNT(*) FILTER (WHERE "T2M" < -900) AS "MISSING_T2M",
    COUNT(*) FILTER (WHERE "T2MDEW" < -900) AS "MISSING_DEW",
    COUNT(*) FILTER (WHERE "TS" < -900) AS "MISSING_TS",
    COUNT(*) FILTER (WHERE "T2M_RANGE" < -900) AS "MISSING_RANGE",
    COUNT(*) FILTER (WHERE "T2MWET" < -900) AS "MISSING_WET"
FROM nasa_dataset;

SELECT "YEAR", "DOY", "T2M_MAX", "T2M_MIN", ("T2M_MAX" - "T2M_MIN") AS "CALC_RANGE", "T2M_RANGE"
FROM nasa_dataset;

-- Check CALC_RANGE = T2M_RANGE

ALTER TABLE nasa_dataset ADD COLUMN "DATE" DATE;

UPDATE nasa_dataset
SET "DATE" = make_date("YEAR", 1, 1) + ("DOY" - 1);

-- Convert DOY and YEAR to actual dates

SELECT "YEAR", "DOY", "DATE"
FROM nasa_dataset;

CREATE TABLE nasa_dataset_2 AS
SELECT "DATE", "T2M", "T2MDEW", "TS", "T2M_RANGE", "T2M_MAX", "T2M_MIN", "T2MWET"
FROM nasa_dataset;

-- Refined dataset with DATE

SELECT *
FROM nasa_dataset_2;

ALTER TABLE nasa_dataset_2
ADD COLUMN "YEAR" INT,
ADD COLUMN "MONTH" INT;

UPDATE nasa_dataset_2
SET
    "YEAR" = EXTRACT(YEAR FROM "DATE"),
    "MONTH" = EXTRACT(MONTH FROM "DATE");

-- Include seperate columns extracting YEAR and MONTH from DATE

SELECT *
FROM nasa_dataset_2;

SELECT "YEAR", "MONTH", AVG("T2M") as "AVG_T2M"
FROM nasa_dataset_2
GROUP BY "YEAR", "MONTH"
ORDER BY "AVG_T2M" DESC;

-- Average temperature each month (ordered from highest to lowest temperature)

SELECT "YEAR", "MONTH", AVG("T2M") as "AVG_T2M"
FROM nasa_dataset_2
GROUP BY "YEAR", "MONTH"
ORDER BY "YEAR", "MONTH";

-- Average temperature each month (ordered by month and year)

SELECT "YEAR", "MONTH", AVG("T2MDEW") as "AVG_DEW"
FROM nasa_dataset_2
GROUP BY "YEAR", "MONTH"
ORDER BY "AVG_DEW" DESC;

-- Average dew point temperature each month (ordered from highest to lowest dew point)

SELECT "YEAR", "MONTH", AVG("T2MDEW") as "AVG_DEW"
FROM nasa_dataset_2
GROUP BY "YEAR", "MONTH"
ORDER BY "YEAR", "MONTH";

-- Average dew point each month (ordered by month and year)

SELECT "DATE", "T2M", "T2M_MAX", "T2M_MIN", "T2M_RANGE", "TS", "T2MDEW", "T2MWET"
FROM nasa_dataset_2
WHERE TO_CHAR("DATE", 'MM-DD') BETWEEN '06-21' and '09-21';

-- Summer averages and ranges

WITH "DAY_RANK" AS 
(SELECT "DATE", "T2M",
ROW_NUMBER() OVER (PARTITION BY EXTRACT(YEAR FROM "DATE") ORDER BY "T2M" DESC) AS "T2M_RANK"
FROM nasa_dataset_2)
SELECT "DATE", "T2M" AS "HIGHEST_T2M"
FROM "DAY_RANK"
WHERE "T2M_RANK" = 1
ORDER BY "HIGHEST_T2M" DESC;

-- Hottest day per year

WITH "DAY_RANK" AS
(SELECT "DATE", "T2M",
ROW_NUMBER() OVER (PARTITION BY EXTRACT(YEAR FROM "DATE"), EXTRACT(MONTH FROM "DATE") ORDER BY "T2M" DESC) AS "T2M_RANK"
FROM nasa_dataset_2)
SELECT "DATE", EXTRACT(MONTH FROM "DATE") AS "MONTH", EXTRACT(YEAR FROM "DATE") AS "YEAR", "T2M" AS "HIGHEST_T2M"
FROM "DAY_RANK"
WHERE "T2M_RANK" = 1
ORDER BY "HIGHEST_T2M" DESC;

-- Hottest day per month

SELECT 
    SUM(CASE WHEN "T2M" < 0 THEN 1 ELSE 0 END) AS "STATE_1",
    SUM(CASE WHEN "T2M" >= 0 and "T2M" < 5 THEN 1 ELSE 0 END) AS "STATE_2",
	SUM(CASE WHEN "T2M" >= 5 and "T2M" < 10 THEN 1 ELSE 0 END) AS "STATE_3",
	SUM(CASE WHEN "T2M" >= 10 and "T2M" < 15 THEN 1 ELSE 0 END) AS "STATE_4",
	SUM(CASE WHEN "T2M" >= 15 and "T2M" < 20 THEN 1 ELSE 0 END) AS "STATE_5",
	SUM(CASE WHEN "T2M" >= 20 and "T2M" < 25 THEN 1 ELSE 0 END) AS "STATE_6",
	SUM(CASE WHEN "T2M" >= 25 and "T2M" < 30 THEN 1 ELSE 0 END) AS "STATE_7",
	SUM(CASE WHEN "T2M" >= 30 THEN 1 ELSE 0 END) AS "STATE_8"
FROM nasa_dataset_2;

-- Potential temperature states