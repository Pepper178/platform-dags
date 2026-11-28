with sellers as (
    select * from {{ ref('stg_olist__sellers') }}
),

latest_deal as (
    select
        seller_id,
        mql_id,
        won_at,
        business_segment,
        row_number() over (partition by seller_id order by load_date desc, won_at desc) as row_rank
    from {{ ref('stg_marketing__closed_deals') }}
)

select
    sellers.seller_id,
    sellers.zip_code_prefix,
    sellers.city,
    sellers.state,
    latest_deal.mql_id as acquisition_mql_id,
    latest_deal.won_at as acquired_at,
    latest_deal.business_segment,
    latest_deal.mql_id is not null as acquired_via_marketing
from sellers
left join latest_deal on sellers.seller_id = latest_deal.seller_id and latest_deal.row_rank = 1
