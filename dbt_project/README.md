# BrewCraft dbt Warehouse (`dbt_project`)

Modular **dbt + DuckDB** transformation layer for the BrewCraft analytics warehouse (`v2`).

## Warehouse DAG (`seeds` -> `staging` -> `marts`)

- **Seeds (`seeds/`)**: `raw_customers`, `raw_orders`, `raw_products` ingested with explicit `VARCHAR` schemas (`seeds.yml`).
- **Staging (`models/staging/`, Views)**:
  - `stg_customers`: Deduplicates CRM snapshots via `QUALIFY ROW_NUMBER()` and normalizes countries (`AT`, `CH`, `DE`).
  - `stg_orders`: Deduplicates orders, parses mixed `YYYY-MM-DD` and `DD/MM/YYYY` dates, and filters `quantity > 0`.
  - `stg_products`: Casts product IDs and `DECIMAL(10, 2)` EUR prices.
- **Marts (`models/marts/`, Tables)**:
  - `fct_sales`: Atomic completed order-line fact table (`LEFT JOIN` preserves guest/unattributed revenue under `'Unknown'`).
  - `agg_country_revenue`: Country-level revenue and order KPI rollup reconciling 100% of completed sales.
  - `agg_top_revenue_customers_by_country`: Top 2 highest-revenue attributed customers per DACH market.

## Common Commands
```bash
dbt deps           # Install dbt_utils & codegen packages
dbt build          # Run seeds, models, and all 59 data tests end-to-end
dbt docs generate  # Build catalog.json & manifest.json
dbt docs serve     # Launch local lineage & documentation site
```
