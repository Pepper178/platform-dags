{% docs stg_marketing__mql %}
Marketing qualified leads (MQLs) from the landing zone, one row per lead per landed batch.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per mql_load_key (mql_id + load_date) (key `mql_load_key`) |
| **Materialization** | incremental, dynamic_overwrite by load_date |
| **Refresh** | adds only batches newer than the latest loaded load_date; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_ldz.olist_mql` |
| **Used by** | `fct_seller_funnel` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Reads `raw_ldz.olist_mql` (FILES() view over `s3://ldz/...`).
- De-duplicates within a batch (first `first_contact_date` per `mql_id` and `load_date`).
- Fills a missing `origin` with `unknown`.
- Key `mql_load_key` = `mql_id` + `|` + `load_date`.

**Good to know**
- Incremental with `dynamic_overwrite` by `load_date`: a run adds only batches newer than the newest one loaded. Re-landing an older `load_date` needs `--full-refresh`.
- The same lead appears in every batch that contains it; downstream models pick the newest batch per lead (`fct_seller_funnel`).

**Changing it:** New columns in the landed files: add them to the `raw_ldz` view first (platform-infra `starrocks-init.sh`), then here, then `--full-refresh`. Run `dbt build -s stg_marketing__mql+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_marketing__mql.yml` in sync.

```sql
select * from warehouse.stg.stg_marketing__mql limit 10;
```
{% enddocs %}
