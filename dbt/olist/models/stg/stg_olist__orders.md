{% docs stg_olist__orders %}
Orders with their status and lifecycle timestamps (purchase, approval, carrier, delivery, estimate).

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per order_id (key `order_id`) |
| **Materialization** | incremental, dynamic_overwrite by purchase month |
| **Refresh** | re-processes the latest purchase month and anything newer; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.orders` |
| **Used by** | `fct_order_items`, `fct_orders` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Renames the `order_*` timestamps to `*_at`.
- Adds `purchase_month` (month of `purchased_at`) as the partition column.

**Good to know**
- Incremental with `dynamic_overwrite` by `purchase_month`: each run rewrites the newest month already loaded and all later months, so status changes inside the current month are picked up; older months only change with `--full-refresh`.
- Partition column must stay the last column of the select (StarRocks/Iceberg rule).

**Changing it:** Adding a column: add it before `purchase_month`, then run once with `--full-refresh` so all months have it. Run `dbt build -s stg_olist__orders+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__orders.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__orders limit 10;
```
{% enddocs %}
