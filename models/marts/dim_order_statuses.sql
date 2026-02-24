{{
    config(
        materialized='table',
        tags=['dimensions']
    )
}}

with statuses as (
    select * from {{ ref('stg_ecommerce__order_statuses') }}
),

dim_order_statuses as (
    select
        status_code,
        status_name,
        description,
        is_terminal,
        sort_order,
        current_localtimestamp() as dbt_updated_at
    from statuses
)

select * from dim_order_statuses
order by sort_order
