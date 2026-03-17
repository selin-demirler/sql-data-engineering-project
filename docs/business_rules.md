# Business Rules

## Orders
- Order statuses are standardized into: `COMPLETED`, `CANCELLED`, `PENDING`, `PROCESSING`, `OTHER`.
- Latest order version is determined by `updated_at` and then `ingestion_ts`.

## Customers
- Customer master is keyed primarily by `customer_id_raw` for this version.
- Email and phone are normalized for matching support.
- Customer dimension tracks Type 2 history for city, country, loyalty status, and profile attributes.

## Payments
- Payment statuses are standardized into: `PAID`, `FAILED`, `PENDING`, `REFUNDED`, `OTHER`.
- Payment methods are standardized into: `CARD`, `WALLET`, `BANK_TRANSFER`, `COD`, `OTHER`.

## Sessions
- A new web session starts when the time gap between consecutive events for a customer exceeds 30 minutes.
- Session facts include landing page, exit page, duration, event count, and purchase event count.

## Revenue
- Daily revenue includes all orders and separately exposes completed revenue and paid amounts.
- Rolling windows are computed on completed revenue.

## Fraud logic
- Orders with high z-score versus the customer’s historical average are high risk.
- Multiple payment attempts on an order increase risk.
- Multiple IP addresses used by the same customer increase risk.
- High-return customers increase risk.

## Inventory
- Stockout means daily available quantity less than or equal to zero.
- Consecutive stockout dates are grouped into one stockout period.
