# E-Commerce Event & Revenue Pipeline (Python & DuckDB)

End-to-end data ingestion, cleaning, dimensional modeling, and automated data quality testing for **BrewCraft**, a specialty coffee and brewing equipment retailer operating across Austria (`AT`), Switzerland (`CH`), and Germany (`DE`).

## Overview
- **Event Stream Ingestion (`Python`)**: Parses semi-structured JSONL interaction logs (`data/events.jsonl`), handles missing/malformed price types, preserves negative discount adjustments, and computes net event revenue.
- **Relational Data Cleaning & Modeling (`DuckDB SQL`)**: Profiles, deduplicates, standardizes, and joins raw CRM/ERP CSV exports (`customers.csv`, `products.csv`, `orders.csv`) into a staging layer (`stg_*`) and sales fact table (`fct_sales`).
- **Automated Data Quality Checks**: Validates primary key uniqueness, foreign key integrity, and accepted status values via zero-row SQL assertions.

## Project Structure
```text
├── data/
│   ├── customers.csv        # Raw CRM customer exports (with SCD/duplicate records)
│   ├── products.csv         # Product catalogue and unit prices
│   ├── orders.csv           # Raw order line exports (mixed date formats & statuses)
│   └── events.jsonl         # Storefront JSONL checkout & discount event stream
├── requirements.txt         # Python dependencies (duckdb, pandas, jupyterlab)
├── revenue_pipeline.ipynb   # Exploratory profiling, Python event parser, DuckDB SQL transformations & tests
└── README.md
```

## Key Transformations & Data Quality Rules
- **Customer Deduplication**: Resolves duplicate `customer_id` records via `ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_at DESC)` and normalizes country labels to `AT`, `CH`, and `DE`.
- **Order Standardization**: Deduplicates `order_id`s with `QUALIFY ROW_NUMBER()`, parses mixed `YYYY-MM-DD` and `DD/MM/YYYY` dates into `DATE`, normalizes status strings, and filters out non-positive quantities (`quantity <= 0`).
- **Dimensional Modeling**: Joins validated orders with customer and product dimensions into `fct_sales` (`revenue = quantity * price`) and computes regional revenue plus top-2 customers per country via window functions.

## How to Run
```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter lab revenue_pipeline.ipynb
```

