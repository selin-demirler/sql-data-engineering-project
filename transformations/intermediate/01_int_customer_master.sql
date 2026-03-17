truncate table warehouse.int_customer_master restart identity;

insert into warehouse.int_customer_master (
    customer_id_raw,
    email_normalized,
    phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    source_system,
    customer_master_hash
)
select
    customer_id_raw,
    email_normalized,
    phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    source_system,
    md5(concat_ws('|', customer_id_raw, coalesce(email_normalized,''), coalesce(phone_normalized,''), coalesce(city_standardized,''), coalesce(country_standardized,''), coalesce(loyalty_status_standardized,''), coalesce(full_name,''))) as customer_master_hash
from staging.stg_customers_latest;
