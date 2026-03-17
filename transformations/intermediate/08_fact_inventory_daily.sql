truncate table warehouse.fact_inventory_daily;

insert into warehouse.fact_inventory_daily (
    snapshot_date,
    product_sk,
    product_id,
    warehouse_id,
    available_qty,
    reserved_qty,
    stock_status
)
select
    i.snapshot_date,
    dp.product_sk,
    i.product_id,
    i.warehouse_id,
    i.available_qty,
    i.reserved_qty,
    case when i.available_qty <= 0 then 'STOCKOUT' else 'IN_STOCK' end as stock_status
from staging.stg_inventory_daily i
left join warehouse.dim_product dp
  on i.product_id = dp.product_id;
