-- Reconciliation and business rule checks.

select
    'order_item_to_order_total_variance' as check_name,
    fo.order_id,
    fo.total_amount as order_total,
    coalesce(sum(foi.line_amount), 0) as item_total,
    round(abs(fo.total_amount - coalesce(sum(foi.line_amount), 0)), 2) as variance
from warehouse.fact_orders fo
left join warehouse.fact_order_items foi
  on fo.order_id = foi.order_id
group by fo.order_id, fo.total_amount
having abs(fo.total_amount - coalesce(sum(foi.line_amount), 0)) > 100;

select
    'orders_in_future' as check_name,
    count(*) as row_count
from warehouse.fact_orders
where order_date > current_date;

select
    'scd_overlaps' as check_name,
    a.master_customer_id,
    a.customer_sk as customer_sk_a,
    b.customer_sk as customer_sk_b
from warehouse.dim_customer a
join warehouse.dim_customer b
  on a.master_customer_id = b.master_customer_id
 and a.customer_sk < b.customer_sk
 and a.effective_from <= b.effective_to
 and b.effective_from <= a.effective_to;
