{{
    config(
        materialized='view'
    )
}}

with source as (
    select * from {{ source('ecommerce', 'product_categories') }}
),

renamed as (
    select
        category_id,
        category_name,
        description
    from source
)

select * from renamed
