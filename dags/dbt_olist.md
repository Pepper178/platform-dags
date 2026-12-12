# dbt_olist

Builds the **olist** dbt project (`dbt/olist`) into Iceberg tables in StarRocks catalog **`warehouse`**:
`stg` → `marts` → `cube` → `rpt`. One Airflow task per dbt model (Cosmos), each followed by that model's tests; a test that references several
models (e.g. `relationships` from a fact to a dimension) is its own task and runs after all of them.

| | |
|---|---|
| Schedule | cron from the Airflow Variable `dbt_olist_schedule` (e.g. `0 2 * * *`, UTC); not set = manual runs only. No catch-up, one run at a time |
| Owner | data-engineering |
| Pool | `dbt` (4 slots): at most 4 models run at once |
| Retries | 1 (after 2 min) |
| Sources | `raw_olist` (Postgres `sample_olist` via JDBC), `raw_ldz` (landed marketing CSVs) |
| Where it runs | Airflow task pods (KubernetesExecutor), dbt from `/opt/dbt-venv`, as StarRocks user `dbt` |

**Incremental models**: `stg_olist__orders`, `stg_olist__order_reviews`, `cube_sales_daily_by_category_state`
re-process their newest month; `stg_marketing__mql` / `stg_marketing__closed_deals` add only new `load_date` batches;
`fct_seller_funnel` upserts by `mql_id`. Everything else is rebuilt each run.

**Recent changes**: `fct_orders.is_delivered` added (2026-11-28).

**When a task fails**: open its log (kept in `s3://airflow-logs`). Model errors are dbt/SQL errors; test failures mean
the data broke an expectation in the model's `.yml`. Fix in `dbt/olist`, merge to `main`; CI publishes to `deploy/dev`
and Airflow picks it up within about a minute. Clear the failed task to retry.

**Full refresh** of one model: run dbt locally against StarRocks (`dbt build -s <model> --full-refresh`, see the dbt
project README), then let the DAG continue incrementally.
