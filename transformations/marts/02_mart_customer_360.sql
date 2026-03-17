truncate table mart.mart_customer_360;

insert into mart.mart_customer_360 (
    master_customer_id,
    customer_id_raw,
    full_name,
    email_normalized,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    signup_date,
    first_order_date,
    last_order_date,
    recency_days,
    total_orders,
    lifetime_revenue,
    avg_order_value,
    total_paid_amount,
    total_return_amount,
    preferred_payment_method,
    preferred_device,
    preferred_traffic_source,
    first_session_date,
    last_session_date,
    suspicious_order_count,
    recency_score,
    frequency_score,
    monetary_score,
    rfm_code,
    rfm_segment
)
with order_base as (
    select
        master_customer_id,
        customer_id_raw,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        count(distinct order_id) as total_orders,
        sum(total_amount) as lifetime_revenue,
        avg(total_amount) as avg_order_value
    from warehouse.fact_orders
    where master_customer_id is not null
    group by master_customer_id, customer_id_raw
), payment_counts as (
    select
        fo.master_customer_id,
        fp.payment_method_standardized,
        count(*) as cnt,
        row_number() over (partition by fo.master_customer_id order by count(*) desc, fp.payment_method_standardized) as rn
    from warehouse.fact_orders fo
    join warehouse.fact_payments fp
      on fo.order_id = fp.order_id
    group by fo.master_customer_id, fp.payment_method_standardized
), payment_pref as (
    select
        master_customer_id,
        payment_method_standardized as preferred_payment_method
    from payment_counts
    where rn = 1
), session_device_counts as (
    select
        master_customer_id,
        device_type_standardized,
        count(*) as cnt,
        row_number() over (partition by master_customer_id order by count(*) desc, device_type_standardized) as rn
    from warehouse.fact_web_sessions
    where master_customer_id is not null
    group by master_customer_id, device_type_standardized
), session_traffic_counts as (
    select
        master_customer_id,
        traffic_source_standardized,
        count(*) as cnt,
        row_number() over (partition by master_customer_id order by count(*) desc, traffic_source_standardized) as rn
    from warehouse.fact_web_sessions
    where master_customer_id is not null
    group by master_customer_id, traffic_source_standardized
), session_dates as (
    select
        master_customer_id,
        min(session_date) as first_session_date,
        max(session_date) as last_session_date
    from warehouse.fact_web_sessions
    where master_customer_id is not null
    group by master_customer_id
), return_base as (
    select
        fo.master_customer_id,
        sum(fr.return_amount) as total_return_amount
    from warehouse.fact_returns fr
    join warehouse.fact_orders fo
      on fr.order_id = fo.order_id
    group by fo.master_customer_id
), paid_base as (
    select
        fo.master_customer_id,
        sum(case when fp.payment_status_standardized = 'PAID' then fp.amount else 0 end) as total_paid_amount
    from warehouse.fact_orders fo
    left join warehouse.fact_payments fp
      on fo.order_id = fp.order_id
    group by fo.master_customer_id
), suspicious_orders as (
    select
        master_customer_id,
        sum(case when abs(z_score_vs_customer) >= 2.5 then 1 else 0 end) as suspicious_order_count
    from mart.mart_fraud_signals
    group by master_customer_id
), rfm_base as (
    select
        master_customer_id,
        current_date - max(order_date) as recency_days,
        count(distinct order_id) as frequency,
        sum(total_amount) as monetary
    from warehouse.fact_orders
    where master_customer_id is not null
    group by master_customer_id
), rfm_scores as (
    select
        *,
        6 - ntile(5) over (order by recency_days) as recency_score,
        ntile(5) over (order by frequency) as frequency_score,
        ntile(5) over (order by monetary) as monetary_score
    from rfm_base
)
select
    dc.master_customer_id,
    dc.customer_id_raw,
    dc.full_name,
    dc.email_normalized,
    dc.city_standardized,
    dc.country_standardized,
    dc.loyalty_status_standardized,
    dc.signup_date,
    ob.first_order_date,
    ob.last_order_date,
    (current_date - ob.last_order_date) as recency_days,
    ob.total_orders,
    round(ob.lifetime_revenue, 2),
    round(ob.avg_order_value, 2),
    round(coalesce(pb.total_paid_amount, 0), 2),
    round(coalesce(rb.total_return_amount, 0), 2),
    pp.preferred_payment_method,
    sdc.device_type_standardized as preferred_device,
    stc.traffic_source_standardized as preferred_traffic_source,
    sd.first_session_date,
    sd.last_session_date,
    coalesce(so.suspicious_order_count, 0) as suspicious_order_count,
    rs.recency_score,
    rs.frequency_score,
    rs.monetary_score,
    concat(rs.recency_score, rs.frequency_score, rs.monetary_score) as rfm_code,
    case
        when rs.recency_score >= 4 and rs.frequency_score >= 4 and rs.monetary_score >= 4 then 'Champions'
        when rs.recency_score >= 3 and rs.frequency_score >= 3 then 'Loyal'
        when rs.recency_score <= 2 and rs.frequency_score >= 3 then 'At Risk'
        else 'Others'
    end as rfm_segment
from warehouse.dim_customer dc
join order_base ob
  on dc.master_customer_id = ob.master_customer_id
 and dc.is_current = true
left join payment_pref pp on dc.master_customer_id = pp.master_customer_id
left join session_device_counts sdc on dc.master_customer_id = sdc.master_customer_id and sdc.rn = 1
left join session_traffic_counts stc on dc.master_customer_id = stc.master_customer_id and stc.rn = 1
left join session_dates sd on dc.master_customer_id = sd.master_customer_id
left join return_base rb on dc.master_customer_id = rb.master_customer_id
left join paid_base pb on dc.master_customer_id = pb.master_customer_id
left join suspicious_orders so on dc.master_customer_id = so.master_customer_id
left join rfm_scores rs on dc.master_customer_id = rs.master_customer_id;
