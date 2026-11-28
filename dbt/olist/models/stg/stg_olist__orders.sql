{{ config(materialized='incremental', incremental_strategy='dynamic_overwrite', partition_by=['purchase_month']) }}

with source as (
    select * from {{ source('raw_olist', 'orders') }}
    {% if is_incremental() %}
        where order_purchase_timestamp >= (select max(purchase_month) from {{ this }})
    {% endif %}
)

select
    order_id,
    customer_id,
    order_status as status,
    order_purchase_timestamp as purchased_at,
    order_approved_at as approved_at,
    order_delivered_carrier_date as delivered_to_carrier_at,
    order_delivered_customer_date as delivered_to_customer_at,
    order_estimated_delivery_date as estimated_delivery_at,
    cast(date_trunc('month', order_purchase_timestamp) as date) as purchase_month
from source
