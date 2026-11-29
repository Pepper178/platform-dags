{% docs cube_funnel_monthly_by_origin %}
Marketing funnel aggregated per month of first contact and lead origin (channel).

| | |
|---|---|
| **Layer** | `cube` (StarRocks `warehouse.`cube``) |
| **Grain** | one row per contact_month x origin (key `cell_key`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `fct_seller_funnel` |
| **Used by** | consumers (BI / SQL) |
| **Who can read it** | `dbt` (writes), `data-engineers`, `platform-admins` and **`analysts`** (read). Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- From `fct_seller_funnel`.
- Counts leads, won deals and won sellers with a first order; `conversion_rate` = won / leads; averages time to close and to first order.

**Good to know**
- Rates are per cell; to combine cells, recompute from `won` and `leads` instead of averaging rates.

**Changing it:** Keep the grain (`contact_month` x `origin`); add new measures as columns. Run `dbt build -s cube_funnel_monthly_by_origin+` locally (see `dbt/olist/README.md`) and keep the column list in `cube_funnel_monthly_by_origin.yml` in sync.

```sql
select * from warehouse.`cube`.cube_funnel_monthly_by_origin limit 10;
```
{% enddocs %}
