truncate table warehouse.fact_web_sessions;

insert into warehouse.fact_web_sessions (
    session_id,
    customer_id_raw,
    master_customer_id,
    session_start_ts,
    session_end_ts,
    session_duration_minutes,
    event_count,
    page_view_count,
    purchase_event_count,
    device_type_standardized,
    traffic_source_standardized,
    landing_page,
    exit_page,
    session_date
)
with ordered_events as (
    select
        e.customer_id_raw,
        e.event_id,
        e.event_ts,
        e.event_type_standardized,
        e.page_url,
        e.device_type_standardized,
        e.traffic_source_standardized,
        lag(e.event_ts) over (
            partition by e.customer_id_raw
            order by e.event_ts, e.event_id
        ) as prev_event_ts
    from staging.stg_web_events_clean e
    where e.customer_id_raw is not null
), session_flags as (
    select
        *,
        case
            when prev_event_ts is null then 1
            when event_ts - prev_event_ts > interval '30 minutes' then 1
            else 0
        end as new_session_flag
    from ordered_events
), numbered as (
    select
        *,
        sum(new_session_flag) over (
            partition by customer_id_raw
            order by event_ts, event_id
            rows between unbounded preceding and current row
        ) as session_number
    from session_flags
), session_agg as (
    select
        customer_id_raw,
        session_number,
        min(event_ts) as session_start_ts,
        max(event_ts) as session_end_ts,
        count(*) as event_count,
        sum(case when event_type_standardized in ('PAGE_VIEW', 'PRODUCT_VIEW') then 1 else 0 end) as page_view_count,
        sum(case when event_type_standardized = 'PURCHASE' then 1 else 0 end) as purchase_event_count,
        (array_agg(device_type_standardized order by event_ts, event_id))[1] as device_type_standardized,
        (array_agg(traffic_source_standardized order by event_ts, event_id))[1] as traffic_source_standardized,
        (array_agg(page_url order by event_ts, event_id))[1] as landing_page,
        (array_agg(page_url order by event_ts desc, event_id desc))[1] as exit_page
    from numbered
    group by customer_id_raw, session_number
)
select
    md5(customer_id_raw || '|' || session_number::text || '|' || session_start_ts::text) as session_id,
    s.customer_id_raw,
    cm.master_customer_id,
    s.session_start_ts,
    s.session_end_ts,
    round(extract(epoch from (s.session_end_ts - s.session_start_ts)) / 60.0::numeric, 2) as session_duration_minutes,
    s.event_count,
    s.page_view_count,
    s.purchase_event_count,
    s.device_type_standardized,
    s.traffic_source_standardized,
    s.landing_page,
    s.exit_page,
    s.session_start_ts::date as session_date
from session_agg s
left join warehouse.int_customer_master cm
  on s.customer_id_raw = cm.customer_id_raw;
