{{
    config(
        materialized='table',
        tags=['customer_metrics', 'daily']
    )
}}

with orders as (
    select * from {{ ref('int_orders__enriched') }}
),

customers as (
    select * from {{ ref('stg_ecommerce__customers') }}
),

customer_metrics as (
    select
        customers.customer_id,
        customers.email,
        customers.created_at as customer_since,
        
        -- Order metrics
        count(distinct orders.order_id) as lifetime_orders,
        sum(case when orders.status = 'delivered' then 1 else 0 end) as delivered_orders,
        sum(case when orders.status = 'cancelled' then 1 else 0 end) as cancelled_orders,
        
        -- Revenue metrics
        sum(case when orders.status = 'delivered' then orders.recorded_total else 0 end) as lifetime_value,
        avg(case when orders.status = 'delivered' then orders.recorded_total else null end) as avg_order_value,
        
        -- Recency
        max(orders.order_date) as last_order_date,
        date_diff('day', max(orders.order_date), current_date()) as days_since_last_order,
        
        -- Flags
        case when max(orders.order_date) >= current_date() - INTERVAL '90 days'
            then true else false end as is_active_90d,
        sum(case when orders.has_amount_discrepancy then 1 else 0 end) as orders_with_discrepancies,
        
        current_localtimestamp() as dbt_updated_at
        
    from customers
    left join orders
        on customers.customer_id = orders.customer_id
    group by 1, 2, 3
)

select * from customer_metrics
