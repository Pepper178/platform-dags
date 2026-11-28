{{ config(materialized='incremental', incremental_strategy='dynamic_overwrite', partition_by=['load_date']) }}

with source as (
    select * from {{ source('raw_ldz', 'olist_closed_deals') }}
    {% if is_incremental() %}
        where load_date > (select max(load_date) from {{ this }})
    {% endif %}
),

ranked as (
    select
        *,
        row_number() over (partition by mql_id, load_date order by won_date desc) as row_rank
    from source
)

select
    concat(mql_id, '|', cast(load_date as varchar)) as deal_load_key,
    mql_id,
    seller_id,
    sdr_id,
    sr_id,
    won_date as won_at,
    business_segment,
    lead_type,
    lead_behaviour_profile,
    has_company,
    has_gtin,
    average_stock,
    business_type,
    declared_product_catalog_size,
    declared_monthly_revenue,
    load_date
from ranked
where row_rank = 1
