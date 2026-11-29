{% docs dim_products %}
Product dimension with a readable English category.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per product_id (key `product_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_olist__products`, `stg_olist__product_category_translation` |
| **Used by** | `fct_order_items` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Joins `stg_olist__products` to the category translation.
- `category` = English name, else Portuguese name, else `unknown` (never null, so group-bys are clean).

**Good to know**
- Use `category` for reporting; `category_name_pt` is kept for traceability.

**Changing it:** Changing `category` changes every sales cube and report: check `cube_sales_daily_by_category_state` after a change. Run `dbt build -s dim_products+` locally (see `dbt/olist/README.md`) and keep the column list in `dim_products.yml` in sync.

```sql
select * from warehouse.marts.dim_products limit 10;
```
{% enddocs %}
