{% docs stg_olist__order_reviews %}
Customer reviews of orders, de-duplicated to one row per review and order.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per review_key (review_id + order_id) (key `review_key`) |
| **Materialization** | incremental, dynamic_overwrite by review month |
| **Refresh** | re-processes the latest review month and anything newer; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.order_reviews` |
| **Used by** | `fct_orders` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Keeps the latest answer per (`review_id`, `order_id`) (`row_number()` by `review_answer_timestamp` desc).
- Adds `review_month` (month of `review_creation_date`) as the partition column.

**Good to know**
- Incremental with `dynamic_overwrite`: each run rewrites the newest `review_month` already loaded and every later month. Older months are only rebuilt with `--full-refresh`.
- Comment fields are free text in Portuguese and often empty.

**Changing it:** Changing the de-duplication rule needs `dbt build --full-refresh -s stg_olist__order_reviews+` so old months follow. Run `dbt build -s stg_olist__order_reviews+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__order_reviews.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__order_reviews limit 10;
```
{% enddocs %}
