with funnel as (
    select * from {{ ref('fct_seller_funnel') }}
)

select
    concat(cast(cast(date_trunc('month', first_contact_date) as date) as varchar), '|', origin) as cell_key,
    cast(date_trunc('month', first_contact_date) as date) as contact_month,
    origin,
    count(*) as leads,
    sum(case when is_won then 1 else 0 end) as won,
    sum(case when has_first_order then 1 else 0 end) as with_first_order,
    sum(case when is_won then 1 else 0 end) / count(*) as conversion_rate,
    avg(days_to_close) as avg_days_to_close,
    avg(days_to_first_order) as avg_days_to_first_order
from funnel
group by cast(date_trunc('month', first_contact_date) as date), origin
