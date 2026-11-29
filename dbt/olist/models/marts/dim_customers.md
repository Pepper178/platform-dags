{% docs dim_customers %}
Customer dimension: who ordered and where they are, with map coordinates.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per customer_id (key `customer_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_olist__customers`, `stg_olist__geolocation` |
| **Used by** | `fct_order_items` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Starts from `stg_olist__customers` (one row per `customer_id`).
- Adds latitude/longitude from `stg_olist__geolocation` by zip-code prefix (`left join`: customers without a known prefix keep null coordinates).

**Good to know**
- Grain is per order-level `customer_id`; count people with `count(distinct customer_unique_id)`.

**Changing it:** Keep the grain: `fct_orders` and `fct_order_items` join on `customer_id` and test the relationship. Run `dbt build -s dim_customers+` locally (see `dbt/olist/README.md`) and keep the column list in `dim_customers.yml` in sync.

```sql
select * from warehouse.marts.dim_customers limit 10;
```
{% enddocs %}
