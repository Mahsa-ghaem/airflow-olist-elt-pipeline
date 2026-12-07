SELECT *
FROM raw.orders
LIMIT 10;


SELECT *
FROM raw.order_items
LIMIT 10;


SELECT order_id, order_purchase_timestamp
FROM raw.orders
LIMIT 10;


SELECT order_id, price, freight_value
FROM raw.order_items
LIMIT 10;

-- joining orders & order_items on order_id
SELECT
    o.order_id,
    o.order_purchase_timestamp,
    oi.price,
    oi.freight_value
FROM raw.orders AS o
INNER JOIN raw.order_items AS oi
    ON o.order_id = oi.order_id
LIMIT 10;


-- aggregation : 
SELECT
    o.order_id,
    o.order_purchase_timestamp,
    SUM(oi.price::numeric) AS product_total,
    SUM(oi.freight_value::numeric) AS freight_total,
    SUM(oi.price::numeric + oi.freight_value::numeric) AS order_total
FROM raw.orders AS o
INNER JOIN raw.order_items AS oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.order_purchase_timestamp
LIMIT 10;


SELECT
    TO_CHAR(
        DATE_TRUNC('month', o.order_purchase_timestamp::timestamp), 'YYYY-MM'
        ) AS order_month,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    SUM(oi.price::numeric + oi.freight_value::numeric) AS total_sales
FROM raw.orders AS o
INNER JOIN raw.order_items AS oi
    ON o.order_id = oi.order_id
GROUP BY
    DATE_TRUNC('month', o.order_purchase_timestamp::timestamp)
ORDER BY
    DATE_TRUNC('month', o.order_purchase_timestamp::timestamp);


