{% docs fct_seller_funnel %}
Marketing funnel per lead: first contact -> closed deal -> the seller's first order.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per mql_id (key `mql_id`) |
| **Materialization** | incremental, iceberg_upsert on mql_id |
| **Refresh** | upserts every lead daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_marketing__mql`, `stg_marketing__closed_deals`, `fct_order_items` |
| **Used by** | `cube_funnel_monthly_by_origin`, `rpt_seller_acquisition` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Newest batch per lead from `stg_marketing__mql` and per deal from `stg_marketing__closed_deals`.
- First order date and order count per seller from `fct_order_items`.
- Derives `is_won`, `has_first_order`, `days_to_close`, `days_to_first_order`.

**Good to know**
- Incremental with the custom `iceberg_upsert` strategy on `mql_id` (macros/iceberg_upsert.sql): every run deletes the leads it produces and inserts them again, so a lead's status updates in place. The built-in merge does not de-duplicate on Iceberg.
- `seller_orders` counts all orders of the seller, not only those after the deal.

**Changing it:** after a logic change for existing leads, run `dbt build -s fct_seller_funnel+ --full-refresh` once. Run `dbt build -s fct_seller_funnel+` locally (see `dbt/olist/README.md`) and keep the column list in `fct_seller_funnel.yml` in sync.

```sql
select * from warehouse.marts.fct_seller_funnel limit 10;
```
{% enddocs %}
