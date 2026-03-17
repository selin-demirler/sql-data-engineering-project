truncate table warehouse.fact_returns;

insert into warehouse.fact_returns (
    return_id,
    order_id,
    product_sk,
    product_id,
    return_ts,
    return_reason,
    return_amount
)
with ranked as (
    select
        return_id,
        order_id,
        product_id,
        return_ts,
        return_reason,
        return_amount,
        row_number() over (
            partition by return_id
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_returns
)
select
    r.return_id,
    r.order_id,
    dp.product_sk,
    r.product_id,
    r.return_ts,
    r.return_reason,
    r.return_amount
from ranked r
left join warehouse.dim_product dp
  on r.product_id = dp.product_id
where r.rn = 1;
