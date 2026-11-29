{% docs stg_olist__order_items %}
The items of each order: product, seller, price and freight.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per order_item_key (order_id + order_item_id) (key `order_item_key`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.order_items` |
| **Used by** | `fct_order_items`, `fct_orders` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Builds the surrogate key `order_item_key` = `order_id` + `-` + `order_item_id`.
- Renames `shipping_limit_date` -> `shipping_limit_at`.

**Good to know**
- `price` and `freight_value` are per item in BRL; an order with 3 identical products has 3 rows.

**Changing it:** Keep `order_item_key` stable: `fct_order_items` and its tests are keyed on it. Run `dbt build -s stg_olist__order_items+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__order_items.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__order_items limit 10;
```
{% enddocs %}
