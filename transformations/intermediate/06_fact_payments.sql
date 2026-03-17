truncate table warehouse.fact_payments;

insert into warehouse.fact_payments (
    payment_id,
    order_id,
    payment_ts,
    payment_method_standardized,
    payment_status_standardized,
    amount,
    gateway_reference
)
select
    payment_id,
    order_id,
    payment_ts,
    payment_method_standardized,
    payment_status_standardized,
    amount,
    gateway_reference
from staging.stg_payments_latest;
