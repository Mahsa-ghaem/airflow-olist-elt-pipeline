# Airflow Olist ELT Pipeline

An end-to-end Data Engineering and Analytics Engineering portfolio project using **Apache Airflow, PostgreSQL, dbt Core, Python, and SQL**.

The project processes the Brazilian Olist e-commerce dataset and builds a foundation for reliable data transformation, quality validation, and business analytics.

## Project Architecture

```text
Olist Kaggle CSV Files
         |
         v
Apache Airflow + Python
    Data ingestion
         |
         v
PostgreSQL (raw schema)
    9 source tables
         |
         v
dbt Core + PostgreSQL
    Staging models
         |
         v
Intermediate transformations
         |
         v
dbt Data Quality Tests
         |
         v
Analytical Models (in progress)
         |
         v
Business Dashboard (planned)
```

## Technologies

- **Apache Airflow 3.3.0** — Workflow orchestration and ingestion
- **Python** — Reusable data-loading tasks
- **PostgreSQL** — Data storage and SQL processing
- **dbt Core 1.12.6** — Data transformation and testing
- **SQL** — Data exploration, aggregation, and analytical modeling
- **Ubuntu / WSL2** — Local development environment

## Completed Work

### 1. Data Ingestion

- Downloaded the Brazilian Olist e-commerce dataset from Kaggle.
- Developed an Airflow ingestion DAG using reusable Python tasks.
- Loaded 9 CSV datasets into PostgreSQL using `PostgresHook` and bulk `COPY`.
- Implemented full-refresh ingestion using `TRUNCATE`.
- Verified successful ingestion of approximately 1.56 million source records.

### 2. dbt Staging Models

Implemented two staging models:

- `stg_orders` — Standardizes order information and converts timestamps.
- `stg_order_items` — Converts item prices, freight values, and other fields to appropriate data types.

Validated row counts:

| Model | Records |
|---|---:|
| stg_orders | 99,441 |
| stg_order_items | 112,650 |

### 3. Intermediate Transformation

Created `int_order_items_by_order` to aggregate individual order items into one row per order.

Calculated:

- Item count
- Total product value
- Total freight value
- Combined order value

Validated **98,666 unique orders** in the intermediate model.

### 4. Data Quality Testing

Implemented five dbt tests covering:

- Unique order identifiers
- Non-null order identifiers
- Non-null order item identifiers
- Referential integrity between orders and order items

### 5. Fact Model — Orders

Created `fct_orders.sql` using dbt to combine order information with aggregated order-level financial data.

- Joined `stg_orders` and `int_order_items_by_order` using a `LEFT JOIN`.
- Preserved orders without matching item records.
- Included purchase timestamps, order status, item counts, product revenue, and shipping costs.

**Validation results:**

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Unique orders | 99,441 |
| Orders without item totals | 775 |

The validation confirms that the fact model preserves one row per order without introducing duplicates.

**Result: All 5 tests passed successfully.**

## Repository Structure

## Repository Structure

```text
airflow-olist/
├── dags/
│   └── olist_ingestion.py
├── olist_dbt/
│   ├── dbt_project.yml
│   └── models/
│       ├── staging/
│       │   ├── sources.yml
│       │   ├── schema.yml
│       │   ├── stg_orders.sql
│       │   └── stg_order_items.sql
│       ├── intermediate/
│       │   └── int_order_items_by_order.sql
│       └── marts/
│           └── fct_orders.sql
├── sql/
│   └── monthly_sales_analysis.sql
├── .gitignore
└── README.md
```

## Current Development Status

The following components have been completed:

- Airflow ingestion of 9 Olist datasets into PostgreSQL.
- dbt staging models for orders and order items.
- Intermediate order-level sales aggregation.
- Five successful dbt data-quality tests.
- `fct_orders` fact model, validated with 99,441 unique orders.

### Next Milestones

- Build monthly sales and order-count analytics using dbt.
- Extend the dimensional model and develop additional business KPIs.
- Integrate dbt transformations and tests into the Airflow workflow.
- Develop an analytical dashboard.
- Improve project documentation and visualizations.


## Dataset

Brazilian E-Commerce Public Dataset by Olist, available on Kaggle.

The original CSV files are not included in this repository.

## Development Notes

The pipeline currently uses a local PostgreSQL database and local CSV paths. Running it on another machine requires configuring the PostgreSQL database, Airflow connection, dbt profile, and local dataset paths.

Database passwords, virtual environments, and local configuration files containing credentials are excluded from version control.