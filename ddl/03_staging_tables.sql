drop table if exists staging.stg_inventory_daily;
drop table if exists staging.stg_web_events_clean;
drop table if exists staging.stg_payments_latest;
drop table if exists staging.stg_order_items_latest;
drop table if exists staging.stg_orders_latest;
drop table if exists staging.stg_customers_latest;

create table staging.stg_customers_latest (
    customer_id_raw text primary key,
    email_normalized text,
    phone_normalized text,
    full_name text,
    signup_date date,
    city_standardized text,
    country_standardized text,
    loyalty_status_standardized text,
    source_system text,
    updated_at timestamp,
    ingestion_ts timestamp,
    customer_record_hash text
);

create table staging.stg_orders_latest (
    order_id text primary key,
    customer_id_raw text,
    order_ts timestamp,
    order_date date,
    order_status_standardized text,
    shipping_city_standardized text,
    shipping_country_standardized text,
    coupon_code text,
    currency text,
    total_amount numeric(12,2),
    updated_at timestamp,
    ingestion_ts timestamp
);

create table staging.stg_order_items_latest (
    order_item_id text primary key,
    order_id text,
    product_id text,
    quantity integer,
    unit_price numeric(12,2),
    discount_amount numeric(12,2),
    line_amount numeric(12,2),
    updated_at timestamp,
    ingestion_ts timestamp
);

create table staging.stg_payments_latest (
    payment_id text primary key,
    order_id text,
    payment_ts timestamp,
    payment_method_standardized text,
    payment_status_standardized text,
    amount numeric(12,2),
    gateway_reference text,
    updated_at timestamp,
    ingestion_ts timestamp
);

create table staging.stg_web_events_clean (
    event_id text primary key,
    customer_id_raw text,
    event_ts timestamp,
    event_date date,
    event_type_standardized text,
    page_url text,
    page_category text,
    device_type_standardized text,
    traffic_source_standardized text,
    ip_address inet
);

create table staging.stg_inventory_daily (
    snapshot_date date,
    product_id text,
    warehouse_id text,
    available_qty integer,
    reserved_qty integer,
    primary key (snapshot_date, product_id, warehouse_id)
);
