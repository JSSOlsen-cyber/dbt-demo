{{
    config(
        materialized='table',
        tags=['dimensions']
    )
}}

with customers as (
    select * from {{ ref('stg_ecommerce__customers') }}
),

customer_metrics as (
    select * from {{ ref('fct_customer_metrics') }}
),

dim_customers as (
    select
        customers.customer_id,
        customers.email,
        customers.first_name,
        customers.last_name,
        customers.first_name || ' ' || customers.last_name as full_name,
        customers.created_at as customer_since,
        
        -- Metrics from fct table
        coalesce(customer_metrics.lifetime_orders, 0) as lifetime_orders,
        coalesce(customer_metrics.lifetime_value, 0) as lifetime_value,
        coalesce(customer_metrics.is_active_90d, false) as is_active,
        
        -- Customer segment
        case
            when coalesce(customer_metrics.lifetime_orders, 0) = 0 then 'New'
            when coalesce(customer_metrics.lifetime_orders, 0) = 1 then 'One-time'
            when coalesce(customer_metrics.lifetime_orders, 0) <= 3 then 'Occasional'
            when coalesce(customer_metrics.lifetime_orders, 0) <= 10 then 'Regular'
            else 'VIP'
        end as customer_segment,
        
        current_localtimestamp() as dbt_updated_at
    from customers
    left join customer_metrics
        on customers.customer_id = customer_metrics.customer_id
)

select * from dim_customers