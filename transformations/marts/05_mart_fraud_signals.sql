truncate table mart.mart_fraud_signals;

insert into mart.mart_fraud_signals (
    order_id,
    master_customer_id,
    customer_id_raw,
    order_amount,
    customer_avg_order_amount,
    customer_stddev_order_amount,
    z_score_vs_customer,
    multiple_payment_attempts_flag,
    multiple_ip_addresses_flag,
    high_return_customer_flag,
    final_risk_score
)
with customer_order_stats as (
    select
        order_id,
        master_customer_id,
        customer_id_raw,
        total_amount as order_amount,
        avg(total_amount) over (partition by master_customer_id) as customer_avg_order_amount,
        stddev_pop(total_amount) over (partition by master_customer_id) as customer_stddev_order_amount
    from warehouse.fact_orders
), payment_attempts as (
    select
        order_id,
        case when count(*) > 1 then 1 else 0 end as multiple_payment_attempts_flag
    from warehouse.fact_payments
    group by order_id
), customer_ip_usage as (
    select
        customer_id_raw,
        case when count(distinct ip_address) > 3 then 1 else 0 end as multiple_ip_addresses_flag
    from staging.stg_web_events_clean
    where customer_id_raw is not null
    group by customer_id_raw
), return_ratio as (
    select
        fo.master_customer_id,
        case when count(fr.return_id)::numeric / nullif(count(distinct fo.order_id), 0) >= 0.20 then 1 else 0 end as high_return_customer_flag
    from warehouse.fact_orders fo
    left join warehouse.fact_returns fr
      on fo.order_id = fr.order_id
    group by fo.master_customer_id
)
select
    cos.order_id,
    cos.master_customer_id,
    cos.customer_id_raw,
    round(cos.order_amount, 2),
    round(cos.customer_avg_order_amount, 2),
    round(coalesce(cos.customer_stddev_order_amount, 0), 2),
    round(
        case
            when coalesce(cos.customer_stddev_order_amount, 0) = 0 then 0
            else (cos.order_amount - cos.customer_avg_order_amount) / cos.customer_stddev_order_amount
        end
    , 4) as z_score_vs_customer,
    coalesce(pa.multiple_payment_attempts_flag, 0),
    coalesce(ci.multiple_ip_addresses_flag, 0),
    coalesce(rr.high_return_customer_flag, 0),
    (
        case when abs(case when coalesce(cos.customer_stddev_order_amount, 0) = 0 then 0 else (cos.order_amount - cos.customer_avg_order_amount) / cos.customer_stddev_order_amount end) >= 2.5 then 50 else 0 end
      + coalesce(pa.multiple_payment_attempts_flag, 0) * 25
      + coalesce(ci.multiple_ip_addresses_flag, 0) * 15
      + coalesce(rr.high_return_customer_flag, 0) * 10
    ) as final_risk_score
from customer_order_stats cos
left join payment_attempts pa on cos.order_id = pa.order_id
left join customer_ip_usage ci on cos.customer_id_raw = ci.customer_id_raw
left join return_ratio rr on cos.master_customer_id = rr.master_customer_id;
