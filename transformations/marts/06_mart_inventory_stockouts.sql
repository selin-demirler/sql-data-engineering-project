truncate table mart.mart_inventory_stockouts;

insert into mart.mart_inventory_stockouts (
    product_id,
    product_name,
    category,
    warehouse_id,
    stockout_start,
    stockout_end,
    stockout_days
)
with stock_flags as (
    select
        fid.snapshot_date,
        fid.product_id,
        dp.product_name,
        dp.category,
        fid.warehouse_id,
        case when fid.available_qty <= 0 then 1 else 0 end as is_stockout
    from warehouse.fact_inventory_daily fid
    left join warehouse.dim_product dp
      on fid.product_id = dp.product_id
), islands as (
    select
        *,
        snapshot_date - (row_number() over (
            partition by product_id, warehouse_id, is_stockout
            order by snapshot_date
        ))::int as grp
    from stock_flags
    where is_stockout = 1
)
select
    product_id,
    max(product_name) as product_name,
    max(category) as category,
    warehouse_id,
    min(snapshot_date) as stockout_start,
    max(snapshot_date) as stockout_end,
    count(*) as stockout_days
from islands
group by product_id, warehouse_id, grp;
