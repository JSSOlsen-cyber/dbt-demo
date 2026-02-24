{{
    config(
        materialized='view'
    )
}}

with source as (
    select * from {{ source('ecommerce', 'order_statuses') }}
),

renamed as (
    select
        status_code,
        status_name,
        description,
        is_terminal,
        sort_order
    from source
)

select * from renamed
