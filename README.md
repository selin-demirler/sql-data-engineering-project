# SQL Data Engineering Project: E-Commerce Order Intelligence

A full PostgreSQL-first SQL data engineering portfolio project that demonstrates advanced SQL usage across ingestion, standardization, deduplication, SCD Type 2 history tracking, sessionization, rolling KPIs, cohort analysis, customer segmentation, anomaly detection, stockout detection, and warehouse-ready marts.

## Stack

- PostgreSQL 16
- Docker Compose
- Pure SQL transformation pipeline
- Optional orchestration stub for Airflow

## Project goals

- Build a raw → staging → intermediate → mart SQL pipeline
- Demonstrate advanced SQL functions in realistic data engineering patterns
- Produce analytics-ready tables for BI tools such as Power BI, Metabase, or Superset
- Keep the project Git-friendly and runnable locally

## Key advanced SQL patterns covered

- Window functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `FIRST_VALUE`, `SUM OVER`, `AVG OVER`, `NTILE`
- CTE-driven layered transformations
- SCD Type 2 customer dimension maintenance
- Deduplication of late-arriving records
- Sessionization with event gaps
- Cohort retention
- Rolling revenue metrics
- Gap-and-island stockout detection
- Fraud and anomaly signals using customer behavior baselines
- Data quality checks and reconciliation rules

## Repository structure

```text
sql-data-engineering-project/
├── README.md
├── docker-compose.yml
├── run_all.sql
├── ddl/
│   ├── 01_schemas.sql
│   ├── 02_raw_tables.sql
│   ├── 03_staging_tables.sql
│   └── 04_warehouse_tables.sql
├── seeds/
│   └── 01_seed_raw_data.sql
├── transformations/
│   ├── staging/
│   │   ├── 01_stg_customers_latest.sql
│   │   ├── 02_stg_orders_latest.sql
│   │   ├── 03_stg_order_items_latest.sql
│   │   ├── 04_stg_payments_latest.sql
│   │   ├── 05_stg_web_events_clean.sql
│   │   └── 06_stg_inventory_daily.sql
│   ├── intermediate/
│   │   ├── 01_int_customer_master.sql
│   │   ├── 02_dim_customer_scd2.sql
│   │   ├── 03_dim_product.sql
│   │   ├── 04_fact_orders.sql
│   │   ├── 05_fact_order_items.sql
│   │   ├── 06_fact_payments.sql
│   │   ├── 07_fact_web_sessions.sql
│   │   ├── 08_fact_inventory_daily.sql
│   │   └── 09_fact_returns.sql
│   └── marts/
│       ├── 01_mart_revenue_daily.sql
│       ├── 02_mart_customer_360.sql
│       ├── 03_mart_product_performance.sql
│       ├── 04_mart_customer_cohorts.sql
│       ├── 05_mart_fraud_signals.sql
│       └── 06_mart_inventory_stockouts.sql
├── quality_checks/
│   ├── 01_uniqueness_checks.sql
│   ├── 02_null_checks.sql
│   └── 03_reconciliation_checks.sql
├── docs/
│   ├── architecture.md
│   ├── business_rules.md
│   └── erd.md
└── orchestration/
    └── airflow_dag_stub.py
```

## Data model

### Raw layer

- `raw.raw_customers`
- `raw.raw_orders`
- `raw.raw_order_items`
- `raw.raw_payments`
- `raw.raw_products`
- `raw.raw_inventory_snapshots`
- `raw.raw_web_events`
- `raw.raw_delivery_events`
- `raw.raw_returns`

### Staging layer

- `staging.stg_customers_latest`
- `staging.stg_orders_latest`
- `staging.stg_order_items_latest`
- `staging.stg_payments_latest`
- `staging.stg_web_events_clean`
- `staging.stg_inventory_daily`

### Warehouse layer

- `warehouse.int_customer_master`
- `warehouse.dim_customer`
- `warehouse.dim_product`
- `warehouse.fact_orders`
- `warehouse.fact_order_items`
- `warehouse.fact_payments`
- `warehouse.fact_web_sessions`
- `warehouse.fact_inventory_daily`
- `warehouse.fact_returns`
- `mart.mart_revenue_daily`
- `mart.mart_customer_360`
- `mart.mart_product_performance`
- `mart.mart_customer_cohorts`
- `mart.mart_fraud_signals`
- `mart.mart_inventory_stockouts`

## How to run locally

### 1. Start PostgreSQL

```bash
docker compose up -d
```

### 2. Execute the project SQL

```bash
docker exec -i sql_de_project_db psql -U postgres -d ecommerce_de < /project/run_all.sql
```

### 3. Explore outputs

Examples:

```sql
select * from mart.mart_revenue_daily order by order_date desc limit 20;
select * from mart.mart_customer_360 order by lifetime_revenue desc limit 20;
select * from mart.mart_fraud_signals order by final_risk_score desc, order_amount desc limit 20;
select * from mart.mart_inventory_stockouts order by stockout_days desc limit 20;
```

## Interview talking points

- Deduplicated late-arriving source records with `ROW_NUMBER()` over source business keys.
- Implemented customer entity resolution and SCD Type 2 history tracking for customer attributes.
- Used `LAG()` and running `SUM()` to derive clickstream sessions.
- Applied `NTILE()` for RFM segmentation.
- Computed rolling 7-day and 30-day revenue windows.
- Used customer-level z-score style logic to flag anomalous order behavior.
- Built a cohort retention mart using first purchase month and month offsets.
- Applied gap-and-island logic to measure inventory stockout periods.
- Added data quality and reconciliation checks suitable for production-style pipelines.

## Notes

- The seed script generates synthetic sample data using PostgreSQL SQL functions.
- The project is intentionally SQL-heavy to maximize portfolio value for data engineering and analytics engineering interviews.
- The Airflow file is only a stub. The core project is fully runnable in SQL.
