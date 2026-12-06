
-- =====================================================
-- PHASE 3: CREATE CLEAN STAGING TABLES
-- =====================================================

-- Recreate staging tables safely
DROP TABLE IF EXISTS staging.order_items;
DROP TABLE IF EXISTS staging.order_payments;
DROP TABLE IF EXISTS staging.order_reviews;
DROP TABLE IF EXISTS staging.orders;
DROP TABLE IF EXISTS staging.customers;
DROP TABLE IF EXISTS staging.products;
DROP TABLE IF EXISTS staging.sellers;
DROP TABLE IF EXISTS staging.geolocation;
DROP TABLE IF EXISTS staging.category_translation;


-- =====================================================
-- 1. CUSTOMERS
-- =====================================================

CREATE TABLE staging.customers AS
SELECT
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
    NULLIF(TRIM(customer_zip_code_prefix), '')::integer
        AS customer_zip_code_prefix,
    NULLIF(TRIM(customer_city), '') AS customer_city,
    NULLIF(TRIM(customer_state), '') AS customer_state
FROM raw.customers;


-- =====================================================
-- 2. ORDERS
-- =====================================================

CREATE TABLE staging.orders AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(order_status), '') AS order_status,

    NULLIF(TRIM(order_purchase_timestamp), '')::timestamp
        AS order_purchase_timestamp,

    NULLIF(TRIM(order_approved_at), '')::timestamp
        AS order_approved_at,

    NULLIF(TRIM(order_delivered_carrier_date), '')::timestamp
        AS order_delivered_carrier_date,

    NULLIF(TRIM(order_delivered_customer_date), '')::timestamp
        AS order_delivered_customer_date,

    NULLIF(TRIM(order_estimated_delivery_date), '')::timestamp
        AS order_estimated_delivery_date

FROM raw.orders;


-- =====================================================
-- 3. ORDER ITEMS
-- =====================================================

CREATE TABLE staging.order_items AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(order_item_id), '')::integer AS order_item_id,
    NULLIF(TRIM(product_id), '') AS product_id,
    NULLIF(TRIM(seller_id), '') AS seller_id,

    NULLIF(TRIM(shipping_limit_date), '')::timestamp
        AS shipping_limit_date,

    NULLIF(TRIM(price), '')::numeric(12,2) AS price,
    NULLIF(TRIM(freight_value), '')::numeric(12,2)
        AS freight_value

FROM raw.order_items;


-- =====================================================
-- 4. ORDER PAYMENTS
-- =====================================================

CREATE TABLE staging.order_payments AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(payment_sequential), '')::integer
        AS payment_sequential,

    NULLIF(TRIM(payment_type), '') AS payment_type,

    NULLIF(TRIM(payment_installments), '')::integer
        AS payment_installments,

    NULLIF(TRIM(payment_value), '')::numeric(12,2)
        AS payment_value

FROM raw.order_payments;


-- =====================================================
-- 5. ORDER REVIEWS
-- =====================================================

CREATE TABLE staging.order_reviews AS
SELECT
    NULLIF(TRIM(review_id), '') AS review_id,
    NULLIF(TRIM(order_id), '') AS order_id,

    NULLIF(TRIM(review_score), '')::integer
        AS review_score,

    NULLIF(TRIM(review_comment_title), '')
        AS review_comment_title,

    NULLIF(TRIM(review_comment_message), '')
        AS review_comment_message,

    NULLIF(TRIM(review_creation_date), '')::timestamp
        AS review_creation_date,

    NULLIF(TRIM(review_answer_timestamp), '')::timestamp
        AS review_answer_timestamp

FROM raw.order_reviews;


-- =====================================================
-- 6. PRODUCTS
-- =====================================================

CREATE TABLE staging.products AS
SELECT
    NULLIF(TRIM(product_id), '') AS product_id,

    NULLIF(TRIM(product_category_name), '')
        AS product_category_name,

    NULLIF(TRIM(product_name_length), '')::integer
        AS product_name_length,

    NULLIF(TRIM(product_description_length), '')::integer
        AS product_description_length,

    NULLIF(TRIM(product_photos_qty), '')::integer
        AS product_photos_qty,

    NULLIF(TRIM(product_weight_g), '')::integer
        AS product_weight_g,

    NULLIF(TRIM(product_length_cm), '')::integer
        AS product_length_cm,

    NULLIF(TRIM(product_height_cm), '')::integer
        AS product_height_cm,

    NULLIF(TRIM(product_width_cm), '')::integer
        AS product_width_cm

FROM raw.products;


-- =====================================================
-- 7. SELLERS
-- =====================================================

CREATE TABLE staging.sellers AS
SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,

    NULLIF(TRIM(seller_zip_code_prefix), '')::integer
        AS seller_zip_code_prefix,

    NULLIF(TRIM(seller_city), '') AS seller_city,
    NULLIF(TRIM(seller_state), '') AS seller_state

FROM raw.sellers;


-- =====================================================
-- 8. GEOLOCATION
-- =====================================================

CREATE TABLE staging.geolocation AS
SELECT
    NULLIF(TRIM(geolocation_zip_code_prefix), '')::integer
        AS geolocation_zip_code_prefix,

    NULLIF(TRIM(geolocation_lat), '')::numeric
        AS geolocation_lat,

    NULLIF(TRIM(geolocation_lng), '')::numeric
        AS geolocation_lng,

    NULLIF(TRIM(geolocation_city), '') AS geolocation_city,
    NULLIF(TRIM(geolocation_state), '') AS geolocation_state

FROM raw.geolocation;


-- =====================================================
-- 9. CATEGORY TRANSLATION
-- =====================================================

CREATE TABLE staging.category_translation AS
SELECT
    NULLIF(TRIM(product_category_name), '')
        AS product_category_name,

    NULLIF(TRIM(product_category_name_english), '')
        AS product_category_name_english

FROM raw.category_translation;

-- Compare row counts --

SELECT 'customers' AS table_name,
       (SELECT COUNT(*) FROM raw.customers) AS raw_rows,
       (SELECT COUNT(*) FROM staging.customers) AS staging_rows

UNION ALL

SELECT 'orders',
       (SELECT COUNT(*) FROM raw.orders),
       (SELECT COUNT(*) FROM staging.orders)

UNION ALL

SELECT 'order_items',
       (SELECT COUNT(*) FROM raw.order_items),
       (SELECT COUNT(*) FROM staging.order_items)

UNION ALL

SELECT 'order_payments',
       (SELECT COUNT(*) FROM raw.order_payments),
       (SELECT COUNT(*) FROM staging.order_payments)

UNION ALL

SELECT 'order_reviews',
       (SELECT COUNT(*) FROM raw.order_reviews),
       (SELECT COUNT(*) FROM staging.order_reviews)

UNION ALL

SELECT 'products',
       (SELECT COUNT(*) FROM raw.products),
       (SELECT COUNT(*) FROM staging.products)

UNION ALL

SELECT 'sellers',
       (SELECT COUNT(*) FROM raw.sellers),
       (SELECT COUNT(*) FROM staging.sellers)

UNION ALL

SELECT 'geolocation',
       (SELECT COUNT(*) FROM raw.geolocation),
       (SELECT COUNT(*) FROM staging.geolocation)

UNION ALL

SELECT 'category_translation',
       (SELECT COUNT(*) FROM raw.category_translation),
       (SELECT COUNT(*) FROM staging.category_translation);

-- Check missing values after transformation --

SELECT
    COUNT(*) AS total_orders,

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

FROM staging.orders;

-- Check invalid review scores --

SELECT *
FROM staging.order_reviews
WHERE review_score NOT BETWEEN 1 AND 5
   OR review_score IS NULL;

-- Check negative prices and freight --

SELECT *
FROM staging.order_items
WHERE price < 0
   OR freight_value < 0;

-- Check delivery date consistency --

SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM staging.orders
WHERE order_delivered_customer_date
      < order_purchase_timestamp;

-- Check orders without customers --

SELECT
    o.order_id,
    o.customer_id
FROM staging.orders o
LEFT JOIN staging.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Check order items without orders --

SELECT
    oi.order_id
FROM staging.order_items oi
LEFT JOIN staging.orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Check products and sellers --

SELECT
    oi.product_id
FROM staging.order_items oi
LEFT JOIN staging.products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Order items with missing sellers
SELECT
    oi.seller_id
FROM staging.order_items oi
LEFT JOIN staging.sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;




