{% docs stg_marketing__closed_deals %}
Leads that closed as sellers (closed deals), one row per deal per landed batch.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per deal_load_key (mql_id + load_date) (key `deal_load_key`) |
| **Materialization** | incremental, dynamic_overwrite by load_date |
| **Refresh** | adds only batches newer than the latest loaded load_date; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_ldz.olist_closed_deals` |
| **Used by** | `dim_sellers`, `fct_seller_funnel` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Reads `raw_ldz.olist_closed_deals`.
- De-duplicates within a batch (latest `won_date` per `mql_id` and `load_date`).
- Renames `won_date` -> `won_at`; key `deal_load_key` = `mql_id` + `|` + `load_date`.

**Good to know**
- Same incremental behaviour as `stg_marketing__mql` (by `load_date`).
- `declared_*` values are what the seller declared to the sales rep, not measured.

**Changing it:** Same as `stg_marketing__mql`: view first, then model, then `--full-refresh`. Run `dbt build -s stg_marketing__closed_deals+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_marketing__closed_deals.yml` in sync.

```sql
select * from warehouse.stg.stg_marketing__closed_deals limit 10;
```
{% enddocs %}
