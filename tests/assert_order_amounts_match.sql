-- Test for orders with significant discrepancies between calculated and recorded totals
-- This should return zero rows if test passes

with orders_with_discrepancies as (
    select
        order_id,
        customer_id,
        order_date,
        calculated_total,
        recorded_total,
        abs(calculated_total - recorded_total) as discrepancy_amount,
        (abs(calculated_total - recorded_total) / nullif(recorded_total, 0)) * 100 as discrepancy_pct
    from {{ ref('int_orders__enriched') }}
    where has_amount_discrepancy = true
      and status in ('confirmed', 'shipped', 'delivered')  -- Only check finalized orders
      and abs(calculated_total - recorded_total) > 1.00  -- More than $1 difference
)

select
    *,
    'Order has significant amount discrepancy (>$1)' as failure_reason
from orders_with_discrepancies
where discrepancy_pct > 5  -- More than 5% difference

-- This test will fail if any rows are returned
-- Use severity: warn in production, error in dev
