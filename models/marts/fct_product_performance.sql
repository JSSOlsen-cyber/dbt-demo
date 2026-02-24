{{
    config(
        materialized='table',
        tags=['product_metrics']
    )
}}

with order_items as (
    select * from {{ ref('stg_ecommerce__order_items') }}
),

orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

product_summary as (
    select
        order_items.product_id,
        count(distinct order_items.order_id) as orders_with_product,
        sum(order_items.quantity) as total_quantity_sold,
        sum(order_items.quantity * order_items.unit_price) as total_revenue,
        avg(order_items.unit_price) as avg_unit_price,
        min(order_items.unit_price) as min_unit_price,
        max(order_items.unit_price) as max_unit_price,
        min(orders.order_date) as first_order_date,
        max(orders.order_date) as last_order_date,

        -- Calculated measures
        round(
            sum(order_items.quantity * order_items.unit_price)::float
            / nullif(sum(order_items.quantity), 0), 2
        ) as revenue_per_unit,

        round(
            sum(order_items.quantity)::float
            / nullif(count(distinct order_items.order_id), 0), 2
        ) as avg_quantity_per_order,

        date_diff('day', min(orders.order_date), max(orders.order_date)) as selling_period_days,

        round(
            sum(order_items.quantity)::float
            / nullif(date_diff('day', min(orders.order_date), max(orders.order_date)), 0), 2
        ) as units_sold_per_day,

        max(order_items.unit_price) - min(order_items.unit_price) as price_range,

        current_localtimestamp() as dbt_updated_at
    from order_items
    left join orders
        on order_items.order_id = orders.order_id
    group by 1
),

ranked as (
    select
        *,
        rank() over (order by total_revenue desc) as revenue_rank,
        rank() over (order by total_quantity_sold desc) as volume_rank,
        round(
            total_revenue::float
            / nullif(sum(total_revenue) over (), 0) * 100, 2
        ) as pct_of_total_revenue
    from product_summary
)

select * from ranked
order by total_revenue desc