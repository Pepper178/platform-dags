with products as (
    select * from {{ ref('stg_olist__products') }}
),

translation as (
    select * from {{ ref('stg_olist__product_category_translation') }}
)

select
    products.product_id,
    products.category_name_pt,
    coalesce(translation.category_name_en, products.category_name_pt, 'unknown') as category,
    products.photos,
    products.weight_g,
    products.length_cm,
    products.height_cm,
    products.width_cm
from products
left join translation on products.category_name_pt = translation.category_name_pt
