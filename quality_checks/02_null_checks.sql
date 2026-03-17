-- Expected: zero rows returned.

select 'fact_orders_null_master_customer_id' as check_name, count(*) as row_count
from warehouse.fact_orders
where master_customer_id is null
having count(*) > 0;

select 'fact_orders_null_order_date' as check_name, count(*) as row_count
from warehouse.fact_orders
where order_date is null
having count(*) > 0;

select 'fact_order_items_null_product_id' as check_name, count(*) as row_count
from warehouse.fact_order_items
where product_id is null
having count(*) > 0;

select 'fact_web_sessions_negative_duration' as check_name, count(*) as row_count
from warehouse.fact_web_sessions
where session_duration_minutes < 0
having count(*) > 0;
