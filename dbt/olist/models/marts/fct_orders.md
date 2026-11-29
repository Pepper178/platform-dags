{% docs fct_orders %}
Order fact: one row per order with totals, payment, review and delivery performance.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per order_id (key `order_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_olist__orders`, `stg_olist__order_items`, `stg_olist__order_payments`, `stg_olist__order_reviews` |
| **Used by** | `rpt_sales_overview` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Starts from `stg_olist__orders`.
- Aggregates items (count, value, freight), payments (paid amount) and reviews (average score) per order and joins them (`left join`: orders without items/payments/reviews keep 0 or null).
- Derives `delivery_days` (purchase -> delivery), `is_late` (delivered after the estimate) and `is_delivered`.

**Good to know**
- `delivery_days` and `is_late` are null for orders not delivered.
- Includes canceled/unavailable orders; `rpt_sales_overview` filters them.

**Changing it:** New measures: add them as columns here (with a test) rather than computing them again in reports. Run `dbt build -s fct_orders+` locally (see `dbt/olist/README.md`) and keep the column list in `fct_orders.yml` in sync.

```sql
select * from warehouse.marts.fct_orders limit 10;
```
{% enddocs %}
