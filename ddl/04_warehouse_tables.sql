drop table if exists mart.mart_inventory_stockouts;
drop table if exists mart.mart_fraud_signals;
drop table if exists mart.mart_customer_cohorts;
drop table if exists mart.mart_product_performance;
drop table if exists mart.mart_customer_360;
drop table if exists mart.mart_revenue_daily;

drop table if exists warehouse.fact_returns;
drop table if exists warehouse.fact_inventory_daily;
drop table if exists warehouse.fact_web_sessions;
drop table if exists warehouse.fact_payments;
drop table if exists warehouse.fact_order_items;
drop table if exists warehouse.fact_orders;
drop table if exists warehouse.dim_product;
drop table if exists warehouse.dim_customer;
drop table if exists warehouse.int_customer_master;

create table warehouse.int_customer_master (
    master_customer_id bigserial primary key,
    customer_id_raw text unique,
    email_normalized text,
    phone_normalized text,
    full_name text,
    signup_date date,
    city_standardized text,
    country_standardized text,
    loyalty_status_standardized text,
    source_system text,
    customer_master_hash text,
    created_at timestamp default now()
);

create table warehouse.dim_customer (
    customer_sk bigserial primary key,
    master_customer_id bigint not null,
    customer_id_raw text not null,
    email_normalized text,
    phone_normalized text,
    full_name text,
    signup_date date,
    city_standardized text,
    country_standardized text,
    loyalty_status_standardized text,
    customer_master_hash text,
    effective_from timestamp not null,
    effective_to timestamp not null,
    is_current boolean not null,
    created_at timestamp default now()
);

create table warehouse.dim_product (
    product_sk bigserial primary key,
    product_id text unique not null,
    product_name text not null,
    category text not null,
    brand text,
    unit_cost numeric(12,2),
    list_price numeric(12,2),
    active_flag boolean,
    updated_at timestamp
);

create table warehouse.fact_orders (
    order_id text primary key,
    customer_sk bigint,
    master_customer_id bigint,
    customer_id_raw text,
    order_ts timestamp,
    order_date date,
    order_status_standardized text,
    shipping_city_standardized text,
    shipping_country_standardized text,
    coupon_code text,
    currency text,
    total_amount numeric(12,2),
    created_at timestamp default now()
);

create table warehouse.fact_order_items (
    order_item_id text primary key,
    order_id text not null,
    product_sk bigint,
    product_id text,
    quantity integer,
    unit_price numeric(12,2),
    discount_amount numeric(12,2),
    line_amount numeric(12,2),
    created_at timestamp default now()
);

create table warehouse.fact_payments (
    payment_id text primary key,
    order_id text not null,
    payment_ts timestamp,
    payment_method_standardized text,
    payment_status_standardized text,
    amount numeric(12,2),
    gateway_reference text,
    created_at timestamp default now()
);

create table warehouse.fact_web_sessions (
    session_id text primary key,
    customer_id_raw text,
    master_customer_id bigint,
    session_start_ts timestamp,
    session_end_ts timestamp,
    session_duration_minutes numeric(12,2),
    event_count integer,
    page_view_count integer,
    purchase_event_count integer,
    device_type_standardized text,
    traffic_source_standardized text,
    landing_page text,
    exit_page text,
    session_date date,
    created_at timestamp default now()
);

create table warehouse.fact_inventory_daily (
    snapshot_date date,
    product_sk bigint,
    product_id text,
    warehouse_id text,
    available_qty integer,
    reserved_qty integer,
    stock_status text,
    primary key (snapshot_date, product_id, warehouse_id)
);

create table warehouse.fact_returns (
    return_id text primary key,
    order_id text,
    product_sk bigint,
    product_id text,
    return_ts timestamp,
    return_reason text,
    return_amount numeric(12,2),
    created_at timestamp default now()
);

create table mart.mart_revenue_daily (
    order_date date primary key,
    orders_count integer,
    customers_count integer,
    gross_revenue numeric(12,2),
    completed_revenue numeric(12,2),
    paid_amount numeric(12,2),
    revenue_7d_rolling numeric(14,2),
    revenue_30d_avg numeric(14,2)
);

create table mart.mart_customer_360 (
    master_customer_id bigint primary key,
    customer_id_raw text,
    full_name text,
    email_normalized text,
    city_standardized text,
    country_standardized text,
    loyalty_status_standardized text,
    signup_date date,
    first_order_date date,
    last_order_date date,
    recency_days integer,
    total_orders integer,
    lifetime_revenue numeric(14,2),
    avg_order_value numeric(14,2),
    total_paid_amount numeric(14,2),
    total_return_amount numeric(14,2),
    preferred_payment_method text,
    preferred_device text,
    preferred_traffic_source text,
    first_session_date date,
    last_session_date date,
    suspicious_order_count integer,
    recency_score integer,
    frequency_score integer,
    monetary_score integer,
    rfm_code text,
    rfm_segment text
);

create table mart.mart_product_performance (
    product_id text primary key,
    product_name text,
    category text,
    brand text,
    units_sold integer,
    revenue numeric(14,2),
    avg_discount numeric(14,2),
    distinct_order_count integer,
    return_amount numeric(14,2),
    return_rate numeric(14,4),
    rank_by_revenue integer,
    revenue_7d_rolling_avg numeric(14,2)
);

create table mart.mart_customer_cohorts (
    cohort_month date,
    month_number integer,
    active_customers integer,
    primary key (cohort_month, month_number)
);

create table mart.mart_fraud_signals (
    order_id text primary key,
    master_customer_id bigint,
    customer_id_raw text,
    order_amount numeric(12,2),
    customer_avg_order_amount numeric(12,2),
    customer_stddev_order_amount numeric(12,2),
    z_score_vs_customer numeric(12,4),
    multiple_payment_attempts_flag integer,
    multiple_ip_addresses_flag integer,
    high_return_customer_flag integer,
    final_risk_score integer
);

create table mart.mart_inventory_stockouts (
    product_id text,
    product_name text,
    category text,
    warehouse_id text,
    stockout_start date,
    stockout_end date,
    stockout_days integer,
    primary key (product_id, warehouse_id, stockout_start)
);

create index if not exists idx_dim_customer_master_current on warehouse.dim_customer(master_customer_id, is_current);
create index if not exists idx_fact_orders_order_date on warehouse.fact_orders(order_date);
create index if not exists idx_fact_orders_master_customer_id on warehouse.fact_orders(master_customer_id);
create index if not exists idx_fact_sessions_master_customer_id on warehouse.fact_web_sessions(master_customer_id);
