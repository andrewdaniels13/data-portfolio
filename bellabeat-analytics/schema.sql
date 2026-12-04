-- Bellabeat analytics: target tables for the Part 3 Parquet output.
-- Parquet COPY maps columns by position, so column order here must match
-- the order fitbit_etl.py writes (the user_part partition column is not
-- inside the files and is not a table column). Spark puts the join keys
-- (id, activity_date) first in both outputs, including the hourly left-semi
-- join, so activity_date comes before activity_hour.

DROP TABLE IF EXISTS bellabeat_daily;
CREATE TABLE bellabeat_daily (
    id                      BIGINT NOT NULL,
    activity_date           DATE NOT NULL,
    total_steps             INTEGER,
    total_distance          DOUBLE PRECISION,
    very_active_minutes     INTEGER,
    fairly_active_minutes   INTEGER,
    lightly_active_minutes  INTEGER,
    sedentary_minutes       INTEGER,
    calories                INTEGER,
    total_sleep_records     INTEGER,
    total_minutes_asleep    INTEGER,
    total_time_in_bed       INTEGER,
    weight_kg               DOUBLE PRECISION,
    bmi                     DOUBLE PRECISION,
    fat_pct                 DOUBLE PRECISION,
    weight_is_manual        BOOLEAN,
    day_of_week             VARCHAR(9),
    logs_sleep              INTEGER,
    logs_weight             INTEGER,
    days_logged             BIGINT
)
DISTSTYLE ALL
SORTKEY (id, activity_date);

DROP TABLE IF EXISTS bellabeat_hourly;
CREATE TABLE bellabeat_hourly (
    id              BIGINT NOT NULL,
    activity_date   DATE NOT NULL,
    activity_hour   TIMESTAMP NOT NULL,
    hour_of_day     INTEGER,
    day_of_week     VARCHAR(9),
    step_total      INTEGER
)
DISTSTYLE ALL
SORTKEY (id, activity_hour);
