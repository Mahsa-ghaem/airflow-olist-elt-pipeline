SELECT
    product_id,
    NULLIF(product_category_name, '') AS product_category_name

FROM {{ source('olist_raw', 'products') }}



