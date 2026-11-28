with orders as (
    select * from {{ ref('fct_orders') }}
    where status not in ('canceled', 'unavailable')
)

select
    cast(date_trunc('month', purchase_date) as date) as purchase_month,
    count(*) as orders,
    sum(items_value) as revenue,
    sum(items_value) / count(*) as avg_order_value,
    sum(freight_value) as freight,
    avg(review_score) as avg_review_score,
    avg(delivery_days) as avg_delivery_days,
    sum(case when is_late then 1 else 0 end) / sum(case when delivered_to_customer_at is not null then 1 else 0 end)
        as late_delivery_rate
from orders
group by cast(date_trunc('month', purchase_date) as date)
