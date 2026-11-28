{{ config(materialized='incremental', incremental_strategy='dynamic_overwrite', partition_by=['review_month']) }}

with source as (
    select * from {{ source('raw_olist', 'order_reviews') }}
    {% if is_incremental() %}
        where review_creation_date >= (select max(review_month) from {{ this }})
    {% endif %}
),

ranked as (
    select
        *,
        row_number() over (
            partition by review_id, order_id order by review_answer_timestamp desc
        ) as row_rank
    from source
)

select
    concat(review_id, '-', order_id) as review_key,
    review_id,
    order_id,
    review_score as score,
    review_comment_title as comment_title,
    review_comment_message as comment_message,
    review_creation_date as created_at,
    review_answer_timestamp as answered_at,
    cast(date_trunc('month', review_creation_date) as date) as review_month
from ranked
where row_rank = 1
