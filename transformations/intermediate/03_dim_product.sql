truncate table warehouse.dim_product restart identity;

insert into warehouse.dim_product (
    product_id,
    product_name,
    category,
    brand,
    unit_cost,
    list_price,
    active_flag,
    updated_at
)
with ranked as (
    select
        product_id,
        product_name,
        category,
        brand,
        unit_cost,
        list_price,
        active_flag,
        updated_at,
        row_number() over (
            partition by product_id
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_products
)
select
    product_id,
    product_name,
    category,
    brand,
    unit_cost,
    list_price,
    active_flag,
    updated_at
from ranked
where rn = 1;
