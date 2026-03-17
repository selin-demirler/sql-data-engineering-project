truncate table mart.mart_revenue_daily;

insert into mart.mart_revenue_daily (
    order_date,
    orders_count,
    customers_count,
    gross_revenue,
    completed_revenue,
    paid_amount,
    revenue_7d_rolling,
    revenue_30d_avg
)
with daily_orders as (
    select
        order_date,
        count(*) as orders_count,
        count(distinct master_customer_id) as customers_count,
        sum(total_amount) as gross_revenue,
        sum(case when order_status_standardized = 'COMPLETED' then total_amount else 0 end) as completed_revenue
    from warehouse.fact_orders
    group by order_date
), daily_payments as (
    select
        payment_ts::date as order_date,
        sum(case when payment_status_standardized = 'PAID' then amount else 0 end) as paid_amount
    from warehouse.fact_payments
    group by payment_ts::date
), combined as (
    select
        d.order_date,
        d.orders_count,
        d.customers_count,
        d.gross_revenue,
        d.completed_revenue,
        coalesce(p.paid_amount, 0) as paid_amount
    from daily_orders d
    left join daily_payments p
      on d.order_date = p.order_date
)
select
    order_date,
    orders_count,
    customers_count,
    round(gross_revenue, 2),
    round(completed_revenue, 2),
    round(paid_amount, 2),
    round(sum(completed_revenue) over (
        order by order_date
        rows between 6 preceding and current row
    ), 2) as revenue_7d_rolling,
    round(avg(completed_revenue) over (
        order by order_date
        rows between 29 preceding and current row
    ), 2) as revenue_30d_avg
from combined;
