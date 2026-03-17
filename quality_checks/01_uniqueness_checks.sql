-- Expected: zero rows returned in each query.

select 'fact_orders_duplicate_order_id' as check_name, order_id, count(*)
from warehouse.fact_orders
group by order_id
having count(*) > 1;

select 'fact_order_items_duplicate_order_item_id' as check_name, order_item_id, count(*)
from warehouse.fact_order_items
group by order_item_id
having count(*) > 1;

select 'fact_payments_duplicate_payment_id' as check_name, payment_id, count(*)
from warehouse.fact_payments
group by payment_id
having count(*) > 1;

select 'dim_customer_multiple_current_rows' as check_name, master_customer_id, count(*)
from warehouse.dim_customer
where is_current = true
group by master_customer_id
having count(*) > 1;
