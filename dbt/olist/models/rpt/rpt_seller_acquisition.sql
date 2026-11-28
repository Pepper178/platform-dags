with won as (
    select * from {{ ref('fct_seller_funnel') }}
    where is_won
)

select
    concat(cast(cast(date_trunc('month', won_at) as date) as varchar), '|', coalesce(business_segment, 'unknown'))
        as cell_key,
    cast(date_trunc('month', won_at) as date) as won_month,
    coalesce(business_segment, 'unknown') as business_segment,
    count(*) as sellers_won,
    sum(case when has_first_order then 1 else 0 end) as sellers_active,
    sum(case when has_first_order then 1 else 0 end) / count(*) as activation_rate,
    avg(declared_monthly_revenue) as avg_declared_monthly_revenue,
    avg(days_to_close) as avg_days_to_close,
    avg(days_to_first_order) as avg_days_to_first_order
from won
group by cast(date_trunc('month', won_at) as date), coalesce(business_segment, 'unknown')
