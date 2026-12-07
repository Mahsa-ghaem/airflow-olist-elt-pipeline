from datetime import datetime, timezone
# In order to generate the dag generator, we could use DAG (class), and also dag (decorator function).
# here we used dag as a decorator function.
from airflow.sdk import dag, task
from airflow.providers.postgres.hooks.postgres import PostgresHook


LOAD_CONFIG = [
    ("load_customers", "olist_customers_dataset.csv", "raw.customers"),
    ("load_orders", "olist_orders_dataset.csv", "raw.orders"),
    ("load_order_items", "olist_order_items_dataset.csv", "raw.order_items"),
    ("load_products", "olist_products_dataset.csv", "raw.products"),
    ("load_sellers", "olist_sellers_dataset.csv", "raw.sellers"),
    ("load_order_payments", "olist_order_payments_dataset.csv", "raw.order_payments"), 
    ("load_order_reviews", "olist_order_reviews_dataset.csv", "raw.order_reviews"),
    ("load_product_category_name_translation", "product_category_name_translation.csv", "raw.product_category_name_translation"),
    ("load_geolocation", "olist_geolocation_dataset.csv", "raw.geolocation")
]  

@task
def load_csv(file_name, table_name):

    csv_path = f"/home/mahsa/airflow-olist/data/raw/{file_name}"
    
    # PostgresHook interacts with PostgreSQL database. The argument "postgres_conn_id" refers to an Airflow Connection ID.
    # In my case, "olist_postgres" is the name of the connection ID that I created in the Airflow.
    postgres = PostgresHook(
        postgres_conn_id="olist_postgres"
    )
    # Full-refresh load: remove existing rows before reloading the source file.
    postgres.run(f"TRUNCATE TABLE {table_name};")
    
    # It loads the data from the csv_path into the PostgreSQL table raw.customers.
    postgres.copy_expert(
        sql=f"""
            COPY {table_name}
            FROM STDIN
            WITH CSV HEADER
        """,
        filename=csv_path,
    )

    print(f"{table_name} loaded successfully.")

# @dag decorator is used to turn a function into a Dag generator.
@dag(
    dag_id="olist_ingestion",                             # Unique DAG identifier in Airflow.
    schedule=None,                                        # Manual trigger only; no automatic schedule.
    start_date=datetime(2026, 9, 1, tzinfo=timezone.utc), # Earliest date for scheduled DAG runs.
    catchup=False,                                        # Do not create missed historical scheduled runs.
    tags=["olist", "postgres", "portfolio"],              # Tags for organizing/filtering the DAG.
)
def olist_ingestion():

    for task_id, file_name, table_name in LOAD_CONFIG:
        load_csv.override(task_id=task_id)(
        file_name,
        table_name,
        )

olist_ingestion()