truncate table warehouse.fact_orders;

insert into warehouse.fact_orders (
    order_id,
    customer_sk,
    master_customer_id,
    customer_id_raw,
    order_ts,
    order_date,
    order_status_standardized,
    shipping_city_standardized,
    shipping_country_standardized,
    coupon_code,
    currency,
    total_amount
)
select
    o.order_id,
    dc.customer_sk,
    cm.master_customer_id,
    o.customer_id_raw,
    o.order_ts,
    o.order_date,
    o.order_status_standardized,
    o.shipping_city_standardized,
    o.shipping_country_standardized,
    o.coupon_code,
    o.currency,
    o.total_amount
from staging.stg_orders_latest o
left join warehouse.int_customer_master cm
  on o.customer_id_raw = cm.customer_id_raw
left join warehouse.dim_customer dc
  on cm.master_customer_id = dc.master_customer_id
 and o.order_ts between dc.effective_from and dc.effective_to;
