-- Load the Part 3 output. The prefix ends at "user_part=" so COPY reads
-- only the Parquet files and skips Spark's empty _SUCCESS marker.

COPY bellabeat_daily
FROM 's3://bellabeat-pipeline-drew/bellabeat-processed/daily/user_part='
IAM_ROLE default
FORMAT AS PARQUET;

COPY bellabeat_hourly
FROM 's3://bellabeat-pipeline-drew/bellabeat-processed/hourly/user_part='
IAM_ROLE default
FORMAT AS PARQUET;

-- Checks against Part 3's validated output:
-- daily 868 rows / 33 users, hourly 20,467 rows / 33 users.
-- (Null ids can't load: id is NOT NULL in schema.sql, so COPY would fail.)
SELECT 'daily' AS dataset, COUNT(*) AS row_count,
       COUNT(DISTINCT id) AS users,
       MIN(activity_date) AS first_day, MAX(activity_date) AS last_day
FROM bellabeat_daily
UNION ALL
SELECT 'hourly', COUNT(*), COUNT(DISTINCT id),
       MIN(activity_date), MAX(activity_date)
FROM bellabeat_hourly;

-- Column-alignment checks: COPY maps by position, so a wrong column order
-- can load without error if the types happen to fit. Each derived column
-- is recomputed from its source column; every count must be 0.
SELECT 'daily' AS dataset,
       SUM(CASE WHEN day_of_week <> TRIM(TO_CHAR(activity_date, 'Day'))
                THEN 1 ELSE 0 END) AS misaligned_rows,
       MAX(sedentary_minutes) AS max_sedentary_min,
       MAX(total_minutes_asleep) AS max_asleep_min
FROM bellabeat_daily;

SELECT 'hourly' AS dataset,
       SUM(CASE WHEN activity_date <> TRUNC(activity_hour)
                  OR hour_of_day <> EXTRACT(HOUR FROM activity_hour)
                  OR day_of_week <> TRIM(TO_CHAR(activity_hour, 'Day'))
                THEN 1 ELSE 0 END) AS misaligned_rows,
       MIN(hour_of_day) AS min_hour,
       MAX(hour_of_day) AS max_hour
FROM bellabeat_hourly;
