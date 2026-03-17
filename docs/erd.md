# ERD Summary

## Main joins

- `staging.stg_orders_latest.customer_id_raw` -> `warehouse.int_customer_master.customer_id_raw`
- `warehouse.int_customer_master.master_customer_id` -> `warehouse.dim_customer.master_customer_id`
- `warehouse.fact_orders.order_id` -> `warehouse.fact_order_items.order_id`
- `warehouse.fact_orders.order_id` -> `warehouse.fact_payments.order_id`
- `warehouse.dim_product.product_id` -> `warehouse.fact_order_items.product_id`
- `warehouse.dim_product.product_id` -> `warehouse.fact_inventory_daily.product_id`
- `warehouse.dim_product.product_id` -> `warehouse.fact_returns.product_id`

## Grain definitions

- `fact_orders`: one row per order
- `fact_order_items`: one row per order item
- `fact_payments`: one row per payment attempt
- `fact_web_sessions`: one row per derived user session
- `fact_inventory_daily`: one row per product, warehouse, and day
- `fact_returns`: one row per return transaction
