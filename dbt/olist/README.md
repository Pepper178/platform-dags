# dbt project `olist`

Olist e-commerce + marketing-funnel samples → Iceberg tables in StarRocks catalog **`warehouse`** (Apache Polaris,
files in `s3://warehouse/<layer>/<table>/`). Run daily by the Airflow DAG `dbt_olist`.
Conventions: [../../CONTRIBUTING.md](../../CONTRIBUTING.md). Browse everything with `dbt docs generate && dbt docs serve`.

## Lineage

```
raw_olist (Postgres sample_olist, JDBC)    raw_ldz (landed CSVs, FILES() views)
        │                                          │
   stg_olist__*  (9)                         stg_marketing__mql, stg_marketing__closed_deals
        │                                          │
   dim_customers, dim_products, dim_sellers, fct_orders, fct_order_items, fct_seller_funnel     (marts)
        │                                          │
   cube_sales_daily_by_category_state       cube_funnel_monthly_by_origin                       (cube)
        │                                          │
   rpt_sales_overview                        rpt_seller_acquisition                               (rpt)
```

## Layout

| Path | What |
|---|---|
| `dbt_project.yml` | Catalog `warehouse`; per layer `+schema` (the StarRocks database) and `+database` (marks the external catalog for dbt-starrocks). |
| `profiles.yml` | One profile `olist`, target `dev`; host defaults to the in-cluster FE service, override with `DBT_STARROCKS_HOST`. |
| `models/<layer>/<model>.sql` + `.yml` + `.md` | The model; its columns, tests and `meta`; its doc page (`{% docs <model> %}`: grain, lineage, access, caveats, how to change it). Start reading a table at its `.md`. |
| `models/sources/` | Source declarations + docs. |
| `macros/iceberg_upsert.sql` | Custom incremental strategy: delete rows whose key is in the batch, then insert (single or composite key). |
| `macros/generate_schema_name.sql` | Uses `+schema` as-is (no `stg_` prefix): the schema is the StarRocks database. |
| `docs/overview.md` | Project overview shown on the dbt docs front page. |

## Things specific to StarRocks + Iceberg

- **Incremental strategies**: the built-in `unique_key` merge does **not** de-duplicate on Iceberg (it appends).
  Use `dynamic_overwrite` + `partition_by` (replaces the partitions the run produced) or `iceberg_upsert` (by key).
- **Partition columns must be the last columns** of the select.
- **`cube` is a reserved word** in StarRocks; dbt quotes relation names, so `ref()` is safe. In ad-hoc SQL write
  `` warehouse.`cube`.<table> ``.
- `raw_ldz.*` carry a `load_date` column stamped at ingestion; never use `FILES()` `columns_from_path` for filtering
  (StarRocks 4.1.8 returns no rows).
- Iceberg deletes (from `iceberg_upsert`) leave small delete files; compact occasionally at larger volumes.

## Running locally

Needs network access to StarRocks (`<host>:9030`, admin network) and the password of user `dbt`
(Vault `platform/starrocks/dbt`). Using the Airflow image (`<airflow-image>`, see the repo README), from the repo root:

```bash
docker run --rm -u "$(id -u):0" -e HOME=/tmp -e DBT_STARROCKS_PASSWORD=... -e DBT_STARROCKS_HOST=<host> \
  -v "$PWD:/repo" -w /repo/dbt/olist <airflow-image> \
  /opt/dbt-venv/bin/dbt build --profiles-dir . -s <model>+          # add --full-refresh to rebuild an incremental model
```

Writes go to the shared warehouse: build only the models you are changing (`-s <model>+`). Read a table's doc page
(`models/<layer>/<model>.md`) before changing it: it lists what uses the table and how its incremental logic behaves.

## Starting from an empty warehouse

The first run creates every table (incremental models build in full). Tests that compare two models run after both
exist (Cosmos `should_detach_multiple_parents_tests`), so a fresh environment goes green on its first run.
