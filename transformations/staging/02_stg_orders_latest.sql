truncate table staging.stg_orders_latest;

insert into staging.stg_orders_latest (
    order_id,
    customer_id_raw,
    order_ts,
    order_date,
    order_status_standardized,
    shipping_city_standardized,
    shipping_country_standardized,
    coupon_code,
    currency,
    total_amount,
    updated_at,
    ingestion_ts
)
with ranked as (
    select
        order_id,
        customer_id_raw,
        order_ts,
        order_status,
        shipping_city,
        shipping_country,
        coupon_code,
        upper(trim(currency)) as currency,
        total_amount,
        updated_at,
        ingestion_ts,
        row_number() over (
            partition by order_id
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_orders
)
select
    order_id,
    customer_id_raw,
    order_ts,
    order_ts::date as order_date,
    case
        when lower(trim(order_status)) in ('completed', 'complete', 'delivered') then 'COMPLETED'
        when lower(trim(order_status)) in ('cancelled', 'canceled') then 'CANCELLED'
        when lower(trim(order_status)) in ('pending', 'awaiting_payment') then 'PENDING'
        when lower(trim(order_status)) in ('processing') then 'PROCESSING'
        else 'OTHER'
    end as order_status_standardized,
    initcap(trim(shipping_city)) as shipping_city_standardized,
    case
        when lower(trim(shipping_country)) in ('turkiye', 'türkiye', 'turkey') then 'Türkiye'
        else initcap(trim(shipping_country))
    end as shipping_country_standardized,
    nullif(trim(coupon_code), '') as coupon_code,
    currency,
    total_amount,
    updated_at,
    ingestion_ts
from ranked
where rn = 1;
