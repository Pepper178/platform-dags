with orders as (
    select * from {{ ref('stg_olist__orders') }}
),

items as (
    select
        order_id,
        count(*) as items,
        sum(price) as items_value,
        sum(freight_value) as freight_value
    from {{ ref('stg_olist__order_items') }}
    group by order_id
),

payments as (
    select
        order_id,
        sum(amount) as paid_amount
    from {{ ref('stg_olist__order_payments') }}
    group by order_id
),

reviews as (
    select
        order_id,
        avg(score) as review_score
    from {{ ref('stg_olist__order_reviews') }}
    group by order_id
)

select
    orders.order_id,
    orders.customer_id,
    orders.status,
    orders.purchased_at,
    cast(orders.purchased_at as date) as purchase_date,
    orders.delivered_to_customer_at,
    orders.estimated_delivery_at,
    coalesce(items.items, 0) as items,
    coalesce(items.items_value, 0) as items_value,
    coalesce(items.freight_value, 0) as freight_value,
    payments.paid_amount,
    reviews.review_score,
    datediff(orders.delivered_to_customer_at, orders.purchased_at) as delivery_days,
    orders.delivered_to_customer_at > orders.estimated_delivery_at as is_late,
    orders.delivered_to_customer_at is not null as is_delivered
from orders
left join items on orders.order_id = items.order_id
left join payments on orders.order_id = payments.order_id
left join reviews on orders.order_id = reviews.order_id
