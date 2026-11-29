{% docs cube_sales_daily_by_category_state %}
Sales aggregated per day, product category and customer state, for slicing in BI tools.

| | |
|---|---|
| **Layer** | `cube` (StarRocks `warehouse.`cube``) |
| **Grain** | one row per purchase_date x category x customer_state (key `cell_key`) |
| **Materialization** | incremental, dynamic_overwrite by purchase month |
| **Refresh** | re-processes the latest purchase month and anything newer; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `fct_order_items` |
| **Used by** | consumers (BI / SQL) |
| **Who can read it** | `dbt` (writes), `data-engineers`, `platform-admins` and **`analysts`** (read). Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- From `fct_order_items`, excluding orders with status `canceled` or `unavailable`.
- Counts distinct orders and items, sums revenue (`price`) and freight per cell.
- Missing category -> `unknown`, missing state -> `??`; `cell_key` concatenates the three dimensions.

**Good to know**
- Incremental with `dynamic_overwrite` by `purchase_month`: each run rewrites the newest month already loaded and later months.
- `orders` is distinct per cell: summing it across categories double-counts orders with items in several categories.

**Changing it:** New dimension: it changes the grain, so add a new cube instead of altering this one. Run `dbt build -s cube_sales_daily_by_category_state+` locally (see `dbt/olist/README.md`) and keep the column list in `cube_sales_daily_by_category_state.yml` in sync.

```sql
select * from warehouse.`cube`.cube_sales_daily_by_category_state limit 10;
```
{% enddocs %}
