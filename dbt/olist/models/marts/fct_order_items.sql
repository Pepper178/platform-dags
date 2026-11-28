with items as (
    select * from {{ ref('stg_olist__order_items') }}
),

orders as (
    select
        order_id,
        customer_id,
        status,
        purchased_at
    from {{ ref('stg_olist__orders') }}
),

products as (
    select
        product_id,
        category
    from {{ ref('dim_products') }}
),

customers as (
    select
        customer_id,
        state
    from {{ ref('dim_customers') }}
)

select
    items.order_item_key,
    items.order_id,
    items.order_item_id,
    items.product_id,
    items.seller_id,
    orders.customer_id,
    orders.status as order_status,
    orders.purchased_at,
    cast(orders.purchased_at as date) as purchase_date,
    products.category,
    customers.state as customer_state,
    items.price,
    items.freight_value
from items
inner join orders on items.order_id = orders.order_id
left join products on items.product_id = products.product_id
left join customers on orders.customer_id = customers.customer_id
