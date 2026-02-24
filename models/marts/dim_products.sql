{{
    config(
        materialized='table',
        tags=['dimensions']
    )
}}

with products as (
    select * from {{ ref('stg_ecommerce__products') }}
),

categories as (
    select * from {{ ref('stg_ecommerce__product_categories') }}
),

product_performance as (
    select * from {{ ref('fct_product_performance') }}
),

dim_products as (
    select
        products.product_id,
        products.product_name,
        products.category_id,
        categories.category_name,
        products.unit_price as current_unit_price,
        products.is_active,

        -- Performance metrics
        coalesce(product_performance.total_quantity_sold, 0) as total_quantity_sold,
        coalesce(product_performance.total_revenue, 0) as total_revenue,
        coalesce(product_performance.orders_with_product, 0) as total_orders,
        product_performance.first_order_date,
        product_performance.last_order_date,

        -- Calculated measures
        case
            when coalesce(product_performance.orders_with_product, 0) = 0 then 'Never Sold'
            when product_performance.last_order_date >= current_date() - interval '90 days' then 'Active'
            when product_performance.last_order_date >= current_date() - interval '180 days' then 'Slow Moving'
            else 'Dormant'
        end as sales_velocity,

        round(
            coalesce(product_performance.total_revenue, 0)::float
            / nullif(coalesce(product_performance.total_quantity_sold, 0), 0), 2
        ) as avg_revenue_per_unit,

        date_diff(
            'day',
            product_performance.last_order_date,
            current_date()
        ) as days_since_last_sale,

        products.created_at,
        current_localtimestamp() as dbt_updated_at
    from products
    left join categories
        on products.category_id = categories.category_id
    left join product_performance
        on products.product_id = product_performance.product_id
)

select * from dim_products
