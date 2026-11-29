{% docs rpt_sales_overview %}
Monthly sales overview for management: orders, revenue, average ticket, delivery and satisfaction.

| | |
|---|---|
| **Layer** | `rpt` (StarRocks `warehouse.rpt`) |
| **Grain** | one row per purchase_month (key `purchase_month`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | `fct_orders` |
| **Used by** | consumers (BI / SQL) |
| **Who can read it** | `dbt` (writes), `data-engineers`, `platform-admins` and **`analysts`** (read). Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- From `fct_orders`, excluding `canceled` and `unavailable` orders.
- `avg_order_value` = revenue / orders; `late_delivery_rate` = late deliveries / delivered orders.

**Good to know**
- **Consumer contract:** dashboards read these columns. Add columns, never rename or remove them; changing a meaning needs a new column.
- Revenue is item value without freight (freight is a separate column).

**Changing it:** Announce changes to the analysts before merging; the column descriptions in the .yml are the contract. Run `dbt build -s rpt_sales_overview+` locally (see `dbt/olist/README.md`) and keep the column list in `rpt_sales_overview.yml` in sync.

```sql
select * from warehouse.rpt.rpt_sales_overview limit 10;
```
{% enddocs %}
