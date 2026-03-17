truncate table mart.mart_customer_cohorts;

insert into mart.mart_customer_cohorts (
    cohort_month,
    month_number,
    active_customers
)
with first_purchase as (
    select
        master_customer_id,
        date_trunc('month', min(order_date))::date as cohort_month
    from warehouse.fact_orders
    where master_customer_id is not null
    group by master_customer_id
), activity as (
    select distinct
        fo.master_customer_id,
        fp.cohort_month,
        date_trunc('month', fo.order_date)::date as activity_month
    from warehouse.fact_orders fo
    join first_purchase fp
      on fo.master_customer_id = fp.master_customer_id
), cohort_matrix as (
    select
        cohort_month,
        ((extract(year from age(activity_month, cohort_month)) * 12)
         + extract(month from age(activity_month, cohort_month)))::int as month_number,
        count(distinct master_customer_id) as active_customers
    from activity
    group by cohort_month, month_number
)
select
    cohort_month,
    month_number,
    active_customers
from cohort_matrix;
