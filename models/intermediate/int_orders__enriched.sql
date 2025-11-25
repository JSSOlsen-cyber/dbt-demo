{{
    config(
        materialized='view'
    )
}}

with orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

order_items as (
    select * from {{ ref('stg_ecommerce__order_items') }}
),

aggregated as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        orders.status,
        
        -- Aggregated metrics
        count(order_items.order_item_id) as item_count,
        sum(order_items.quantity) as total_quantity,
        sum(order_items.quantity * order_items.unit_price) as calculated_total,
        
        -- Data quality flag
        case
            when abs(sum(order_items.quantity * order_items.unit_price) - orders.total_amount) > 0.01
            then true
            else false
        end as has_amount_discrepancy,
        
        max(orders.total_amount) as recorded_total,
        max(orders.created_at) as created_at,
        max(orders.updated_at) as updated_at
    from orders
    left join order_items
        on orders.order_id = order_items.order_id
    group by orders.order_id, orders.customer_id, orders.order_date, orders.status, orders.total_amount)

select * from aggregated
