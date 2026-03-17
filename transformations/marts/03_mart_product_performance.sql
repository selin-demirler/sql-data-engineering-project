truncate table mart.mart_product_performance;

insert into mart.mart_product_performance (
    product_id,
    product_name,
    category,
    brand,
    units_sold,
    revenue,
    avg_discount,
    distinct_order_count,
    return_amount,
    return_rate,
    rank_by_revenue,
    revenue_7d_rolling_avg
)
with product_sales as (
    select
        dp.product_id,
        dp.product_name,
        dp.category,
        dp.brand,
        sum(foi.quantity) as units_sold,
        sum(foi.line_amount) as revenue,
        avg(foi.discount_amount) as avg_discount,
        count(distinct foi.order_id) as distinct_order_count
    from warehouse.fact_order_items foi
    join warehouse.dim_product dp
      on foi.product_sk = dp.product_sk
    group by dp.product_id, dp.product_name, dp.category, dp.brand
), product_returns as (
    select
        product_id,
        sum(return_amount) as return_amount,
        count(*) as return_count
    from warehouse.fact_returns
    group by product_id
), daily_sales as (
    select
        foi.product_id,
        fo.order_date,
        sum(foi.line_amount) as daily_revenue
    from warehouse.fact_order_items foi
    join warehouse.fact_orders fo
      on foi.order_id = fo.order_id
    group by foi.product_id, fo.order_date
), daily_with_roll as (
    select
        product_id,
        order_date,
        avg(daily_revenue) over (
            partition by product_id
            order by order_date
            rows between 6 preceding and current row
        ) as revenue_7d_rolling_avg,
        row_number() over (partition by product_id order by order_date desc) as rn
    from daily_sales
), ranked as (
    select
        ps.*,
        rank() over (order by ps.revenue desc) as rank_by_revenue
    from product_sales ps
)
select
    r.product_id,
    r.product_name,
    r.category,
    r.brand,
    r.units_sold,
    round(r.revenue, 2),
    round(r.avg_discount, 2),
    r.distinct_order_count,
    round(coalesce(pr.return_amount, 0), 2),
    round(coalesce(pr.return_count::numeric / nullif(r.distinct_order_count, 0), 0), 4) as return_rate,
    r.rank_by_revenue,
    round(coalesce(dr.revenue_7d_rolling_avg, 0), 2)
from ranked r
left join product_returns pr on r.product_id = pr.product_id
left join daily_with_roll dr on r.product_id = dr.product_id and dr.rn = 1;
