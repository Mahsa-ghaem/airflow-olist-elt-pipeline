SELECT
    order_id,
    COUNT(*) AS item_count,
    SUM(item_price) AS product_total,
    SUM(freight_value) AS freight_total,
    SUM(item_price) + SUM(freight_value) AS order_total

FROM {{ ref('stg_order_items') }}

GROUP BY order_id




