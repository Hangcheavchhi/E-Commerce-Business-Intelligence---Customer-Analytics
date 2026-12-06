-- Query 1 – Total merchandise revenue --

SELECT
    SUM(price) AS total_revenue
FROM staging.order_items;

-- Query 2 – Total freight value --

SELECT
    SUM(freight_value) AS total_freight
FROM staging.order_items;

-- Query 3 – Total order-item value including freight --

SELECT
    SUM(price) AS merchandise_revenue,
    SUM(freight_value) AS total_freight,
    SUM(price + freight_value) AS total_order_item_value
FROM staging.order_items;

-- Query 4 – Monthly merchandise revenue --

SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    ) AS order_month,

    SUM(oi.price) AS monthly_revenue,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM staging.orders o

JOIN staging.order_items oi
    ON o.order_id = oi.order_id

GROUP BY order_month
ORDER BY order_month;

-- Query 5 – Monthly revenue growth --

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        ) AS order_month,

        SUM(oi.price) AS revenue

    FROM staging.orders o

    JOIN staging.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY order_month
)

SELECT
    order_month,
    revenue,

    LAG(revenue) OVER (
        ORDER BY order_month
    ) AS previous_month_revenue,

    ROUND(
        100.0 * (
            revenue - LAG(revenue) OVER (
                ORDER BY order_month
            )
        )
        / NULLIF(
            LAG(revenue) OVER (
                ORDER BY order_month
            ),
            0
        ),
        2
    ) AS revenue_growth_percentage

FROM monthly_sales
ORDER BY order_month;

--  Query 6 – Average order value --

WITH order_totals AS (
    SELECT
        order_id,
        SUM(price) AS order_value
    FROM staging.order_items
    GROUP BY order_id
)

SELECT
    AVG(order_value) AS average_order_value
FROM order_totals;  -- This is why we use a CTE (WITH order_totals AS) to calculate the order totals first. -- 

-- Query 7 – Top 10 categories by revenue --

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,

    SUM(oi.price) AS revenue,

    COUNT(*) AS items_sold

FROM staging.order_items oi

JOIN staging.products p
    ON oi.product_id = p.product_id

LEFT JOIN staging.category_translation ct
    ON p.product_category_name
       = ct.product_category_name

GROUP BY category

ORDER BY revenue DESC
LIMIT 10;

-- Query 8 – Top 10 sellers --

SELECT
    oi.seller_id,

    s.seller_city,
    s.seller_state,

    SUM(oi.price) AS revenue

FROM staging.order_items oi

JOIN staging.sellers s
    ON oi.seller_id = s.seller_id

GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state

ORDER BY revenue DESC
LIMIT 10;

-- Query 9 – Rank sellers using DENSE_RANK() --

WITH seller_revenue AS (
    SELECT
        seller_id,
        SUM(price) AS revenue
    FROM staging.order_items
    GROUP BY seller_id
)

SELECT
    seller_id,
    revenue,

    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS seller_rank

FROM seller_revenue
ORDER BY seller_rank;

-- Query 10 – Number of orders per customer --

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders

    FROM staging.orders o

    JOIN staging.customers c
        ON o.customer_id = c.customer_id

    GROUP BY c.customer_unique_id
)

SELECT
    customer_unique_id,
    total_orders

FROM customer_orders

WHERE total_orders > 1

ORDER BY total_orders DESC;

-- Query 11 – Repeat customer rate --

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders

    FROM staging.orders o

    JOIN staging.customers c
        ON o.customer_id = c.customer_id

    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_orders > 1
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_percentage

FROM customer_orders;

-- Query 12 – Delivery performance by status --

WITH delivery_status AS (
    SELECT
        order_id,

        CASE
            WHEN order_delivered_customer_date
                 <= order_estimated_delivery_date
            THEN 'On Time'

            WHEN order_delivered_customer_date
                 > order_estimated_delivery_date
            THEN 'Late'

            ELSE 'Unknown'
        END AS delivery_status

    FROM staging.orders

    WHERE order_status = 'delivered'
)

SELECT
    delivery_status,

    COUNT(*) AS total_orders

FROM delivery_status

GROUP BY delivery_status;

-- Query 13 – Review score by delivery status --

WITH delivery_status AS (
    SELECT
        order_id,

        CASE
            WHEN order_delivered_customer_date
                 <= order_estimated_delivery_date
            THEN 'On Time'

            WHEN order_delivered_customer_date
                 > order_estimated_delivery_date
            THEN 'Late'

            ELSE 'Unknown'
        END AS delivery_status

    FROM staging.orders

    WHERE order_status = 'delivered'
)

SELECT
    d.delivery_status,

    AVG(r.review_score) AS average_review_score,

    COUNT(DISTINCT r.order_id) AS reviewed_orders

FROM delivery_status d

JOIN staging.order_reviews r
    ON d.order_id = r.order_id

GROUP BY d.delivery_status;

-- Query 14 – Number each customer's orders --

SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp,

    ROW_NUMBER() OVER (
        PARTITION BY c.customer_unique_id
        ORDER BY o.order_purchase_timestamp
    ) AS purchase_number

FROM staging.orders o

JOIN staging.customers c
    ON o.customer_id = c.customer_id

ORDER BY
    c.customer_unique_id,
    purchase_number;

-- Query 15 – First-time vs repeat orders --

WITH numbered_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY
                o.order_purchase_timestamp,
                o.order_id
        ) AS purchase_number

    FROM staging.orders o

    JOIN staging.customers c
        ON o.customer_id = c.customer_id
)

SELECT
    CASE
        WHEN purchase_number = 1
        THEN 'First Order'
        ELSE 'Repeat Order'
    END AS order_type,

    COUNT(*) AS total_orders

FROM numbered_orders

GROUP BY order_type;