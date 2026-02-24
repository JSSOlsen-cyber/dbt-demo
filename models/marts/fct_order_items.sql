{{
    config(
        materialized='table',
        tags=['order_metrics']
    )
}}

with order_items as (
    select * from {{ ref('stg_ecommerce__order_items') }}
),

orders as (
    select * from {{ ref('stg_ecommerce__orders') }}
),

products as (
    select * from {{ ref('stg_ecommerce__products') }}
),

fct_order_items as (
    select
        order_items.order_item_id,
        order_items.order_id,
        orders.customer_id,
        order_items.product_id,
        products.category_id,
        orders.order_date,
        orders.status as order_status,

        order_items.quantity,
        order_items.unit_price,
        order_items.quantity * order_items.unit_price as line_total,

        order_items.created_at,
        current_localtimestamp() as dbt_updated_at
    from order_items
    left join orders
        on order_items.order_id = orders.order_id
    left join products
        on order_items.product_id = products.product_id
)

select * from fct_order_items
