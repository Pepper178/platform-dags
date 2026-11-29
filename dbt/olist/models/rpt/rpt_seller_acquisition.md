{% docs rpt_seller_acquisition %}
Seller acquisition per month and business segment: deals won, activation, declared revenue, speed.

| | |
|---|---|
| **Layer** | `rpt` (StarRocks `warehouse.rpt`) |
| **Grain** | one row per won_month x business_segment (key `cell_key`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `fct_seller_funnel` |
| **Used by** | consumers (BI / SQL) |
| **Who can read it** | `dbt` (writes), `data-engineers`, `platform-admins` and **`analysts`** (read). Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- From won leads in `fct_seller_funnel`.
- `sellers_active` = won sellers with at least one order; `activation_rate` = active / won.

**Good to know**
- **Consumer contract:** same rules as `rpt_sales_overview`.
- `avg_declared_monthly_revenue` is what sellers declared, not measured sales.

**Changing it:** Announce changes to the analysts before merging. Run `dbt build -s rpt_seller_acquisition+` locally (see `dbt/olist/README.md`) and keep the column list in `rpt_seller_acquisition.yml` in sync.

```sql
select * from warehouse.rpt.rpt_seller_acquisition limit 10;
```
{% enddocs %}
