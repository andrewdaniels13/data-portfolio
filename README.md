# Portfolio: Cloud, Data and AI Architecture

Andrew Daniels · AWS Certified Solutions Architect - Professional · [LinkedIn](https://www.linkedin.com/in/and13) · [Medium](https://andrewndaniels0.medium.com)

This repo holds end-to-end AWS builds, each designed, run on real data and written up on Medium, oldest first. The first two were written up on Medium only; their code is not in this repo. Projects 3 to 6 are deployed with CloudFormation, and their code is here. Each one uses a different architecture on purpose. The point is the design choice: which services fit a workload, what they cost, how they are secured and how they fail.

## Architecture at work

The projects below are public versions of patterns I use at work:

- **Cost architecture (Alight):** reviewed EC2 compute and memory usage across 10 AWS accounts and turned the review into a rightsizing playbook other account teams ran. Rightsizing, Savings Plans, autoscaling and instance scheduling save $240K+ a year.
- **Lakehouse architecture (Freddie Mac):** designed a pipeline on a medallion lakehouse that moved cross-dataset queries from Snowflake to Dremio, with results in under 5 seconds, saving $300K a year in Snowflake chargeback costs. Reviewed new applications and AI tools against NIST, ISO and HIPAA before teams could use them.
- **AI on AWS (federal survey client):** a pipeline orchestrated with Step Functions, EventBridge, SQS and SNS that uses Amazon Bedrock to analyze free-text survey responses. Data moves through a medallion architecture with Lambda, Glue Data Catalog, S3 and Athena, and is shared with other organizations through AWS Clean Rooms without exposing raw records. Deployed from GitHub with GitHub Actions.
- **Modernization (Alight):** moved 10+ legacy C++ and C# applications to Java and Angular microservices, using GitHub Copilot, Claude and ChatGPT to speed up the conversion.

## The projects

| # | Project | Architecture | Stack | Post |
|---|---------|--------------|-------|------|
| 1 | AWS ETL Data Pipeline (Medium only) | Serverless data lake and BI | S3 · Glue · Glue Crawler · Athena · QuickSight | [Medium](https://andrewndaniels0.medium.com/aws-etl-data-pipeline-using-s3-glue-athena-and-quicksight-d73f0dd7170e) |
| 2 | ETL Pipeline with CloudFormation (Medium only) | Infrastructure as code | CloudFormation · S3 · Glue · Athena | [Medium](https://andrewndaniels0.medium.com/automating-your-etl-data-pipeline-with-aws-cloudformation-37d90b37e413) |
| 3 | [Cyclistic Pipeline](./cyclistic-pipeline/) | Event-driven serverless ETL | S3 · Lambda · Python (pandas) · CloudWatch | [Medium](https://andrewndaniels0.medium.com/event-driven-etl-for-bike-share-data-with-aws-lambda-and-python-9fa838c089cd) |
| 4 | [Cyclistic Analytics](./cyclistic-analytics/) | Relational warehouse | RDS PostgreSQL · R · Tableau | [Medium](https://andrewndaniels0.medium.com/analyzing-bike-share-rider-behavior-with-amazon-rds-r-and-tableau-df08461bbcff) |
| 5 | [Bellabeat Pipeline](./bellabeat-pipeline/) | Orchestrated distributed processing | Step Functions · transient EMR · PySpark · Parquet | [Medium](https://medium.com/@andrewndaniels0/orchestrating-a-wellness-data-pipeline-with-aws-step-functions-and-pyspark-on-emr-596a5d91c094) |
| 6 | [Bellabeat Analytics](./bellabeat-analytics/) | Serverless cloud warehouse and BI | Redshift Serverless · Jupyter · Looker Studio | [Medium](https://andrewndaniels0.medium.com/analyzing-wellness-tracker-data-with-amazon-redshift-python-and-looker-studio-f609bfc2af76) |

**1. AWS ETL Data Pipeline: serverless data lake and BI (July 2024).** Mock sales data in Excel and CSV moves through a data lake of three S3 buckets (staging, data warehouse and query results). A Glue job moves it from staging to the warehouse, a Glue Crawler catalogs it, Athena queries it with SQL and QuickSight turns it into dashboards.

**2. ETL Pipeline with CloudFormation: infrastructure as code (July 2024).** The same pipeline rebuilt with CloudFormation so the whole environment (the S3 buckets, the Glue Crawler and its role, the Glue ETL job and an Athena named query) is created from code. The post compares three ways to build it: Application Composer, a hand-written template and the IaC Generator.

**3. Cyclistic Pipeline: event-driven serverless ETL.** Twelve months of Chicago bike-share data, about six million rows, cleaned the moment each file lands. An S3 event triggers a Lambda function that normalizes schemas across releases, derives ride metrics, filters bad records and writes to a processed zone. Three separate guards stop a self-triggering loop: the event filter, split IAM statements and a prefix check in code. The IAM role can only read the raw prefix and write the processed one. The whole run stayed inside Lambda's free tier.

**4. Cyclistic Analytics: relational warehouse.** The cleaned data loaded into RDS PostgreSQL, provisioned with its own VPC, subnets and security group, analyzed with SQL and R, and presented as a Tableau dashboard: how do annual members and casual riders use the bikes differently?

**5. Bellabeat Pipeline: orchestrated distributed processing.** A Step Functions state machine checks the inputs with a Lambda function, starts an EMR cluster, runs a PySpark job that joins four Fitbit CSVs into two partitioned Parquet datasets, checks the output with a second Lambda function (row counts, partitions, schema) and shuts the cluster down. The cluster only exists while the job runs.

**6. Bellabeat Analytics: serverless warehouse and BI.** Project 5's Parquet output loaded into Redshift Serverless with `COPY`, explored in Jupyter and summarized in a Looker Studio dashboard with marketing recommendations. The admin password is managed by Secrets Manager. The run billed $0.01.

## How every project is built

- **Infrastructure as code:** from project 2 on, every stack is a CloudFormation template; from project 3 on, it is committed beside its code.
- **Least privilege:** each IAM role gets only the actions and paths its job needs.
- **Cost is designed in:** each project's README records what the run actually cost and which choices kept it low.
- **Real results only:** committed code, pipelines that actually ran, real screenshots and real numbers.
- **Nothing private:** no credentials, account IDs or live endpoints in code or screenshots.

## Certifications

AWS Certified Solutions Architect - Professional · AWS Certified Data Engineer - Associate · CompTIA Security+ · Google Data Analytics Professional · Generative AI Fundamentals (Google Cloud Skills Boost)

*Business scenarios adapted from the Google Data Analytics Capstone case studies (Cyclistic, Bellabeat).*
