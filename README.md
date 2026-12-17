````markdown
# Airflow Olist ELT Pipeline

An end-to-end **Data Engineering and Analytics Engineering** portfolio project using **Apache Airflow, PostgreSQL, dbt Core, Python, and SQL**.

The project processes the Brazilian Olist e-commerce dataset and builds a foundation for reliable data ingestion, transformation, data quality validation, and business analytics.

## Project Architecture

The project follows an ELT (Extract, Load, Transform) architecture:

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
   Analytical models
     (dbt_dev schema)
          |
          v
Data validation and testing
          |
          v
Business analytics
          |
          v
Dashboard (planned)
```

**Apache Airflow** orchestrates the ingestion workflow, including task dependencies and execution.

**PostgreSQL** stores the raw datasets and transformed analytical models.

**dbt Core** performs SQL transformations, manages model dependencies, and runs data quality tests.

Currently, Airflow handles data ingestion, while dbt transformations and tests are executed separately. Integrating dbt into the Airflow workflow is a planned improvement.

## Technologies Used

| Technology | Purpose |
|---|---|
| Apache Airflow | Data pipeline orchestration |
| Python | CSV ingestion and database loading |
| PostgreSQL | Data storage and SQL processing |
| dbt Core | Data transformation and testing |
| SQL | Data analysis and validation |
| VS Code | Development environment |
| Git and GitHub | Version control and documentation |
| Ubuntu (WSL2) | Local development environment |

## Data Ingestion

The ingestion pipeline loads nine CSV datasets into PostgreSQL using an Apache Airflow DAG named `olist_ingestion`.

The raw tables are stored in the `raw` schema.

### Source Tables

| Table | Number of Records |
|---|---:|
| customers | 99,441 |
| orders | 99,441 |
| order_items | 112,650 |
| products | 32,951 |
| sellers | 3,095 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| product_category_name_translation | 71 |
| geolocation | 1,000,163 |

The ingestion workflow uses Python tasks and PostgreSQL's `COPY` functionality to load the CSV files.

The original datasets are not included in this repository.

## dbt Data Transformation

The dbt project transforms the raw source data into structured analytical models.

The current implementation uses staging, intermediate, and analytical modeling layers.

### 1. Staging Models

**`stg_orders`**

- Reads data from `raw.orders`.
- Converts date and timestamp fields into appropriate data types.
- Standardizes column names.
- Preserves the original order-level records.

**`stg_order_items`**

- Reads data from `raw.order_items`.
- Converts prices, freight values, and item identifiers into appropriate data types.
- Prepares order-item records for analytical transformations.


**`stg_products`**

- Reads data from `raw.products`.
- Preserves the product ID and product category name.
- Converts empty category values into `NULL`.


**`stg_product_category_translation`**

- Reads data from `raw.product_category_name_translation`.
- Preserves the original Portuguese category name.
- Provides the corresponding English category name.
- Converts empty values into `NULL`.

### 2. Intermediate Model

**`int_order_items_by_order`**

Aggregates individual order items into one record per order.

Calculated fields include:

- `item_count`: Number of items in an order.
- `product_total`: Total product price.
- `freight_total`: Total shipping cost.
- `order_total`: Product price plus shipping cost.

The model contains **98,666 orders** with matching order-item records.

### 3. Fact Model — Orders

**`fct_orders`**

Combines `stg_orders` with `int_order_items_by_order` using a `LEFT JOIN`.

This model provides order-level information, including:

- Order ID and customer ID.
- Order status.
- Purchase and delivery timestamps.
- Number of items.
- Product total.
- Freight total.
- Order total.

The `LEFT JOIN` preserves all orders, including orders without matching item records.

### Validation Results

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Unique order IDs | 99,441 |
| Orders without matching item totals | 775 |

## Monthly Sales Analysis

**`mart_monthly_sales`**

This dbt model analyzes monthly order activity and total sales using data from `fct_orders`.

It calculates:

- `order_month`: Purchase month in `YYYY-MM` format.
- `number_of_orders`: Number of orders placed during the month.
- `total_sales`: Sum of product prices and shipping costs.

The model uses `DATE_TRUNC` to group orders by month and `COALESCE` to replace missing monthly sales aggregates with zero.

The report includes all order statuses, not only delivered orders.

### Monthly Sales Validation

The results were compared against the `fct_orders` model to verify consistency.

| Validation Metric | Fact Model | Monthly Sales Model |
|---|---:|---:|
| Total orders | 99,441 | 99,441 |
| Total sales | 15,843,553.24 | 15,843,553.24 |

**Both validations passed.**

The monthly sales model returns **25 monthly records**.

For this project, `total_sales` represents the sum of product prices and freight charges recorded in order items.

### Data Quality Finding — October 2018

During validation, four orders were identified in October 2018.

All four orders:

- Have an order status of `canceled`.
- Have no matching order-item records.
- Have `NULL` values for `item_count`.
- Have `NULL` values for `order_total`.

The monthly sales model displays zero sales for October 2018 because of `COALESCE`.

This does **not** mean that these orders had recorded prices of zero. Their order totals are unavailable in the order-item data.


## Product Category Sales Analysis

**`mart_product_category_sales`**

This dbt model analyzes sales performance by product category.

The model combines:

- `stg_order_items`
- `stg_products`
- `stg_product_category_translation`

It calculates:

- `number_of_items`: Number of order-item records in each category.
- `number_of_orders`: Number of distinct orders containing products from each category.
- `product_sales`: Total product price.
- `freight_sales`: Total shipping cost.
- `total_sales`: Product sales plus freight costs.

The model uses `COALESCE` to determine the category name:

1. Use the English category name when available.
2. Use the Portuguese category name if no English translation exists.
3. Use `unknown` when the product has no category.

### Product Category Validation

The model was validated successfully.

- The total number of items matches `stg_order_items`.
- The total sales amount matches `stg_order_items`.
- The category translation table contains **71 rows**.
- All **71 Portuguese category names are unique**.
- There are **0 missing English translations** inside the translation table.
- Two categories used by products do not have a matching English translation:
  - `pc_gamer`
  - `portateis_cozinha_e_preparadores_de_alimentos`
- **1,603 order items** have no product category and are grouped under `unknown`.
- The final analytical model contains **74 category groups**.

The 74 groups consist of:

```text
71 translated categories
+ 2 untranslated categories
+ 1 unknown category group
= 74 category groups
```

## Data Quality Tests

dbt is used to validate the reliability of the transformed data.

Five staging data-quality tests were successfully executed:

- `not_null` on `stg_orders.order_id`.
- `unique` on `stg_orders.order_id`.
- `not_null` on `stg_order_items.order_id`.
- `not_null` on `stg_order_items.order_item_id`.
- `relationships` between `stg_order_items.order_id` and `stg_orders.order_id`.

**Result: All five tests passed.**

Additional testing will be introduced as the analytical models develop.

## Repository Structure


```text
airflow-olist/
|
|-- dags/
|   |-- olist_ingestion.py
|
|-- olist_dbt/
|   |-- dbt_project.yml
|   |
|   |-- models/
|       |-- staging/
|       |   |-- sources.yml
|       |   |-- schema.yml
|       |   |-- stg_orders.sql
|       |   |-- stg_order_items.sql
|       |   |-- stg_products.sql
|       |   |-- stg_product_category_translation.sql
|       |
|       |-- intermediate/
|       |   |-- int_order_items_by_order.sql
|       |
|       |-- marts/
|           |-- fct_orders.sql
|           |-- mart_monthly_sales.sql
|           |-- mart_product_category_sales.sql
|
|-- sql/
|   |-- monthly_sales_analysis.sql
|
|-- .gitignore
|-- README.md
```

The repository contains the pipeline code, SQL models, and project documentation.

Raw CSV files, virtual environments, database credentials, and generated development artifacts are excluded from version control.

## Running the Project

The project currently runs in a local Ubuntu (WSL2) development environment.

### Airflow Ingestion

The Airflow environment and PostgreSQL connection must be configured before running the ingestion pipeline.

The Airflow connection ID used by the ingestion DAG is:

`olist_postgres`

Start Airflow:

```bash
cd ~/airflow-learning
source .venv/bin/activate
airflow standalone
```

Open the Airflow web interface at:

```text
http://localhost:8080
```

The ingestion DAG is named:

`olist_ingestion`

### dbt Transformations

Navigate to the dbt project directory and activate the dbt virtual environment:

```bash
cd ~/airflow-olist/olist_dbt
source ../.venv-dbt/bin/activate
```

A valid dbt PostgreSQL profile and the `DBT_POSTGRES_PASSWORD` environment variable are required.

To run the monthly sales model:

```bash
DBT_ENGINE_MANAGE_STATE=0 dbt run --select mart_monthly_sales
```


To run the product category sales model:

```bash
DBT_ENGINE_MANAGE_STATE=0 dbt run --select mart_product_category_sales
```

To execute the configured data-quality tests:

```bash
DBT_ENGINE_MANAGE_STATE=0 dbt test
```

The `DBT_ENGINE_MANAGE_STATE=0` setting is currently used as a local workaround because the installed dbt State adapter triggers an authentication issue.

## Business Questions

The project aims to answer the following business questions:

1. How do monthly order volumes and sales change over time?
2. Which product categories generate the highest sales?
3. How are customers distributed geographically?
4. Which sellers perform best?
5. How long do deliveries take, and how frequently are they delayed?
6. How does delivery performance relate to customer review scores?


The following business analyses have now been implemented:

- Monthly order and sales trends.
- Product category sales performance.

The remaining analyses are planned for future development.

## Current Development Status

The following components have been completed:

- Airflow ingestion of nine Olist datasets into PostgreSQL.
- dbt staging models for orders and order items.
- Intermediate order-level sales aggregation.
- Five successful staging data-quality tests.
- `fct_orders` fact model, validated with 99,441 unique orders.
- `mart_monthly_sales` analytical model.
- Monthly order-count and sales validations.
- Investigation of missing order-item data for canceled orders.


- `stg_products` staging model.
- `stg_product_category_translation` staging model.
- Product category translation validation.
- `mart_product_category_sales` analytical model.
- Product category item-count validation.
- Product category total-sales validation.
- Investigation of untranslated and unknown product categories.

### Next Milestones


- Build customer geographic analysis.
- Build seller performance analysis.
- Analyze delivery duration and late deliveries.
- Analyze review scores and delivery performance.
- Integrate dbt transformations and tests into the Airflow workflow.
- Develop an analytical dashboard.
- Improve project documentation and visualizations.

## Dataset

**Brazilian E-Commerce Public Dataset by Olist**, available on Kaggle.

The original CSV files are not included in this repository.

## Development Notes

The pipeline currently uses a local PostgreSQL database and local CSV paths.

Running it on another machine requires configuring the PostgreSQL database, Airflow connection, dbt profile, and local dataset paths.

Database passwords, virtual environments, and local configuration files containing credentials are excluded from version control.
````