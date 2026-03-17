truncate table staging.stg_order_items_latest;

insert into staging.stg_order_items_latest (
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount,
    line_amount,
    updated_at,
    ingestion_ts
)
with ranked as (
    select
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_amount,
        updated_at,
        ingestion_ts,
        row_number() over (
            partition by order_item_id
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_order_items
)
select
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    coalesce(discount_amount, 0) as discount_amount,
    round((quantity * unit_price - coalesce(discount_amount,0))::numeric, 2) as line_amount,
    updated_at,
    ingestion_ts
from ranked
where rn = 1;
