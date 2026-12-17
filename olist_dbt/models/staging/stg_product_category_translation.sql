SELECT
    NULLIF(product_category_name, '') AS product_category_name,
    NULLIF(product_category_name_english, '') AS product_category_name_english

FROM {{ source('olist_raw', 'product_category_name_translation') }}

