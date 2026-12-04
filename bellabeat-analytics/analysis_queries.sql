-- Bellabeat analytics: the aggregation queries behind the post.
-- Run: python run_sql.py analysis_queries.sql | tee analysis_output.txt
-- AVG over an INTEGER column returns an integer in Redshift, so every
-- average casts to FLOAT first.

-- Q1. Wear: valid days logged per user (out of 31), with average steps
-- and sleep. A "valid day" is one Part 3 kept (not zero steps with
-- 1,440 sedentary minutes).
SELECT id,
       COUNT(DISTINCT activity_date)            AS days_logged,
       ROUND(AVG(total_steps::FLOAT), 0)        AS avg_steps,
       SUM(logs_sleep)                          AS nights_with_sleep,
       ROUND(AVG(total_minutes_asleep::FLOAT), 0) AS avg_sleep_min
FROM bellabeat_daily
GROUP BY id
ORDER BY days_logged DESC, id;

-- Q2. Engagement over time: users with a valid day on each date.
SELECT activity_date,
       COUNT(DISTINCT id)                       AS users,
       ROUND(AVG(total_steps::FLOAT), 0)        AS avg_steps
FROM bellabeat_daily
GROUP BY activity_date
ORDER BY activity_date;

-- Q3. Daily steps against the 5,000 / 7,500 / 10,000 benchmarks.
SELECT CASE WHEN total_steps < 5000  THEN '1 under 5,000'
            WHEN total_steps < 7500  THEN '2 5,000-7,499'
            WHEN total_steps < 10000 THEN '3 7,500-9,999'
            ELSE '4 10,000+' END                AS step_band,
       COUNT(*)                                 AS days,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_days,
       COUNT(DISTINCT id)                       AS users
FROM bellabeat_daily
GROUP BY 1
ORDER BY 1;

-- Q4. Users by their own average daily steps.
WITH u AS (
    SELECT id, AVG(total_steps::FLOAT) AS avg_steps
    FROM bellabeat_daily
    GROUP BY id
)
SELECT COUNT(*)                                          AS users,
       SUM(CASE WHEN avg_steps >= 10000 THEN 1 ELSE 0 END) AS avg_10k_plus,
       SUM(CASE WHEN avg_steps < 5000 THEN 1 ELSE 0 END)   AS avg_under_5k,
       ROUND(MEDIAN(avg_steps), 0)                       AS median_user_avg
FROM u;

-- Q5. Sleep against activity, on nights with a sleep record.
SELECT CASE WHEN total_steps < 5000  THEN '1 under 5,000'
            WHEN total_steps < 7500  THEN '2 5,000-7,499'
            WHEN total_steps < 10000 THEN '3 7,500-9,999'
            ELSE '4 10,000+' END                AS step_band,
       COUNT(*)                                 AS nights,
       COUNT(DISTINCT id)                       AS users,
       ROUND(AVG(total_minutes_asleep::FLOAT), 0) AS avg_asleep_min,
       ROUND(AVG(sedentary_minutes::FLOAT), 0)  AS avg_sedentary_min
FROM bellabeat_daily
WHERE logs_sleep = 1
GROUP BY 1
ORDER BY 1;

-- Q6. Time of day: the two busiest hours on each day of the week,
-- by average steps per user-hour.
WITH h AS (
    SELECT day_of_week, hour_of_day, AVG(step_total::FLOAT) AS avg_steps
    FROM bellabeat_hourly
    GROUP BY day_of_week, hour_of_day
), r AS (
    SELECT day_of_week, hour_of_day, avg_steps,
           ROW_NUMBER() OVER (PARTITION BY day_of_week
                              ORDER BY avg_steps DESC) AS rnk
    FROM h
)
SELECT day_of_week, rnk, hour_of_day, ROUND(avg_steps, 0) AS avg_steps
FROM r
WHERE rnk <= 2
ORDER BY CASE day_of_week WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2
              WHEN 'Wednesday' THEN 3 WHEN 'Thursday' THEN 4
              WHEN 'Friday' THEN 5 WHEN 'Saturday' THEN 6 ELSE 7 END,
         rnk;
