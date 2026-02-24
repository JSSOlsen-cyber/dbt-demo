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

        -- Calculated measures
        round(
            sum(case when orders.status = 'delivered' then 1 else 0 end)::float
            / nullif(count(distinct orders.order_id), 0) * 100, 2
        ) as delivery_rate_pct,

        round(
            sum(case when orders.status = 'cancelled' then 1 else 0 end)::float
            / nullif(count(distinct orders.order_id), 0) * 100, 2
        ) as cancellation_rate_pct,

        max(orders.recorded_total) as largest_order_amount,

        date_diff('day', min(orders.order_date), max(orders.order_date)) as customer_tenure_days,

        round(
            count(distinct orders.order_id)::float
            / nullif(date_diff('month', min(orders.order_date), max(orders.order_date)), 0), 2
        ) as orders_per_month,

        current_localtimestamp() as dbt_updated_at
        
    from customers
    left join orders
        on customers.customer_id = orders.customer_id
    group by 1, 2, 3
)

select * from customer_metrics
