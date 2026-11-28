with source as (
    select * from {{ source('raw_olist', 'order_payments') }}
)

select
    concat(order_id, '-', cast(payment_sequential as varchar)) as payment_key,
    order_id,
    payment_sequential,
    payment_type,
    payment_installments as installments,
    payment_value as amount
from source
