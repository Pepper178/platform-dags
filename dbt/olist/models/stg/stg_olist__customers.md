{% docs stg_olist__customers %}
Customer records as Olist attaches them to orders, with cleaned names and location.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per customer_id (one per order) (key `customer_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.customers` |
| **Used by** | `dim_customers` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Renames the source columns (`customer_zip_code_prefix` -> `zip_code_prefix`, ...).
- Normalises `city` to lower case and `state` to upper case.

**Good to know**
- `customer_id` is **per order**, not per person: one person who ordered twice has two `customer_id`s. Use `customer_unique_id` to count people.

**Changing it:** Pure renaming/casting only; anything that combines customers with other data belongs in `dim_customers`. Run `dbt build -s stg_olist__customers+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__customers.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__customers limit 10;
```
{% enddocs %}
