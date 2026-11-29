{% docs stg_olist__product_category_translation %}
Lookup from Portuguese product category names to English.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per category_name_pt (key `category_name_pt`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.product_category_name_translation` |
| **Used by** | `dim_products` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Renames `product_category_name` -> `category_name_pt`, `product_category_name_english` -> `category_name_en`.

**Good to know**
- A few categories used by products are missing here; `dim_products` falls back to the Portuguese name.

**Changing it:** Small static lookup: if you fix a translation, do it in the source data, not with SQL `case` statements. Run `dbt build -s stg_olist__product_category_translation+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__product_category_translation.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__product_category_translation limit 10;
```
{% enddocs %}
