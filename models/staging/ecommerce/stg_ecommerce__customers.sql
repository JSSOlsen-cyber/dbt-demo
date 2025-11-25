{{
    config(
        materialized='view'
    )
}}

with source as (
    select * from {{ source('ecommerce', 'customers') }}
),

renamed as (
    select
        customer_id,
        email,
        first_name,
        last_name,
        created_at,
        updated_at
    from source
)

select * from renamed
