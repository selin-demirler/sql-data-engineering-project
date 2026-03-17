truncate table raw.raw_customers restart identity cascade;
truncate table raw.raw_products restart identity cascade;
truncate table raw.raw_orders restart identity cascade;
truncate table raw.raw_order_items restart identity cascade;
truncate table raw.raw_payments restart identity cascade;
truncate table raw.raw_web_events restart identity cascade;
truncate table raw.raw_inventory_snapshots restart identity cascade;
truncate table raw.raw_delivery_events restart identity cascade;
truncate table raw.raw_returns restart identity cascade;

-- Customers with duplicate and changed versions.
insert into raw.raw_customers (
    customer_id_raw, email, phone, full_name, signup_date, city, country, loyalty_status, source_system, updated_at, ingestion_ts
)
select
    'C' || lpad(gs::text, 5, '0') as customer_id_raw,
    case when gs % 25 = 0 then 'User' || gs || '@Example.Com ' else 'user' || gs || '@example.com' end as email,
    case when gs % 18 = 0 then null else '+90-555-' || lpad((1000 + gs)::text, 4, '0') end as phone,
    'Customer ' || gs as full_name,
    current_date - ((gs % 720) + 90),
    (array['Istanbul','Ankara','Izmir','Bursa','Antalya'])[1 + (gs % 5)],
    case when gs % 17 = 0 then 'turkiye' else 'Türkiye' end,
    (array['bronze','silver','gold','platinum'])[1 + (gs % 4)],
    (array['crm','website','mobile_app'])[1 + (gs % 3)],
    timestamp '2025-01-01' + ((gs % 240) || ' days')::interval,
    timestamp '2025-01-01' + ((gs % 240) || ' days')::interval + interval '5 minutes'
from generate_series(1, 220) gs;

-- later arriving customer changes
insert into raw.raw_customers (
    customer_id_raw, email, phone, full_name, signup_date, city, country, loyalty_status, source_system, updated_at, ingestion_ts
)
select
    'C' || lpad(gs::text, 5, '0'),
    'user' || gs || '@example.com',
    '+90-555-' || lpad((1000 + gs)::text, 4, '0'),
    'Customer ' || gs,
    current_date - ((gs % 720) + 90),
    (array['Istanbul','Ankara','Izmir'])[1 + (gs % 3)],
    'Türkiye',
    (array['silver','gold','platinum'])[1 + (gs % 3)],
    'crm',
    timestamp '2025-10-01' + ((gs % 60) || ' days')::interval,
    timestamp '2025-10-01' + ((gs % 60) || ' days')::interval + interval '10 minutes'
from generate_series(20, 80) gs;

insert into raw.raw_products (
    product_id, product_name, category, brand, unit_cost, list_price, active_flag, updated_at, ingestion_ts
)
select
    'P' || lpad(gs::text, 4, '0'),
    'Product ' || gs,
    (array['Electronics','Home','Fashion','Beauty','Sports'])[1 + (gs % 5)],
    (array['BrandA','BrandB','BrandC','BrandD'])[1 + (gs % 4)],
    round((10 + random() * 250)::numeric, 2),
    round((25 + random() * 500)::numeric, 2),
    true,
    now() - ((gs % 90) || ' days')::interval,
    now() - ((gs % 90) || ' days')::interval + interval '5 minutes'
from generate_series(1, 80) gs;

insert into raw.raw_orders (
    order_id, customer_id_raw, order_ts, order_status, shipping_city, shipping_country, coupon_code, currency, total_amount, updated_at, ingestion_ts
)
select
    'O' || lpad(gs::text, 6, '0'),
    'C' || lpad((1 + (gs % 220))::text, 5, '0'),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + ((gs % 24) || ' hours')::interval,
    (array['completed','Complete','pending','awaiting_payment','processing','cancelled','delivered'])[1 + (gs % 7)],
    (array['Istanbul','Ankara','Izmir','Bursa','Antalya'])[1 + (gs % 5)],
    'Türkiye',
    case when gs % 9 = 0 then 'NEW10' when gs % 13 = 0 then 'VIP20' else null end,
    'TRY',
    round((50 + random() * 2000)::numeric, 2),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '2 hours',
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '2 hours 5 minutes'
from generate_series(1, 1200) gs;

-- changed orders
insert into raw.raw_orders (
    order_id, customer_id_raw, order_ts, order_status, shipping_city, shipping_country, coupon_code, currency, total_amount, updated_at, ingestion_ts
)
select
    'O' || lpad(gs::text, 6, '0'),
    'C' || lpad((1 + (gs % 220))::text, 5, '0'),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + ((gs % 24) || ' hours')::interval,
    case when gs % 5 = 0 then 'delivered' else 'completed' end,
    (array['Istanbul','Ankara','Izmir'])[1 + (gs % 3)],
    'Türkiye',
    case when gs % 9 = 0 then 'NEW10' else null end,
    'TRY',
    round((50 + random() * 2000)::numeric, 2),
    timestamp '2025-12-01' + ((gs % 30) || ' days')::interval,
    timestamp '2025-12-01' + ((gs % 30) || ' days')::interval + interval '5 minutes'
from generate_series(50, 200) gs;

insert into raw.raw_order_items (
    order_item_id, order_id, product_id, quantity, unit_price, discount_amount, updated_at, ingestion_ts
)
select
    'OI' || lpad(gs::text, 7, '0'),
    'O' || lpad((1 + (gs % 1200))::text, 6, '0'),
    'P' || lpad((1 + (gs % 80))::text, 4, '0'),
    1 + (gs % 4),
    round((20 + random() * 500)::numeric, 2),
    round((case when gs % 7 = 0 then random() * 50 else 0 end)::numeric, 2),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '3 hours',
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '3 hours 5 minutes'
from generate_series(1, 2800) gs;

insert into raw.raw_payments (
    payment_id, order_id, payment_ts, payment_method, payment_status, amount, gateway_reference, updated_at, ingestion_ts
)
select
    'PAY' || lpad(gs::text, 7, '0'),
    'O' || lpad((1 + (gs % 1200))::text, 6, '0'),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '4 hours',
    (array['credit_card','card','wallet','bank_transfer','cod'])[1 + (gs % 5)],
    (array['paid','success','pending','failed','refunded'])[1 + (gs % 5)],
    round((25 + random() * 2000)::numeric, 2),
    md5(gs::text || '-gateway'),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '4 hours',
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '4 hours 5 minutes'
from generate_series(1, 1500) gs;

-- extra payment attempts for fraud-like behavior
insert into raw.raw_payments (
    payment_id, order_id, payment_ts, payment_method, payment_status, amount, gateway_reference, updated_at, ingestion_ts
)
select
    'PAYX' || lpad(gs::text, 6, '0'),
    'O' || lpad((100 + gs)::text, 6, '0'),
    timestamp '2025-11-01' + (gs || ' minutes')::interval,
    'credit_card',
    case when gs % 2 = 0 then 'failed' else 'paid' end,
    round((100 + random() * 2500)::numeric, 2),
    md5('retry-' || gs::text),
    timestamp '2025-11-01' + (gs || ' minutes')::interval,
    timestamp '2025-11-01' + (gs || ' minutes')::interval + interval '1 minute'
from generate_series(1, 50) gs;

insert into raw.raw_web_events (
    event_id, customer_id_raw, session_hint, event_ts, event_type, page_url, device_type, traffic_source, ip_address, ingestion_ts
)
select
    'E' || lpad(gs::text, 8, '0'),
    'C' || lpad((1 + (gs % 220))::text, 5, '0'),
    'SH' || ((gs % 500) + 1),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + ((gs % 1440) || ' minutes')::interval,
    (array['page_view','product_view','add_to_cart','checkout','purchase'])[1 + (gs % 5)],
    (array['/','/category/electronics','/product/' || ((gs % 80) + 1),'/cart','/checkout'])[1 + (gs % 5)],
    (array['mobile','desktop','tablet'])[1 + (gs % 3)],
    (array['organic','paid_search','social','email','direct'])[1 + (gs % 5)],
    ('10.0.' || (gs % 20) || '.' || (gs % 255))::inet,
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + ((gs % 1440) || ' minutes')::interval + interval '5 minutes'
from generate_series(1, 12000) gs;

insert into raw.raw_inventory_snapshots (
    snapshot_ts, product_id, available_qty, reserved_qty, warehouse_id, ingestion_ts
)
select
    d::timestamp,
    'P' || lpad(p::text, 4, '0'),
    case when (p + extract(day from d)::int) % 17 = 0 then 0 else (5 + ((p * 3 + extract(day from d)::int) % 60)) end,
    ((p + extract(day from d)::int) % 10),
    'WH' || ((p % 3) + 1),
    d::timestamp + interval '1 hour'
from generate_series(date '2025-01-01', date '2025-12-31', interval '1 day') d
cross join generate_series(1, 80) p;

insert into raw.raw_delivery_events (
    delivery_event_id, order_id, event_ts, delivery_status, courier_name, location_text, ingestion_ts
)
select
    'D' || lpad(gs::text, 7, '0'),
    'O' || lpad((1 + (gs % 1200))::text, 6, '0'),
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '1 day',
    (array['shipped','in_transit','out_for_delivery','delivered'])[1 + (gs % 4)],
    (array['Yurtici','MNG','Aras','DHL'])[1 + (gs % 4)],
    (array['Hub','Local Branch','Customer City'])[1 + (gs % 3)],
    timestamp '2025-01-01' + ((gs % 365) || ' days')::interval + interval '1 day 10 minutes'
from generate_series(1, 1600) gs;

insert into raw.raw_returns (
    return_id, order_id, product_id, return_ts, return_reason, return_amount, updated_at, ingestion_ts
)
select
    'R' || lpad(gs::text, 7, '0'),
    'O' || lpad((1 + (gs % 1200))::text, 6, '0'),
    'P' || lpad((1 + (gs % 80))::text, 4, '0'),
    timestamp '2025-01-15' + ((gs % 340) || ' days')::interval,
    (array['damaged','wrong_size','not_as_described','customer_remorse'])[1 + (gs % 4)],
    round((15 + random() * 300)::numeric, 2),
    timestamp '2025-01-15' + ((gs % 340) || ' days')::interval,
    timestamp '2025-01-15' + ((gs % 340) || ' days')::interval + interval '10 minutes'
from generate_series(1, 180) gs;
