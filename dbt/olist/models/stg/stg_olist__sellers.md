{% docs stg_olist__sellers %}
Sellers with their location.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per seller_id (key `seller_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.sellers` |
| **Used by** | `dim_sellers` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Renames `seller_zip_code_prefix` -> `zip_code_prefix`; `city` lower case, `state` upper case.

**Good to know**
- Acquisition data (marketing funnel) is joined later in `dim_sellers`.

**Changing it:** Renaming only. Run `dbt build -s stg_olist__sellers+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__sellers.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__sellers limit 10;
```
{% enddocs %}
