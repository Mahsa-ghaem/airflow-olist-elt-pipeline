SELECT
    TO_CHAR(DATE_TRUNC('month', purchased_at), 'YYYY-MM') AS order_month,

    COUNT(*) AS number_of_orders,

    COALESCE(SUM(order_total), 0) AS total_sales

FROM {{ ref('fct_orders') }}

WHERE purchased_at IS NOT NULL

GROUP BY DATE_TRUNC('month', purchased_at)

ORDER BY DATE_TRUNC('month', purchased_at)






