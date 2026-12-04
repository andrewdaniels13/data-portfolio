"""Run .sql files against Redshift Serverless through the Redshift Data API.

Usage:  python run_sql.py schema.sql load.sql

Each file is split into statements on ';' (full-line '--' comments are
dropped first, so keep semicolons out of string literals). Statements run
one at a time, in order; the first failure stops the run. Result sets are
printed as tab-separated rows.

The Data API authenticates with your AWS credentials, so no database
password or open port is needed for this script. Workgroup and database
come from BB_WORKGROUP / BB_DATABASE (default: bellabeat / bellabeat).
"""

import os
import sys
import time

import boto3


def split_statements(text):
    lines = [ln for ln in text.splitlines() if not ln.strip().startswith("--")]
    return [s.strip() for s in "\n".join(lines).split(";") if s.strip()]


def cell(field):
    if field.get("isNull"):
        return "NULL"
    for key in ("stringValue", "longValue", "doubleValue", "booleanValue"):
        if key in field:
            return str(field[key])
    return "?"


def run(client, sql, workgroup, database, poll=1.0, sleep=time.sleep):
    stmt_id = client.execute_statement(
        WorkgroupName=workgroup, Database=database, Sql=sql)["Id"]
    while True:
        d = client.describe_statement(Id=stmt_id)
        if d["Status"] in ("FINISHED", "FAILED", "ABORTED"):
            break
        sleep(poll)
    if d["Status"] != "FINISHED":
        raise RuntimeError(f"{d['Status']}: {d.get('Error', 'no error text')}")
    rows, header = [], None
    if d.get("HasResultSet"):
        kwargs = {"Id": stmt_id}
        while True:
            r = client.get_statement_result(**kwargs)
            header = [c["name"] for c in r["ColumnMetadata"]]
            rows += [[cell(f) for f in rec] for rec in r["Records"]]
            if not r.get("NextToken"):
                break
            kwargs["NextToken"] = r["NextToken"]
    return d, header, rows


def main(paths, client=None, out=sys.stdout):
    workgroup = os.environ.get("BB_WORKGROUP", "bellabeat")
    database = os.environ.get("BB_DATABASE", "bellabeat")
    client = client or boto3.client("redshift-data")
    for path in paths:
        with open(path) as f:
            statements = split_statements(f.read())
        for sql in statements:
            first = sql.splitlines()[0]
            d, header, rows = run(client, sql, workgroup, database)
            secs = d.get("Duration", 0) / 1e9
            print(f"OK  {path}: {first}  ({secs:.2f} s)", file=out)
            if header:
                print("\t".join(header), file=out)
                for row in rows:
                    print("\t".join(row), file=out)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    try:
        main(sys.argv[1:])
    except RuntimeError as e:
        sys.exit(f"FAILED  {e}")
