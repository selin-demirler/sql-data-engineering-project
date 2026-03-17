# Architecture

## Processing pattern

1. Raw source ingestion lands records in `raw` schema.
2. Staging models standardize values and keep the latest business-key version.
3. Intermediate warehouse models resolve customer identity, track SCD history, and build facts.
4. Mart models expose business-ready outputs for BI and downstream analysis.

## Layer design

### Raw
Immutable-ish landing area with source fidelity and ingestion metadata.

### Staging
- standardize statuses
- normalize text
- deduplicate late-arriving versions
- prepare record hashes

### Warehouse
- customer master resolution
- SCD Type 2 customer dimension
- order, item, payment, session, inventory, and return facts

### Mart
- revenue daily trends
- customer 360 and RFM
- product performance
- cohort retention
- fraud signals
- stockout durations

## Why this design

- separates ingestion from business logic
- reduces ambiguity in debugging
- supports incrementalization later
- aligns with warehouse best practices used in analytics engineering
