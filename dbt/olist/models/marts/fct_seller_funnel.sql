{{ config(materialized='incremental', incremental_strategy='iceberg_upsert', unique_key='mql_id') }}

with leads as (
    select
        *,
        row_number() over (partition by mql_id order by load_date desc) as row_rank
    from {{ ref('stg_marketing__mql') }}
),

deals as (
    select
        *,
        row_number() over (partition by mql_id order by load_date desc, won_at desc) as row_rank
    from {{ ref('stg_marketing__closed_deals') }}
),

first_orders as (
    select
        seller_id,
        min(purchased_at) as first_order_at,
        count(distinct order_id) as orders
    from {{ ref('fct_order_items') }}
    group by seller_id
)

select
    leads.mql_id,
    leads.first_contact_date,
    leads.origin,
    leads.landing_page_id,
    deals.seller_id,
    deals.won_at,
    deals.business_segment,
    deals.lead_type,
    deals.declared_monthly_revenue,
    first_orders.first_order_at,
    coalesce(first_orders.orders, 0) as seller_orders,
    deals.mql_id is not null as is_won,
    first_orders.first_order_at is not null as has_first_order,
    datediff(deals.won_at, leads.first_contact_date) as days_to_close,
    datediff(first_orders.first_order_at, deals.won_at) as days_to_first_order
from leads
left join deals on leads.mql_id = deals.mql_id and deals.row_rank = 1
left join first_orders on deals.seller_id = first_orders.seller_id
where leads.row_rank = 1
