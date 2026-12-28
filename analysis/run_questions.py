#!/usr/bin/env python3
"""Run the business questions in analysis/queries/*.sql against BigQuery.

Each query file holds several questions, marked like this:

    -- name: A1_channel_performance
    -- question: Which channels bring the most revenue?
    select ...;

For every question the script saves a CSV in analysis/results/ and writes one readable
summary, analysis/results/summary.md, with every question and its result table.

Usage (from the repo root, with the virtual environment active):
    python analysis/run_questions.py            # run everything
    python analysis/run_questions.py funnel     # only files/questions whose name contains "funnel"

Authentication: the same Google login dbt uses (gcloud auth application-default login).
The project comes from the GCP_PROJECT environment variable, or from your dbt profile.
"""
import csv
import datetime
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent
QUERY_DIR = ROOT / "queries"
OUT_DIR = ROOT / "results"
MAX_BYTES_BILLED = 10 * 1024**3   # safety cap: BigQuery refuses a query that would scan more than 10 GB
MAX_ROWS_IN_SUMMARY = 40


def find_project():
    """Project ID from GCP_PROJECT, else from the dbt profile used by this repo."""
    if os.environ.get("GCP_PROJECT"):
        return os.environ["GCP_PROJECT"]
    try:
        import yaml
        profile = yaml.safe_load((pathlib.Path.home() / ".dbt" / "profiles.yml").read_text())["ga4_dbt"]
        return profile["outputs"][profile["target"]]["project"]
    except Exception:
        return None


def parse_queries(path):
    """Yield (name, question, sql) for each '-- name:' block in a query file."""
    text = path.read_text()
    for block in re.split(r"^-- name:\s*", text, flags=re.M)[1:]:
        name, _, rest = block.partition("\n")
        match = re.search(r"^-- question:\s*(.+)$", rest, flags=re.M)
        question = match.group(1).strip() if match else ""
        sql = "\n".join(l for l in rest.splitlines() if not l.startswith("-- question:"))
        yield name.strip(), question, sql.strip().rstrip(";")


def fmt(value):
    if value is None:
        return ""
    if isinstance(value, float):
        return f"{value:.4f}".rstrip("0").rstrip(".")
    return str(value)


def markdown_table(columns, rows):
    lines = ["| " + " | ".join(columns) + " |", "|" + "|".join("---" for _ in columns) + "|"]
    for row in rows[:MAX_ROWS_IN_SUMMARY]:
        lines.append("| " + " | ".join(fmt(v).replace("|", "/") for v in row) + " |")
    if len(rows) > MAX_ROWS_IN_SUMMARY:
        lines.append(f"\n_{len(rows) - MAX_ROWS_IN_SUMMARY} more rows in the CSV._")
    return "\n".join(lines)


def main(argv, client=None):
    pattern = argv[1].lower() if len(argv) > 1 else ""
    project = find_project()
    config = None
    if client is None:
        from google.cloud import bigquery
        client = bigquery.Client(project=project)
        config = bigquery.QueryJobConfig(maximum_bytes_billed=MAX_BYTES_BILLED)

    OUT_DIR.mkdir(exist_ok=True)
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    summary = [f"# Business question results\n\nRun: {stamp}\n"]
    ok = failed = 0

    for path in sorted(QUERY_DIR.glob("*.sql")):
        for name, question, sql in parse_queries(path):
            if pattern and pattern not in name.lower() and pattern not in path.name.lower():
                continue
            print(f"Running {name} ...", end=" ", flush=True)
            summary.append(f"## {name}\n\n**{question}**\n")
            try:
                result = client.query(sql, job_config=config).result()
                columns = [field.name for field in result.schema]
                rows = [list(row.values()) for row in result]
                with open(OUT_DIR / f"{name}.csv", "w", newline="") as handle:
                    writer = csv.writer(handle)
                    writer.writerow(columns)
                    writer.writerows([[fmt(v) for v in row] for row in rows])
                summary.append(markdown_table(columns, rows) + "\n")
                print(f"{len(rows)} rows")
                ok += 1
            except Exception as error:  # keep going: one bad query should not stop the rest
                message = str(error).strip().splitlines()[0][:300]
                summary.append(f"**ERROR:** {message}\n")
                print("ERROR:", message)
                failed += 1

    # a filtered run gets its own file, so it never overwrites the full summary.md
    summary_name = "summary.md" if not pattern else f"summary_{re.sub(r'[^a-z0-9]+', '_', pattern)}.md"
    (OUT_DIR / summary_name).write_text("\n".join(summary))
    print(f"\nDone: {ok} succeeded, {failed} failed. Summary: {OUT_DIR / summary_name}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
