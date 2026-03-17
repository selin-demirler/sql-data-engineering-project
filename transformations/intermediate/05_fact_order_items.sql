truncate table warehouse.fact_order_items;

insert into warehouse.fact_order_items (
    order_item_id,
    order_id,
    product_sk,
    product_id,
    quantity,
    unit_price,
    discount_amount,
    line_amount
)
select
    oi.order_item_id,
    oi.order_id,
    dp.product_sk,
    oi.product_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_amount,
    oi.line_amount
from staging.stg_order_items_latest oi
left join warehouse.dim_product dp
  on oi.product_id = dp.product_id;
