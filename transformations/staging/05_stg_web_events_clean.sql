truncate table staging.stg_web_events_clean;

insert into staging.stg_web_events_clean (
    event_id,
    customer_id_raw,
    event_ts,
    event_date,
    event_type_standardized,
    page_url,
    page_category,
    device_type_standardized,
    traffic_source_standardized,
    ip_address
)
with ranked as (
    select
        event_id,
        customer_id_raw,
        event_ts,
        event_type,
        page_url,
        device_type,
        traffic_source,
        ip_address,
        row_number() over (
            partition by event_id
            order by ingestion_ts desc
        ) as rn
    from raw.raw_web_events
)
select
    event_id,
    customer_id_raw,
    event_ts,
    event_ts::date as event_date,
    upper(trim(event_type)) as event_type_standardized,
    page_url,
    case
        when page_url = '/' then 'HOME'
        when page_url like '/category/%' then 'CATEGORY'
        when page_url like '/product/%' then 'PRODUCT'
        when page_url = '/cart' then 'CART'
        when page_url = '/checkout' then 'CHECKOUT'
        else 'OTHER'
    end as page_category,
    upper(trim(device_type)) as device_type_standardized,
    upper(trim(traffic_source)) as traffic_source_standardized,
    ip_address
from ranked
where rn = 1;
