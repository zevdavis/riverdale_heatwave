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

-- Potential temperature states (theoretical)

SELECT "MONTH", AVG("T2M") AS "AVG_T2M"
FROM nasa_dataset_2
GROUP BY "MONTH"
ORDER BY "MONTH" ASC;

-- Average temperature per month (across all years)

SELECT "MONTH", AVG("T2M_MAX") AS "AVG_MAX_T2M"
FROM nasa_dataset_2
GROUP BY "MONTH"
ORDER BY "MONTH" ASC;

-- Average max temperature per month (across all years)

SELECT "DATE", "T2M", "T2M_MAX"
FROM nasa_dataset_2
WHERE "T2M_MAX" >= 32.222;

-- All days where temperature reach above 90 degrees F (where a heatwave is 3 or more consecutive days with temperatures of at least 90 degrees; 32.222 since all temps are in 2 decimal places)

SELECT "DATE", "T2M", "T2M_MAX",
CASE
	WHEN "T2M_MAX" >= 32.222 THEN 1
	ELSE 0
	END AS "PTNL_HEATWAVE"
FROM nasa_dataset_2;

-- PTNL_HEATWAVE = 1 when "T2M_MAX" is above 90 degrees F

WITH TEMP_LAG AS (
SELECT "DATE" AS "DATE_1", "T2M_MAX" AS "T2M_MAX_DAY_1", "T2M" AS "T2M_DAY_1",
LEAD("T2M_MAX") OVER (ORDER BY "DATE") AS "T2M_MAX_DAY_2",
LEAD("T2M_MAX", 2) OVER (ORDER BY "DATE") AS "T2M_MAX_DAY_3",
LEAD("T2M") OVER (ORDER BY "DATE") AS "T2M_DAY_2",
LEAD("T2M", 2) OVER (ORDER BY "DATE") AS "T2M_DAY_3",
LEAD("DATE") OVER (ORDER BY "DATE") AS "DATE_2",
LEAD("DATE", 2) OVER (ORDER BY "DATE") AS "DATE_3"
FROM nasa_dataset_2)
SELECT ROW_NUMBER() OVER (ORDER BY "DATE_1") AS "INDEX", "DATE_1", "DATE_2", "DATE_3", "T2M_MAX_DAY_1", "T2M_MAX_DAY_2", "T2M_MAX_DAY_3", "T2M_DAY_1", "T2M_DAY_2", "T2M_DAY_3"
FROM TEMP_LAG
WHERE "T2M_MAX_DAY_1" >= 32.222 AND "T2M_MAX_DAY_2" >= 32.222 AND "T2M_MAX_DAY_3" >= 32.222
AND "DATE_2" - "DATE_1" = 1 AND "DATE_3" - "DATE_1" = 2;

-- Heatwave Identifier

ALTER TABLE nasa_dataset_2
ADD "HOT" INT;

UPDATE nasa_dataset_2
SET "HOT" = CASE
	WHEN "T2M_MAX" >= 32.222 THEN 1
	ELSE 0
END;

-- Define HOT 

ALTER TABLE nasa_dataset_2
RENAME COLUMN "HEATWAVE_BEGINS" TO "HOT_BEGINS";

WITH TEMP_LAG AS (
SELECT "DATE", "T2M_MAX",
LAG("T2M_MAX") OVER (ORDER BY "DATE") AS "PREV_T2M_MAX"
FROM nasa_dataset_2)
UPDATE nasa_dataset_2
SET "HOT_BEGINS" = CASE
	WHEN TEMP_LAG."T2M_MAX" >= 32.222 AND TEMP_LAG."PREV_T2M_MAX" < 32.222 THEN 1
	ELSE 0
END
FROM TEMP_LAG
WHERE nasa_dataset_2."DATE" = TEMP_LAG."DATE";

-- Determines whether a streak of hot days begins

WITH TEMP_SUM AS (
SELECT "DATE", "T2M_MAX", "HOT", "HOT_BEGINS",
SUM("HOT_BEGINS") OVER (ORDER BY "DATE") AS "HOT_SUM"
FROM nasa_dataset_2)
SELECT "HOT_SUM", COUNT(*) AS "HOT_COUNT", MIN("DATE") AS "FIRST_DAY", MAX("DATE") AS "LAST_DAY"
FROM TEMP_SUM
WHERE "HOT" = 1
GROUP BY "HOT_SUM"
HAVING COUNT(*) >= 3; 

SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "T2M_MAX") AS "MEDIAN_T2M_MAX",
       PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY "T2M_MAX") AS "Q1_T2M_MAX",
	   PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY "T2M_MAX") AS "Q3_T2M_MAX"
FROM nasa_dataset_2;

-- All heatwaves in the data with HOT_SUM counting the number of streaks, HOT_COUNT is the length of the heatwaves

SELECT 
SUM(CASE WHEN "T2M_MAX" >= 32.222 THEN 1 ELSE 0 END) AS "HOT",
SUM(CASE WHEN "T2M_MAX" >= 24.868 AND "T2M_MAX" < 32.222 THEN 1 ELSE 0 END) AS "Q3-HOT",
SUM(CASE WHEN "T2M_MAX" >= 16.310 AND "T2M_MAX" < 24.868 THEN 1 ELSE 0 END) AS "Q2-Q3",
SUM(CASE WHEN "T2M_MAX" >= 6.880 AND "T2M_MAX" < 16.310 THEN 1 ELSE 0 END) AS "Q1-Q2",
SUM(CASE WHEN "T2M_MAX" > 0 AND "T2M_MAX" < 6.880 THEN 1 ELSE 0 END) AS "FREEZING-Q1",
SUM(CASE WHEN "T2M_MAX" <= 0 THEN 1 ELSE 0 END) AS "FREEZING"
FROM nasa_dataset_2;

-- Determined temperature states based off of heatwave temperature, freezing temperature, Q1, Q2 (median), and Q3

ALTER TABLE nasa_dataset_2
ADD "STATE" VARCHAR;

UPDATE nasa_dataset_2
SET "STATE" = CASE
	WHEN "T2M_MAX" >= 32.222 THEN 'HOT'
	WHEN "T2M_MAX" >= 24.868 AND "T2M_MAX" < 32.222 THEN 'Q3-HOT'
	WHEN "T2M_MAX" >= 16.310 AND "T2M_MAX" < 24.868 THEN 'Q2-Q3'
	WHEN "T2M_MAX" >= 6.880 AND "T2M_MAX" < 16.310 THEN 'Q1-Q2'
	WHEN "T2M_MAX" > 0 AND "T2M_MAX" < 6.880 THEN 'FREEZING-Q1'
	WHEN "T2M_MAX" <= 0 THEN 'FREEZING'
END;

-- Assigning each date a temperature state

SELECT "DATE", "T2M_MAX", "STATE"
FROM nasa_dataset_2;

ALTER TABLE nasa_dataset_2
ADD "STATE_ID" INT;

UPDATE nasa_dataset_2
SET "STATE_ID" = CASE
	WHEN "STATE" = 'FREEZING' THEN 1
	WHEN "STATE" = 'FREEZING-Q1' THEN 2
	WHEN "STATE" = 'Q1-Q2' THEN 3
	WHEN "STATE" = 'Q2-Q3' THEN 4
	WHEN "STATE" = 'Q3-HOT' THEN 5
	WHEN "STATE" = 'HOT' THEN 6
END;

SELECT *
FROM nasa_dataset_2;

WITH "STATE_LEAD" AS (
SELECT "DATE" AS "DATE_1", "T2M_MAX" AS "T2M_MAX_DAY_1", "STATE" AS "STATE_DAY_1", "STATE_ID" AS "SD1_ID",
LEAD("DATE") OVER (ORDER BY "DATE") AS "DATE_2",
LEAD("T2M_MAX") OVER (ORDER BY "DATE") AS "T2M_MAX_DAY_2",
LEAD("STATE") OVER (ORDER BY "DATE") AS "STATE_DAY_2",
LEAD("STATE_ID") OVER (ORDER BY "DATE") AS "SD2_ID"
FROM nasa_dataset_2)
SELECT "DATE_1", "DATE_2", "T2M_MAX_DAY_1", "T2M_MAX_DAY_2", "STATE_DAY_1", "STATE_DAY_2", "SD1_ID", "SD2_ID"
FROM "STATE_LEAD"
WHERE "STATE_DAY_2" IS NOT NULL;

-- The transition from one day's state to the next day's state

WITH "STATE_LEAD" AS (
SELECT "DATE" AS "DATE_1", "T2M_MAX" AS "T2M_MAX_DAY_1", "STATE" AS "STATE_DAY_1", "STATE_ID" AS "SD1_ID",
LEAD("DATE") OVER (ORDER BY "DATE") AS "DATE_2",
LEAD("T2M_MAX") OVER (ORDER BY "DATE") AS "T2M_MAX_DAY_2",
LEAD("STATE") OVER (ORDER BY "DATE") AS "STATE_DAY_2",
LEAD("STATE_ID") OVER (ORDER BY "DATE") AS "SD2_ID"
FROM nasa_dataset_2)
SELECT DISTINCT "STATE_DAY_1", "STATE_DAY_2", "SD1_ID", "SD2_ID"
FROM "STATE_LEAD"
WHERE "STATE_DAY_2" IS NOT NULL; 

-- All state pairs

WITH "STATE_LEAD" AS (
SELECT "DATE" AS "DATE_1", "T2M_MAX" AS "T2M_MAX_DAY_1", "STATE" AS "STATE_DAY_1", "STATE_ID" AS "SD1_ID", 
LEAD("DATE") OVER (ORDER BY "DATE") AS "DATE_2",
LEAD("T2M_MAX") OVER (ORDER BY "DATE") AS "T2M_MAX_DAY_2",
LEAD("STATE") OVER (ORDER BY "DATE") AS "STATE_DAY_2",
LEAD("STATE_ID") OVER (ORDER BY "DATE") AS "SD2_ID"
FROM nasa_dataset_2)
SELECT "SD1_ID", "SD2_ID", COUNT(*) AS "PAIR_COUNT"
FROM "STATE_LEAD"
WHERE "SD2_ID" IS NOT NULL
GROUP BY "SD1_ID", "SD2_ID"
ORDER BY "PAIR_COUNT" DESC;

-- Shows how many of each state pairs there are

SELECT *
FROM state_pair_counts;

-- Imported state pairs table 

SELECT SUM("PAIR_COUNT")
FROM state_pair_counts;

-- Concluded state pair counts totaled to 16701