# Contributing to platform-dags

Rules that keep DAGs and dbt models easy to follow for the next developer. CI enforces what it can; reviewers check
the rest with the checklist at the bottom.

## dbt

**Layers** (one folder each, one Polaris namespace / StarRocks database each, inside catalog `warehouse`):

| Layer | Does | Doesn't |
|---|---|---|
| `stg` | 1:1 with one source table: rename to clear names, cast types, de-duplicate, add surrogate keys | join, aggregate, apply business rules |
| `marts` | business entities: `fct_*` (events, measures) and `dim_*` (descriptive), with an explicit grain | read sources directly |
| `cube` | aggregates for slicing (`cube_<measure>_<grain>_by_<dims>`) | row-level detail |
| `rpt` | consumer-facing tables; columns are a **contract** (add columns, don't rename or remove) | read `stg` directly |

**Naming**: `stg_<source>__<entity>` (double underscore), `fct_<event>`, `dim_<entity>`, `cube_...`, `rpt_...`.
Model file name = table name. Columns: `snake_case`; `<entity>_id` for keys, `*_at` for timestamps, `*_date` for
dates, `is_*`/`has_*` for booleans, `*_key` for surrogate keys.

**Every model has a `<model>.yml` and a `<model>.md` next to its `.sql`** (CI: `scripts/check_model_docs.py`).

`<model>.md` holds the doc block `{% docs <model> %}...{% enddocs %}`, the human-readable page of the table (shown by
`dbt docs` and readable on GitHub). Copy a neighbour's and adapt it; required sections: a one-line summary, the table
(**Layer**, **Grain**, **Materialization**, **Refresh**, **Built from**, **Used by**, **Who can read it**),
**How it is built**, **Good to know** (caveats, incremental behaviour), **Changing it:**, and a query example.

`<model>.yml` holds the machine-readable part:

- `description: '{{ doc("<model>") }}'` (the doc block above, nothing else);
- `config.meta`: `grain`, `materialization`, `refresh`, `upstream`, optional `notes` (plus the layer/owner from `dbt_project.yml`);
- **every column** described; a primary key with `unique` + `not_null`; `relationships` to parents;
  `accepted_values` for small enums.

Keep the `.md`, the `.yml` columns and the `.sql` in sync in the same PR. Sources are declared once in
`models/sources/_sources.yml` (doc blocks in `_sources.md`).

**SQL style** (sqlfluff, dialect `starrocks`): lowercase; import CTEs (`select * from {{ ref(...) }}`) first, then logic
CTEs, then a final `select` with explicit columns; never hard-code catalogs/databases (always `ref()`/`source()`);
quote nothing by hand (`cube` is a reserved word, dbt-starrocks quotes it).

**Materialization rules** (Iceberg on StarRocks, see `dbt/olist/README.md`):

| Case | Use |
|---|---|
| small table, or no reliable change column | `table` (default) |
| new rows arrive by date / batch | `incremental` + `incremental_strategy='dynamic_overwrite'` + `partition_by=['<date col>']` (partition column last in the select) |
| rows change and must be updated by key | `incremental` + `incremental_strategy='iceberg_upsert'` + `unique_key` |
| never | the built-in incremental `unique_key` merge: on Iceberg it silently appends duplicates |

## DAGs

- **Thin DAGs**: orchestration only. Reusable code goes in `dags/common/`; transformations belong in dbt.
- **One DAG per file**, `dag_id` = file name, and a **`<dag_id>.md`** next to it loaded as `doc_md` (CI fails without
  it): purpose, schedule, owner, inputs/outputs, what to do when it fails.
- Always set: `owner`, `tags`, `schedule`, `start_date` (fixed, in the past), `catchup`, `max_active_runs`, `retries`,
  and a `pool` for anything that hits the warehouse.
- **Fast to parse**: no network calls, database queries or heavy work at import time (Airflow parses DAG files every
  few seconds).
- **No secrets in code**: credentials come from environment variables or Airflow connections provided by the platform.
- **Idempotent tasks**: re-running a task for the same logical date gives the same result.

## Pull request checklist

- [ ] CI green (`pr-checks`).
- [ ] New/changed models have their `.md` (doc page) and `.yml` (every column, tests, `meta`) updated.
- [ ] New/changed DAGs have their `.md` updated.
- [ ] Ran the affected models locally (`dbt build -s <model>+`) or explained why not.
- [ ] `rpt` contract unchanged, or the change is announced to its consumers.
- [ ] Small commits, conventional messages (`feat(dbt): ...`, `fix(dags): ...`); rebase-merge.
