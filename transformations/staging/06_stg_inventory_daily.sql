truncate table staging.stg_inventory_daily;

insert into staging.stg_inventory_daily (
    snapshot_date,
    product_id,
    warehouse_id,
    available_qty,
    reserved_qty
)
select
    snapshot_ts::date as snapshot_date,
    product_id,
    warehouse_id,
    sum(available_qty) as available_qty,
    sum(reserved_qty) as reserved_qty
from raw.raw_inventory_snapshots
group by 1,2,3;
