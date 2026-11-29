{% docs stg_olist__products %}
Product catalogue with clean column names (the source misspells `lenght`).

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per product_id (key `product_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.products` |
| **Used by** | `dim_products` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Renames `product_name_lenght` -> `name_length`, `product_description_lenght` -> `description_length`, `product_photos_qty` -> `photos`, ...
- Keeps the Portuguese category name; the English name is added in `dim_products`.

**Good to know**
- Some products have no category and null dimensions.

**Changing it:** Renaming only; derived attributes (category in English, size classes, ...) belong in `dim_products`. Run `dbt build -s stg_olist__products+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__products.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__products limit 10;
```
{% enddocs %}
