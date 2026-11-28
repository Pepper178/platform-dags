with source as (
    select * from {{ source('raw_olist', 'geolocation') }}
)

select
    geolocation_zip_code_prefix as zip_code_prefix,
    avg(geolocation_lat) as latitude,
    avg(geolocation_lng) as longitude,
    min(lower(geolocation_city)) as city,
    min(upper(geolocation_state)) as state,
    count(*) as source_rows
from source
group by geolocation_zip_code_prefix
