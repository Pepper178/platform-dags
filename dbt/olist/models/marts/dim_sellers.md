{% docs dim_sellers %}
Seller dimension with location and, when the seller came through marketing, the deal that acquired them.

| | |
|---|---|
| **Layer** | `marts` (StarRocks `warehouse.marts`) |
| **Grain** | one row per seller_id (key `seller_id`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `stg_olist__sellers`, `stg_marketing__closed_deals` |
| **Used by** | consumers (BI / SQL) |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Starts from `stg_olist__sellers`.
- Joins the latest closed deal per seller (newest `load_date`, then newest `won_at`) from `stg_marketing__closed_deals`.
- `acquired_via_marketing` = a deal was found.

**Good to know**
- Most sellers predate the marketing funnel dataset, so `acquired_via_marketing` is false for them, not unknown.

**Changing it:** Keep one row per `seller_id`: `fct_order_items` relationships depend on it. Run `dbt build -s dim_sellers+` locally (see `dbt/olist/README.md`) and keep the column list in `dim_sellers.yml` in sync.

```sql
select * from warehouse.marts.dim_sellers limit 10;
```
{% enddocs %}
