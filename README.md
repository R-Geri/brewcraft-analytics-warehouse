# BrewCraft Analytics Warehouse (`v1` Python/DuckDB -> `v2` dbt Warehouse)

End-to-end data ingestion, cleaning, dimensional modeling, and automated data quality testing for **BrewCraft**, a specialty coffee and brewing equipment retailer operating across Austria (`AT`), Switzerland (`CH`), and Germany (`DE`).

This repository showcases the architectural evolution from a standalone Python & DuckDB notebook pipeline (**v1**) to a modular, tested **dbt + DuckDB** analytics warehouse (**v2**).

---

## Architecture Evolution (`v1` -> `v2`)

| Dimension | `v1` — Python & DuckDB Notebook | `v2` — dbt Analytics Warehouse (`dbt_project/`) |
| :--- | :--- | :--- |
| **Orchestration & Structure** | Monolithic Jupyter notebook (`revenue_pipeline.ipynb`) | Modular SQL DAG (`seeds` -> `staging` -> `marts`) |
| **Ingestion** | Python JSONL parser + DuckDB CSV loader | Typed `VARCHAR` seed ingestion (`seeds.yml`) to prevent load failures |
| **Data Quality & Testing** | Zero-row SQL assertions in notebook cells | **68 automated dbt & `dbt_utils` tests + 2 singular tests** (`error` + `warn` severities) |
| **Unattributed Orders** | Dropped via `INNER JOIN` | Preserved in `fct_sales` via `LEFT JOIN` (`Unknown` country bucket) |
| **Documentation & Lineage** | Markdown cells in notebook | Auto-generated `dbt docs` site with custom `{% docs %}` blocks |

---

## Repository Structure

```text
├── .github/
│   └── workflows/
│       └── dbt_ci.yml                         # GitHub Actions CI running dbt build on push/PR
├── data/                                      # Raw source exports for v1 pipeline
│   ├── customers.csv                          # Raw CRM customer exports (with SCD/duplicate records)
│   ├── events.jsonl                           # Storefront JSONL checkout & discount event stream
│   ├── orders.csv                             # Raw order line exports (mixed date formats & statuses)
│   └── products.csv                           # Product catalogue and unit prices
├── revenue_pipeline.ipynb                     # v1: Exploratory profiling, Python event parser & DuckDB SQL
├── requirements.txt                           # v1 Python dependencies
├── dbt_project/                               # v2: Production dbt + DuckDB analytics warehouse
│   ├── models/
│   │   ├── marts/                             # Business-ready fact & aggregate tables + _marts_models.yml
│   │   │   ├── _marts_models.yml
│   │   │   ├── agg_country_revenue.sql
│   │   │   ├── agg_top_revenue_customers_by_country.sql
│   │   │   └── fct_sales.sql
│   │   └── staging/                           # 1:1 cleaned & deduplicated views + _stg_models.yml
│   │       ├── _brew_craft_shop.md            # Reusable dbt docs blocks
│   │       ├── _stg_models.yml
│   │       ├── stg_customers.sql
│   │       ├── stg_orders.sql
│   │       └── stg_products.sql
│   ├── seeds/                                 # Raw CSV seeds + VARCHAR ingestion contracts
│   │   ├── raw_customers.csv
│   │   ├── raw_orders.csv
│   │   ├── raw_products.csv
│   │   └── seeds.yml
│   ├── tests/                                 # Custom singular SQL data tests
│   │   ├── assert_country_revenue_matches_fct_sales.sql
│   │   └── assert_order_date_not_before_signup.sql
│   ├── dbt_project.yml
│   ├── package-lock.yml
│   ├── packages.yml                           # dbt_utils & codegen
│   ├── profiles.yml                           # DuckDB connection profile
│   └── README.md
└── README.md
```


---

## `v2` — dbt + DuckDB Analytics Warehouse (`dbt_project/`)

### Key Transformations & Data Quality Rules
- **Staging Layer (`models/staging/`, Views)**:
  - **Customer Deduplication**: Resolves duplicate `customer_id` records via `QUALIFY ROW_NUMBER() OVER (PARTITION BY customer_id::integer ORDER BY updated_at::timestamp DESC NULLS LAST) = 1` and normalizes country labels to `AT`, `CH`, and `DE`.
  - **Order Standardization**: Deduplicates `order_id`s with `QUALIFY ROW_NUMBER()`, parses mixed `YYYY-MM-DD` and `DD/MM/YYYY` dates via `COALESCE(TRY_CAST(...), TRY_STRPTIME(...))`, normalizes status strings, and filters out non-positive quantities (`quantity <= 0`).
  - **Non-Blocking Anomaly Alerts (`severity: warn`)**: Surfaces missing product prices, unattributed `NULL` customer IDs, and orphan foreign keys in staging without halting downstream builds.
- **Marts Layer (`models/marts/`, Tables)**:
  - **`fct_sales`**: Atomic completed order-line fact table joining `stg_orders`, `stg_products`, and `stg_customers` (`LEFT JOIN` preserves guest/unattributed revenue under `'Unknown'` and defaults missing product categories to `'Uncategorized'`).
  - **`agg_country_revenue`**: Country-level financial KPI rollup (`total_orders`, `unique_customers`, `total_units_sold`, `total_revenue`, `avg_order_value_eur`) reconciling 100% of completed company revenue.
  - **`agg_top_revenue_customers_by_country`**: Top 2 highest-revenue attributed customers per DACH market (`AT`, `CH`, `DE`) using `QUALIFY ROW_NUMBER()`.

### How to Run (`v2`)
```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install dbt-core dbt-duckdb

cd dbt_project
dbt deps
dbt build          # Loads seeds, builds all 6 models, and runs all 70 data tests
dbt docs generate  # Generates catalog & lineage metadata
dbt docs serve     # Launches local documentation & DAG site
```

---

## `v1` — E-Commerce Event & Revenue Pipeline (Python & DuckDB)

- **Event Stream Ingestion (`Python`)**: Parses semi-structured JSONL interaction logs (`data/events.jsonl`), handles missing/malformed price types, preserves negative discount adjustments, and computes net event revenue.
- **Relational Data Cleaning & Modeling (`DuckDB SQL`)**: Profiles, deduplicates, standardizes, and joins raw CRM/ERP CSV exports into staging views and `fct_sales` inside `revenue_pipeline.ipynb`.

### How to Run (`v1`)
```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter lab revenue_pipeline.ipynb
```
