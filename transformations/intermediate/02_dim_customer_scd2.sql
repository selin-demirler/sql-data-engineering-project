truncate table warehouse.dim_customer restart identity;

insert into warehouse.dim_customer (
    master_customer_id,
    customer_id_raw,
    email_normalized,
    phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    customer_master_hash,
    effective_from,
    effective_to,
    is_current
)
with customer_history as (
    select
        c.customer_id_raw,
        lower(trim(c.email)) as email_normalized,
        regexp_replace(coalesce(c.phone, ''), '[^0-9]', '', 'g') as phone_normalized,
        initcap(trim(c.full_name)) as full_name,
        c.signup_date,
        initcap(trim(c.city)) as city_standardized,
        case
            when lower(trim(c.country)) in ('turkiye', 'türkiye', 'turkey') then 'Türkiye'
            else initcap(trim(c.country))
        end as country_standardized,
        upper(trim(c.loyalty_status)) as loyalty_status_standardized,
        c.updated_at,
        md5(concat_ws('|', c.customer_id_raw, lower(trim(c.email)), regexp_replace(coalesce(c.phone, ''), '[^0-9]', '', 'g'), initcap(trim(c.city)), case when lower(trim(c.country)) in ('turkiye', 'türkiye', 'turkey') then 'Türkiye' else initcap(trim(c.country)) end, upper(trim(c.loyalty_status)), initcap(trim(c.full_name)))) as customer_master_hash
    from raw.raw_customers c
), change_flags as (
    select
        cm.master_customer_id,
        ch.*,
        case
            when lag(customer_master_hash) over (partition by ch.customer_id_raw order by ch.updated_at) is distinct from customer_master_hash then 1
            else 0
        end as is_change
    from customer_history ch
    join warehouse.int_customer_master cm
      on ch.customer_id_raw = cm.customer_id_raw
), version_groups as (
    select
        *,
        sum(is_change) over (
            partition by customer_id_raw
            order by updated_at
            rows between unbounded preceding and current row
        ) as version_num
    from change_flags
), collapsed as (
    select
        master_customer_id,
        customer_id_raw,
        max(email_normalized) as email_normalized,
        max(phone_normalized) as phone_normalized,
        max(full_name) as full_name,
        max(signup_date) as signup_date,
        max(city_standardized) as city_standardized,
        max(country_standardized) as country_standardized,
        max(loyalty_status_standardized) as loyalty_status_standardized,
        max(customer_master_hash) as customer_master_hash,
        min(updated_at) as effective_from
    from version_groups
    group by master_customer_id, customer_id_raw, version_num
), dated as (
    select
        *,
        lead(effective_from) over (partition by customer_id_raw order by effective_from) as next_effective_from
    from collapsed
)
select
    master_customer_id,
    customer_id_raw,
    email_normalized,
    phone_normalized,
    full_name,
    signup_date,
    city_standardized,
    country_standardized,
    loyalty_status_standardized,
    customer_master_hash,
    effective_from,
    coalesce(next_effective_from - interval '1 second', timestamp '9999-12-31 23:59:59') as effective_to,
    case when next_effective_from is null then true else false end as is_current
from dated;
