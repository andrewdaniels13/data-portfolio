"""Local test for run_sql.py: a fake Data API client, no AWS calls.

Usage:  python test_run_sql_local.py
"""

import io

import run_sql


class FakeDataApi:
    def __init__(self, fail_on=None):
        self.sql, self.fail_on, self.polls = [], fail_on, 0

    def execute_statement(self, WorkgroupName, Database, Sql):
        assert WorkgroupName == "bellabeat" and Database == "bellabeat"
        self.sql.append(Sql)
        return {"Id": str(len(self.sql))}

    def describe_statement(self, Id):
        self.polls += 1
        sql = self.sql[int(Id) - 1]
        if self.polls % 2:                      # every other poll: still running
            return {"Status": "STARTED"}
        if self.fail_on and self.fail_on in sql:
            return {"Status": "FAILED", "Error": "fake COPY error"}
        return {"Status": "FINISHED", "Duration": 1_500_000_000,
                "HasResultSet": sql.startswith("SELECT")}

    def get_statement_result(self, Id, NextToken=None):
        meta = [{"name": "dataset"}, {"name": "row_count"}]
        if NextToken is None:
            return {"ColumnMetadata": meta, "NextToken": "p2",
                    "Records": [[{"stringValue": "daily"}, {"longValue": 868}]]}
        return {"ColumnMetadata": meta,
                "Records": [[{"stringValue": "hourly"}, {"longValue": 20467}],
                            [{"isNull": True}, {"longValue": 0}]]}


def check(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    return cond


def main():
    ok = True
    sql = "-- comment; with semicolon\nDROP TABLE x;\n\nCREATE TABLE x (a INT);\n"
    ok &= check("split drops comments, keeps 2 statements",
                run_sql.split_statements(sql) == ["DROP TABLE x",
                                                  "CREATE TABLE x (a INT)"])

    for f in ("schema.sql", "load.sql"):
        n = len(run_sql.split_statements(open(f).read()))
        want = {"schema.sql": 4, "load.sql": 5}[f]
        ok &= check(f"{f} splits into {want} statements (got {n})", n == want)

    fake, out = FakeDataApi(), io.StringIO()
    run_sql.run.__defaults__ = (0, lambda s: None)          # no real sleeping
    run_sql.main(["schema.sql", "load.sql"], client=fake, out=out)
    text = out.getvalue()
    ok &= check("all 9 statements sent in order",
                len(fake.sql) == 9 and fake.sql[5].startswith("COPY bellabeat_hourly"))
    ok &= check("result rows across 2 pages printed",
                "daily\t868" in text and "hourly\t20467" in text and "NULL\t0" in text)

    fake = FakeDataApi(fail_on="COPY bellabeat_daily")
    try:
        run_sql.main(["schema.sql", "load.sql"], client=fake, out=io.StringIO())
        ok &= check("COPY failure raises", False)
    except RuntimeError as e:
        ok &= check("COPY failure raises and stops", "fake COPY error" in str(e)
                    and len(fake.sql) == 5)

    print("ALL PASS" if ok else "SOME FAILED")


if __name__ == "__main__":
    main()
