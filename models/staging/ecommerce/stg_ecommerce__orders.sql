{{
    config(
        materialized='view'
    )
}}

with source as (
    select * from {{ source('ecommerce', 'orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        order_date,
        total_amount,
        status,
        created_at,
        updated_at
    from source
)

select * from renamed
