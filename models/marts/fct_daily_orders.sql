{{
    config(
        materialized='table',
        tags=['daily_metrics']
    )
}}

with orders as (
    select * from {{ ref('int_orders__enriched') }}
),

daily_summary as (
    select
        cast(order_date as date) as order_date,
        count(distinct order_id) as total_orders,
        count(distinct customer_id) as unique_customers,
        sum(case when status = 'delivered' then 1 else 0 end) as delivered_orders,
        sum(case when status = 'cancelled' then 1 else 0 end) as cancelled_orders,
        sum(case when status = 'pending' then 1 else 0 end) as pending_orders,
        sum(recorded_total) as total_revenue,
        avg(recorded_total) as avg_order_value,
        sum(item_count) as total_items_sold,

        -- Calculated measures
        round(
            sum(case when status = 'delivered' then 1 else 0 end)::float
            / nullif(count(distinct order_id), 0) * 100, 2
        ) as delivery_rate_pct,

        round(
            sum(case when status = 'cancelled' then 1 else 0 end)::float
            / nullif(count(distinct order_id), 0) * 100, 2
        ) as cancellation_rate_pct,

        round(
            sum(recorded_total)::float
            / nullif(sum(item_count), 0), 2
        ) as revenue_per_item,

        max(recorded_total) as largest_order_amount,
        min(recorded_total) as smallest_order_amount,

        current_localtimestamp() as dbt_updated_at
    from orders
    group by 1
),

with_running as (
    select
        *,
        sum(total_revenue) over (order by order_date) as cumulative_revenue,
        sum(total_orders) over (order by order_date) as cumulative_orders,
        avg(total_revenue) over (
            order by order_date
            rows between 6 preceding and current row
        ) as revenue_7d_moving_avg
    from daily_summary
)

select * from with_running
order by order_date desc