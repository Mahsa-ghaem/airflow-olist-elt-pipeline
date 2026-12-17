SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS product_category,

    COUNT(*) AS number_of_items,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,

    SUM(oi.item_price) AS product_sales,
    SUM(oi.freight_value) AS freight_sales,
    SUM(oi.item_price + oi.freight_value) AS total_sales

FROM {{ ref('stg_order_items') }} AS oi

LEFT JOIN {{ ref('stg_products') }} AS p
    ON oi.product_id = p.product_id

LEFT JOIN {{ ref('stg_product_category_translation') }} AS t
    ON p.product_category_name = t.product_category_name

GROUP BY
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'unknown'
    )

ORDER BY total_sales DESC

SELECT *
FROM dbt_dev.mart_product_category_sales
ORDER BY total_sales DESC;

