{{ config(materialized='incremental', incremental_strategy='dynamic_overwrite', partition_by=['load_date']) }}

with source as (
    select * from {{ source('raw_ldz', 'olist_mql') }}
    {% if is_incremental() %}
        where load_date > (select max(load_date) from {{ this }})
    {% endif %}
),

ranked as (
    select
        *,
        row_number() over (partition by mql_id, load_date order by first_contact_date) as row_rank
    from source
)

select
    concat(mql_id, '|', cast(load_date as varchar)) as mql_load_key,
    mql_id,
    first_contact_date,
    landing_page_id,
    coalesce(origin, 'unknown') as origin,
    load_date
from ranked
where row_rank = 1
