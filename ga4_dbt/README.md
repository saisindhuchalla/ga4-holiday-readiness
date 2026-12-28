# ga4_dbt

dbt project that turns the raw GA4 sample into tested tables in BigQuery dataset `ga4_dataset`. Every number in the checkout decision comes from these marts. See `docs/PROJECT_STATUS.md` for the plan.

- **Staging:** cleaned events and items
- **Intermediate:** orders, rejected purchases, sessions and products
- **Marts (star schema):** `fct_sessions`, `fct_orders`, `fct_order_items`, `fct_product_daily`, and `dim_*` tables

A full build creates 19 tables and passes 93 tests (0 warnings, 0 errors). Totals reconcile to 360,129 sessions, 4,918 orders and $340,145 revenue.

## Run

```
dbt build
```

dbt reads the connection from `~/.dbt/profiles.yml`, which is not in the repo.

One test, `assert_staging_matches_stage1_tables`, compares against the hand-built tables in dataset `ga4_project`. If those have expired (the BigQuery sandbox deletes tables after 60 days), run `sql/01_stg_events.sql` and `sql/02_stg_items.sql` first.
