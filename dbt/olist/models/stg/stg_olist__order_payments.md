{% docs stg_olist__order_payments %}
Payments of each order; one order can be paid in several parts and with several methods.

| | |
|---|---|
| **Layer** | `stg` (StarRocks `warehouse.stg`) |
| **Grain** | one row per payment_key (order_id + payment_sequential) (key `payment_key`) |
| **Materialization** | table |
| **Refresh** | full rebuild daily; built daily 02:00 UTC by the Airflow DAG `dbt_olist` |
| **Built from** | source `raw_olist.order_payments` |
| **Used by** | `fct_orders` |
| **Who can read it** | `dbt` (writes), `data-engineers` and `platform-admins` (read). **Not** analysts. Policies: platform-infra `.charts/ranger/files/policies/`. |

**How it is built**
- Builds `payment_key` = `order_id` + `-` + `payment_sequential`.
- Renames `payment_value` -> `amount`, `payment_installments` -> `installments`.

**Good to know**
- Sum `amount` per order to get what was paid (done in `fct_orders.paid_amount`); it can differ slightly from item totals (vouchers, rounding).

**Changing it:** New payment types appear as new `payment_type` values; update the `accepted_values` test in the .yml. Run `dbt build -s stg_olist__order_payments+` locally (see `dbt/olist/README.md`) and keep the column list in `stg_olist__order_payments.yml` in sync.

```sql
select * from warehouse.stg.stg_olist__order_payments limit 10;
```
{% enddocs %}
