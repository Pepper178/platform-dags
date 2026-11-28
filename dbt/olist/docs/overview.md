{% docs __overview__ %}
# olist

Analytics on the Olist e-commerce and marketing-funnel samples, built by dbt on StarRocks into Iceberg tables in
catalog **`warehouse`** (Polaris). Orchestrated by the Airflow DAG `dbt_olist` (Cosmos), daily at 02:00 UTC.

| Layer | Namespace | Purpose |
|---|---|---|
| stg | `warehouse.stg` | 1:1 with a source: rename, cast, de-duplicate. No joins. |
| marts | `warehouse.marts` | Business entities (facts and dimensions) with a stated grain. |
| cube | `warehouse.cube` | Aggregates for slicing (date x category x state, month x origin). |
| rpt | `warehouse.rpt` | Consumer-facing tables; columns are a stable contract. Analysts read only `cube` and `rpt`. |
{% enddocs %}
