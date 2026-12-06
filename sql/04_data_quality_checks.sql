-- 1.1 Check missing values in the orders table --

SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS missing_order_id,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id,

    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS missing_purchase_timestamp,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_date

FROM raw.orders;

-- 1.2 Check missing values across the raw tables --

SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_key
FROM raw.customers

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE order_id IS NULL
    )
FROM raw.orders

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE order_id IS NULL
           OR product_id IS NULL
    )
FROM raw.order_items

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE product_id IS NULL
    )
FROM raw.products

UNION ALL

SELECT
    'sellers',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE seller_id IS NULL
    )
FROM raw.sellers;

-- 1.3 Check duplicate records -- 

SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM raw.customers
GROUP BY customer_id
HAVING COUNT(*) > 1
LIMIT 20;