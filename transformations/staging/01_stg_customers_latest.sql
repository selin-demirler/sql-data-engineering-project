truncate table staging.stg_customers_latest;

insert into staging.stg_customers_latest (
    customer_id_raw,
    email_normalized,
    phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    source_system,
    updated_at,
    ingestion_ts,
    customer_record_hash
)
with ranked as (
    select
        customer_id_raw,
        lower(trim(email)) as email_normalized,
        regexp_replace(coalesce(phone, ''), '[^0-9]', '', 'g') as phone_normalized,
        initcap(trim(full_name)) as full_name,
        signup_date,
        initcap(trim(city)) as city_standardized,
        case
            when lower(trim(country)) in ('turkiye', 'türkiye', 'turkey') then 'Türkiye'
            else initcap(trim(country))
        end as country_standardized,
        upper(trim(loyalty_status)) as loyalty_status_standardized,
        lower(trim(source_system)) as source_system,
        updated_at,
        ingestion_ts,
        row_number() over (
            partition by customer_id_raw
            order by updated_at desc, ingestion_ts desc
        ) as rn
    from raw.raw_customers
)
select
    customer_id_raw,
    nullif(email_normalized, '') as email_normalized,
    nullif(phone_normalized, '') as phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    source_system,
    updated_at,
    ingestion_ts,
    md5(concat_ws('|', customer_id_raw, coalesce(email_normalized,''), coalesce(phone_normalized,''), coalesce(city_standardized,''), coalesce(country_standardized,''), coalesce(loyalty_status_standardized,''), coalesce(full_name,''))) as customer_record_hash
from ranked
where rn = 1;
