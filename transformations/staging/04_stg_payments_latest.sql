truncate table staging.stg_payments_latest;

insert into staging.stg_payments_latest (
    payment_id,
    order_id,
    payment_ts,
    payment_method_standardized,
    payment_status_standardized,
    amount,
    gateway_reference,
    updated_at,
    ingestion_ts
)
with ranked as (
    select
        payment_id,
        order_id,
        payment_ts,
        payment_method,
        payment_status,
        amount,
        gateway_reference,
        updated_at,
        ingestion_ts,
        row_number() over (
            partition by payment_id
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_payments
)
select
    payment_id,
    order_id,
    payment_ts,
    case
        when lower(trim(payment_method)) in ('credit_card', 'card') then 'CARD'
        when lower(trim(payment_method)) = 'wallet' then 'WALLET'
        when lower(trim(payment_method)) = 'bank_transfer' then 'BANK_TRANSFER'
        when lower(trim(payment_method)) = 'cod' then 'COD'
        else 'OTHER'
    end as payment_method_standardized,
    case
        when lower(trim(payment_status)) in ('paid', 'success') then 'PAID'
        when lower(trim(payment_status)) = 'failed' then 'FAILED'
        when lower(trim(payment_status)) = 'pending' then 'PENDING'
        when lower(trim(payment_status)) = 'refunded' then 'REFUNDED'
        else 'OTHER'
    end as payment_status_standardized,
    amount,
    gateway_reference,
    updated_at,
    ingestion_ts
from ranked
where rn = 1;
