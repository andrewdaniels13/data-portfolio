# Bellabeat Analytics

The Project 5 pipeline's Parquet output loaded into Amazon Redshift Serverless with `COPY`, aggregated in SQL, explored in a Jupyter notebook, and summarized in a four-chart Looker Studio dashboard. The business question comes from the Google Data Analytics capstone: what do smart-device users actually do, and what should Bellabeat's marketing take from it?

Post: [Analyzing Wellness Tracker Data with Amazon Redshift, Python, and Looker Studio](https://andrewndaniels0.medium.com/analyzing-wellness-tracker-data-with-amazon-redshift-python-and-looker-studio-f609bfc2af76)

![Dashboard](screenshots/p4_08_looker_dashboard.png)

## Data

The Project 5 output in `s3://bellabeat-pipeline-drew/bellabeat-processed/` (Fitbit export, Apr 12 to May 12, 2016, 31 days):

| Table | Grain | Rows | Users |
|---|---|---|---|
| `bellabeat_daily` | user-day | 868 | 33 |
| `bellabeat_hourly` | user-hour | 20,467 | 33 |

Only 24 of the 33 users ever logged sleep. Every finding below is directional: 33 self-selected users over one month.

## How it runs

- **Warehouse:** Redshift Serverless at its 4 RPU minimum, with max capacity also 4 and a daily usage limit of 8 RPU-hours (queries stop if it's hit).
- **SQL from the terminal:** `run_sql.py` sends each statement through the Redshift Data API, authenticated with your AWS credentials. No database password and no database connection from the laptop.
- **Notebook:** pulls its data through the same Data API.
- **Query Editor v2** was used once, for the screenshot of the usage query.

## Files

| File | Purpose |
|---|---|
| `analytics.yaml` | CloudFormation: VPC with three subnets, security group, IAM role that lets `COPY` read `bellabeat-processed/`, Redshift Serverless namespace and workgroup. Admin password managed by Secrets Manager |
| `schema.sql` | Table DDL. Column order matches the Parquet files, because Parquet `COPY` maps columns by position |
| `load.sql` | Both `COPY` commands, row/user/date checks against Project 5, and column-alignment checks |
| `run_sql.py` | Runs `.sql` files through the Redshift Data API, one statement at a time, printing result sets |
| `test_run_sql_local.py` | Local test for `run_sql.py` with a fake Data API client |
| `analysis_queries.sql` | The six aggregation queries behind the post |
| `analysis_output.txt` | The real output of `analysis_queries.sql` |
| `bellabeat_analysis.ipynb` | Exploratory notebook: wear, step benchmarks, sleep correlations, time of day; writes the two charts and the dashboard CSVs |
| `dashboard_data/` | One pre-aggregated CSV per dashboard chart |
| `screenshots/` | Images used in the post |

## Reproduce

Prerequisite: the `bellabeat-bootstrap` stack and the Project 5 output in S3.

```
aws cloudformation deploy --stack-name bellabeat-analytics \
  --template-file analytics.yaml --capabilities CAPABILITY_IAM \
  --parameter-overrides AllowedCidr=<your-ip>/32

python test_run_sql_local.py
python run_sql.py schema.sql load.sql
```

Query Editor v2 signs in as a different database user from the Data API, so grant read before using it:

```
aws redshift-data execute-statement --workgroup-name bellabeat --database bellabeat \
  --sql 'GRANT SELECT ON bellabeat_daily, bellabeat_hourly TO PUBLIC'
```

Then:

```
python run_sql.py analysis_queries.sql | tee analysis_output.txt
jupyter nbconvert --to notebook --execute --inplace bellabeat_analysis.ipynb
```

Python packages: `boto3`, `pandas`, `matplotlib`, `seaborn`, `scipy`, `nbconvert`, `ipykernel`.

Teardown: `aws cloudformation delete-stack --stack-name bellabeat-analytics`. Nothing is kept: no final snapshot, and the managed admin secret goes with the namespace.

## Load checks (real run)

| Check | daily | hourly |
|---|---|---|
| Rows | 868 | 20,467 |
| Users | 33 | 33 |
| Date range | 2016-04-12 to 2016-05-12 | same |
| Misaligned rows (derived columns recomputed) | 0 | 0 |
| Range | max sedentary 1,440 min, max asleep 796 min | hours 0 to 23 |

`id` loads from inside the Parquet files, which is what Project 5's `user_part` partition copy was for.

## Findings

| Question | Result |
|---|---|
| How many of the 31 days did users log? | 14 of 33 logged all 31; 21 logged 28 or more; only 1 logged under half (3 days) |
| Does wear fall off? | Users with a logged day: 31.0 per day in the first week, 24.6 in the last full week (May 12 is a partial export day and is excluded) |
| Wear vs movement | All-31-days users averaged 8,818 steps; 20 to 30 days, 8,135; under 20 days, 5,174 |
| Steps vs benchmarks | 65.1% of days under 10,000, but 10,000+ is the largest band (34.9% of days). 7 of 33 users average 10,000+; median user average 7,556 |
| Time of day | Busiest hour 18:00 to 19:00 on four of five weekdays (Tuesday: 12:00); Saturday 13:00; Sunday 10:00 |
| Sleep vs steps | Per night r = -0.19 (410 nights, 24 users); per-user means r = -0.07, p = 0.76 (n = 24). No support for "more movement, more sleep" |
| Sleep vs sedentary minutes | Per night r = -0.60, but mostly bookkeeping: without a sleep record the activity columns sum to ~1,405 of 1,440 minutes (sleep counted as sedentary); with one, ~972 |

## Cost

**$0.01** billed in Cost Explorer (December 3 to 4, 2026, UTC): public IPv4 $0.0046, Secrets Manager $0.0005.

Redshift compute did not appear on the bill, most likely because the first-use Redshift Serverless trial credit covered it. CloudWatch shows `ChargedSeconds` = 2,400 RPU-seconds for the workgroup, which is $0.25 at $0.375 per RPU-hour. Of that, `ComputeSeconds` = 243 RPU-seconds was actual compute; the rest is the 60-second minimum charge per query.

## Known limits

- `analytics.yaml` makes the workgroup publicly accessible with port 5439 open to one IP. Nothing ended up using that path: the Data API and Query Editor v2 don't need it. A rebuild should set `PubliclyAccessible: false` and drop the ingress rule.
- The dashboard is built from static CSV uploads, so it can't be shared as a live public report. The screenshot above is the record.
- 33 users, 31 days, self-selected, 2016 hardware. Directional only.
