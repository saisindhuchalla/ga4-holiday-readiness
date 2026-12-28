# Analysis queries

One query file per business problem, run on the dbt tables. Answers are in `docs/findings.md`.

```
python analysis/run_questions.py p1_     # one problem
python analysis/run_questions.py         # everything
```

Results are saved in `results/`, one CSV per query plus a summary.
