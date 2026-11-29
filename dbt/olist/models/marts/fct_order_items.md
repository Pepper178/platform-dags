{% docs fct_order_items %}
Sales fact at item level: what was sold, by whom, to whom, for how much.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per order_item_key (key `order_item_key`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_olist__order_items`, `stg_olist__orders`, `dim_products`, `dim_customers` |
| **Used by** | `cube_sales_daily_by_category_state`, `fct_seller_funnel` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- One row per `stg_olist__order_items` row.
- Adds order status, purchase time and `customer_id` from `stg_olist__orders` (`inner join`: items need an order).
- Adds `category` (`dim_products`) and `customer_state` (`dim_customers`).

**Good to know**
- Includes canceled/unavailable orders: filter on `order_status` when you report revenue (the cube does).
- `price` is per item; revenue = `sum(price)`.

**Changing it:** This feeds the sales cube and the seller funnel: keep `order_item_key` and the column meanings stable. Run `dbt build -s fct_order_items+` locally (see `dbt/olist/README.md`) and keep the column list in `fct_order_items.yml` in sync.

```sql
select * from warehouse.marts.fct_order_items limit 10;
```
{% enddocs %}
