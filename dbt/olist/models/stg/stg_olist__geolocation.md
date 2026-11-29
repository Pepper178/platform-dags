{% docs stg_olist__geolocation %}
One coordinate per Brazilian zip-code prefix, for maps and distance estimates.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per zip_code_prefix (key `zip_code_prefix`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.geolocation` |
| **Used by** | `dim_customers` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Groups the ~1M source rows by `geolocation_zip_code_prefix`.
- Averages latitude/longitude; takes the alphabetically first city/state spelling.
- `source_rows` keeps how many source rows were averaged.

**Good to know**
- Coordinates are an average over a prefix area, not an address.
- A few prefixes used by customers or sellers are missing from the source; joins on it must be `left join`.

**Changing it:** If you need exact points, add a new model; don't change the grain of this one (marts join on it). Run `dbt build -s stg_olist__geolocation+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__geolocation.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__geolocation limit 10;
```
{% enddocs %}
