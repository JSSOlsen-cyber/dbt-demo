{{
    config(
        materialized='view'
    )
}}

with source as (
    select * from {{ source('ecommerce', 'products') }}
),

renamed as (
    select
        product_id,
        product_name,
        category_id,
        unit_price,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed
