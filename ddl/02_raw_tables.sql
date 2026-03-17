drop table if exists raw.raw_returns;
drop table if exists raw.raw_delivery_events;
drop table if exists raw.raw_inventory_snapshots;
drop table if exists raw.raw_web_events;
drop table if exists raw.raw_payments;
drop table if exists raw.raw_order_items;
drop table if exists raw.raw_orders;
drop table if exists raw.raw_products;
drop table if exists raw.raw_customers;

create table raw.raw_customers (
    raw_customer_pk bigserial primary key,
    customer_id_raw text not null,
    email text,
    phone text,
    full_name text,
    signup_date date,
    city text,
    country text,
    loyalty_status text,
    source_system text,
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_products (
    raw_product_pk bigserial primary key,
    product_id text not null,
    product_name text not null,
    category text not null,
    brand text,
    unit_cost numeric(12,2),
    list_price numeric(12,2),
    active_flag boolean default true,
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_orders (
    raw_order_pk bigserial primary key,
    order_id text not null,
    customer_id_raw text,
    order_ts timestamp not null,
    order_status text,
    shipping_city text,
    shipping_country text,
    coupon_code text,
    currency text,
    total_amount numeric(12,2),
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_order_items (
    raw_order_item_pk bigserial primary key,
    order_item_id text not null,
    order_id text not null,
    product_id text not null,
    quantity integer not null,
    unit_price numeric(12,2) not null,
    discount_amount numeric(12,2) default 0,
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_payments (
    raw_payment_pk bigserial primary key,
    payment_id text not null,
    order_id text not null,
    payment_ts timestamp not null,
    payment_method text,
    payment_status text,
    amount numeric(12,2) not null,
    gateway_reference text,
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_web_events (
    raw_event_pk bigserial primary key,
    event_id text not null,
    customer_id_raw text,
    session_hint text,
    event_ts timestamp not null,
    event_type text,
    page_url text,
    device_type text,
    traffic_source text,
    ip_address inet,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_inventory_snapshots (
    raw_inventory_pk bigserial primary key,
    snapshot_ts timestamp not null,
    product_id text not null,
    available_qty integer not null,
    reserved_qty integer not null,
    warehouse_id text not null,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_delivery_events (
    raw_delivery_pk bigserial primary key,
    delivery_event_id text not null,
    order_id text not null,
    event_ts timestamp not null,
    delivery_status text,
    courier_name text,
    location_text text,
    ingestion_ts timestamp not null default now()
);

create table raw.raw_returns (
    raw_return_pk bigserial primary key,
    return_id text not null,
    order_id text not null,
    product_id text not null,
    return_ts timestamp not null,
    return_reason text,
    return_amount numeric(12,2) not null,
    updated_at timestamp not null,
    ingestion_ts timestamp not null default now()
);

create index if not exists idx_raw_orders_order_id on raw.raw_orders(order_id);
create index if not exists idx_raw_orders_updated_at on raw.raw_orders(updated_at);
create index if not exists idx_raw_customers_customer_id_raw on raw.raw_customers(customer_id_raw);
create index if not exists idx_raw_payments_order_id on raw.raw_payments(order_id);
create index if not exists idx_raw_web_events_customer_ts on raw.raw_web_events(customer_id_raw, event_ts);
create index if not exists idx_raw_inventory_product_ts on raw.raw_inventory_snapshots(product_id, snapshot_ts);
