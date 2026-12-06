-- Query 1: How many orders are there? --

select count(*) as total_orders
from raw.orders;

-- Query 2: What are the different order statuses? --

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM raw.orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- What proportion of orders has been delivered? --

SELECT
    COUNT(CASE WHEN order_status = 'delivered' THEN 1 END) AS delivered_orders,
    COUNT(*) AS total_orders,
    (COUNT(CASE WHEN order_status = 'delivered' THEN 1 END) * 1.0 / COUNT(*) * 1.0) AS delivery_proportion
FROM raw.orders;

-- Query 3: When did the orders happen? --

SELECT
    MIN(order_purchase_timestamp) AS first_order,
    MAX(order_purchase_timestamp) AS last_order
FROM raw.orders;

-- Query 4: How many orders were placed each month? --

SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders
FROM raw.orders
GROUP BY order_month
ORDER BY order_month;

-- Query 5: How many unique customers do we have? --

select 
    COUNT(DISTINCT customer_unique_id)
        AS unique_customers
from raw.customers;
	
-- Query 6: Which states have the most customers? --

SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM raw.customers
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;

--Query 7: Which cities have the most customers?--

SELECT
    customer_city,
    customer_state,
    COUNT(*) AS total_customers
FROM raw.customers
GROUP BY
    customer_city,
    customer_state
ORDER BY total_customers DESC
LIMIT 10;

-- Query 8: How many products are there? --

SELECT COUNT(*) AS total_products
FROM raw.products;

-- Query 9: What are the top product categories by number of items sold? --

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price::numeric), 2) AS total_revenue
FROM raw.order_items oi
JOIN raw.products p
    ON oi.product_id = p.product_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- Query 11: What are the most expensive products? --

SELECT
    product_id,
    price::numeric AS price,
    freight_value::numeric AS freight
FROM raw.order_items
ORDER BY price::numeric DESC
LIMIT 10;

-- Query 12: Which payment methods are most common? --   

SELECT
    payment_type,
    COUNT(*) AS payment_records,
    SUM(payment_value::numeric) AS total_payment
FROM raw.order_payments
GROUP BY payment_type
ORDER BY total_payment DESC;

-- Query 13: What is the average payment value? --

SELECT
    AVG(payment_value::numeric)
        AS average_payment_value
FROM raw.order_payments;

-- Query 14: How many installments do customers use? --

SELECT
    payment_installments::integer AS installments,
    COUNT(*) AS payment_records
FROM raw.order_payments
GROUP BY payment_installments::integer
ORDER BY installments;

-- Query 15: What is the distribution of review scores? --

SELECT
    review_score::integer AS score,
    COUNT(*) AS total_reviews
FROM raw.order_reviews
GROUP BY review_score::integer
ORDER BY score;

-- Query 16: What is the average review score? --

SELECT
    AVG(review_score::integer) AS average_review_score
FROM raw.order_reviews;

-- Query 17: Which orders have the lowest review scores? --

SELECT
    order_id,
    review_score::integer AS score,
    review_comment_title,
    review_comment_message
FROM raw.order_reviews
WHERE review_score::integer = 1
ORDER BY order_id;

-- Query 18: How long does delivery take on average? --

SELECT
    AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 3600) AS average_delivery_time_hours

FROM raw.orders
WHERE order_delivered_customer_date IS NOT NULL;

-- Query 19: How many orders arrived late? --

SELECT
    COUNT(*) AS late_orders
FROM raw.orders
WHERE order_delivered_customer_date > order_estimated_delivery_date;

-- Query 20: What is the average delay for late orders? --

SELECT
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                > order_estimated_delivery_date
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS late_delivery_percentage
FROM raw.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- Query 21: Which states generate the most orders? --

SELECT
    c.customer_state,
    COUNT(*) AS total_orders
FROM raw.orders o
JOIN raw.customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC
LIMIT 10;

-- Query 22: What is the order count by customer city? -- 

SELECT
    customer_city,
    customer_state,
    COUNT(*) AS total_orders
FROM raw.orders
GROUP BY
    customer_city,
    customer_state  
ORDER BY total_orders DESC
LIMIT 10;

-- Query 23: Which product categories have the highest average review scores? --

SELECT
    p.product_category_name,
    AVG(r.review_score::integer) AS average_review_score
FROM raw.products p
JOIN raw.order_items oi ON p.product_id = oi.product_id
JOIN raw.order_reviews r ON oi.order_id = r.order_id
GROUP BY p.product_category_name
ORDER BY average_review_score DESC
LIMIT 10;

-- 1. Find the top 10 sellers by total merchandise revenue. --

SELECT
    s.seller_id,
    SUM(oi.price::numeric * oi.order_item_id) AS total_revenue
FROM raw.sellers s
JOIN raw.order_items oi ON s.seller_id = oi.seller_id
GROUP BY s.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- 2. Calculate the number of repeat customers who placed more than one order. --

SELECT
    COUNT(DISTINCT customer_unique_id) AS repeat_customers
FROM raw.orders
GROUP BY customer_unique_id
HAVING COUNT(order_id) > 1;

-- 3. Find the top 10 product categories by average item price. --

SELECT
    p.product_category_name,
    AVG(oi.price::numeric) AS average_item_price
FROM raw.products p
JOIN raw.order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY average_item_price DESC
LIMIT 10;

-- 4. Calculate monthly delivered orders and monthly late-delivery counts. --

SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    COUNT(*) FILTER (WHERE order_status = 'delivered') AS delivered_orders,
    COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) AS late_deliveries
FROM raw.orders
GROUP BY order_month
ORDER BY order_month;

-- 5. Find the average review score for late and on-time delivered orders. --

SELECT
    CASE
        WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Late'
        ELSE 'On-Time'
    END AS delivery_status,
    AVG(r.review_score::integer) AS average_review_score
FROM raw.orders o
JOIN raw.order_reviews r ON o.order_id = r.order_id
GROUP BY delivery_status
ORDER BY delivery_status;

