{{ config(materialized='incremental', incremental_strategy='dynamic_overwrite', partition_by=['purchase_month']) }}

with items as (
    select * from {{ ref('fct_order_items') }}
    where
        order_status not in ('canceled', 'unavailable')
        {% if is_incremental() %}
            and purchase_date >= (select max(purchase_month) from {{ this }})
        {% endif %}
)

select
    concat(cast(purchase_date as varchar), '|', coalesce(category, 'unknown'), '|', coalesce(customer_state, '??'))
        as cell_key,
    purchase_date,
    coalesce(category, 'unknown') as category,
    coalesce(customer_state, '??') as customer_state,
    count(distinct order_id) as orders,
    count(*) as items,
    sum(price) as revenue,
    sum(freight_value) as freight,
    cast(date_trunc('month', purchase_date) as date) as purchase_month
from items
group by purchase_date, coalesce(category, 'unknown'), coalesce(customer_state, '??')
