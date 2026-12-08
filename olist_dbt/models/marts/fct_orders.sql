SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.purchased_at,
    o.approved_at,
    o.shipped_at,
    o.delivered_at,
    o.estimated_delivery_at,

    i.item_count,
    i.product_total,
    i.freight_total,
    i.order_total

FROM {{ ref('stg_orders') }} AS o

LEFT JOIN {{ ref('int_order_items_by_order') }} AS i
    ON o.order_id = i.order_id


    