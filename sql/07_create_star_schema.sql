-- Create dim_customers --

CREATE TABLE IF NOT EXISTS analytics.dim_customers (
    customer_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_unique_id TEXT UNIQUE,
    customer_zip_code_prefix INTEGER,
    customer_city TEXT,
    customer_state TEXT
);

-- Create dim_products --

CREATE TABLE IF NOT EXISTS analytics.dim_products (
    product_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id TEXT UNIQUE,
    product_category_name TEXT,
    product_category_name_english TEXT,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

-- Create dim_sellers --

CREATE TABLE IF NOT EXISTS analytics.dim_sellers (
    seller_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id TEXT UNIQUE,
    seller_zip_code_prefix INTEGER,
    seller_city TEXT,
    seller_state TEXT
);

-- Create dim_date --

CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    month_name TEXT,
    day INTEGER,
    day_of_week INTEGER,
    day_name TEXT,
    is_weekend BOOLEAN
);

-- Create fact_sales --

CREATE TABLE IF NOT EXISTS analytics.fact_sales (
    sales_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    order_id TEXT,
    order_item_id INTEGER,

    customer_key INTEGER,
    product_key INTEGER,
    seller_key INTEGER,
    order_date_key INTEGER,

    price NUMERIC(12,2),
    freight_value NUMERIC(12,2),
    quantity INTEGER DEFAULT 1,

    FOREIGN KEY (customer_key)
        REFERENCES analytics.dim_customers(customer_key),

    FOREIGN KEY (product_key)
        REFERENCES analytics.dim_products(product_key),

    FOREIGN KEY (seller_key)
        REFERENCES analytics.dim_sellers(seller_key),

    FOREIGN KEY (order_date_key)
        REFERENCES analytics.dim_date(date_key),

    UNIQUE (order_id, order_item_id)
);

-- Prepare the tables for a reload --

TRUNCATE TABLE
    analytics.fact_sales,
    analytics.dim_customers,
    analytics.dim_products,
    analytics.dim_sellers,
    analytics.dim_date
RESTART IDENTITY;

-- Load customers --

INSERT INTO analytics.dim_customers (
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT DISTINCT ON (customer_unique_id)
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM staging.customers
WHERE customer_unique_id IS NOT NULL
ORDER BY
    customer_unique_id,
    customer_id;

-- Load products --

INSERT INTO analytics.dim_products (
    product_id,
    product_category_name,
    product_category_name_english,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    p.product_id,
    p.product_category_name,
    ct.product_category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM staging.products p
LEFT JOIN staging.category_translation ct
    ON p.product_category_name
       = ct.product_category_name;

-- Load sellers --

INSERT INTO analytics.dim_sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM staging.sellers;

-- Load the date dimension --

INSERT INTO analytics.dim_date (
    date_key,
    full_date,
    year,
    quarter,
    month,
    month_name,
    day,
    day_of_week,
    day_name,
    is_weekend
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::integer AS date_key,
    d::date AS full_date,
    EXTRACT(YEAR FROM d)::integer,
    EXTRACT(QUARTER FROM d)::integer,
    EXTRACT(MONTH FROM d)::integer,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(DAY FROM d)::integer,
    EXTRACT(ISODOW FROM d)::integer,
    TO_CHAR(d, 'FMDay'),
    EXTRACT(ISODOW FROM d) IN (6, 7)

FROM GENERATE_SERIES(
    (
        SELECT MIN(order_purchase_timestamp)::date
        FROM staging.orders
    ),
    (
        SELECT MAX(order_purchase_timestamp)::date
        FROM staging.orders
    ),
    INTERVAL '1 day'
) AS d;

-- Load the fact table--

ALTER TABLE analytics.fact_sales
ADD COLUMN IF NOT EXISTS order_status TEXT; -- first add the column to the fact_sales table

INSERT INTO analytics.fact_sales (
    order_id,
    order_item_id,
    customer_key,
    product_key,
    seller_key,
    order_date_key,
    price,
    freight_value,
    quantity,
    order_status
)
SELECT
    oi.order_id,
    oi.order_item_id,

    dc.customer_key,
    dp.product_key,
    ds.seller_key,

    TO_CHAR(
        o.order_purchase_timestamp::date,
        'YYYYMMDD'
    )::integer AS order_date_key,

    oi.price,
    oi.freight_value,
    1 AS quantity,

    o.order_status

FROM staging.order_items oi

JOIN staging.orders o
    ON oi.order_id = o.order_id

JOIN staging.customers c
    ON o.customer_id = c.customer_id

JOIN analytics.dim_customers dc
    ON c.customer_unique_id
       = dc.customer_unique_id

JOIN analytics.dim_products dp
    ON oi.product_id = dp.product_id

JOIN analytics.dim_sellers ds
    ON oi.seller_id = ds.seller_id;

-- Compare row counts --

SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows
FROM analytics.dim_customers

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM analytics.dim_products

UNION ALL

SELECT
    'sellers',
    COUNT(*)
FROM analytics.dim_sellers

UNION ALL

SELECT
    'dates',
    COUNT(*)
FROM analytics.dim_date

UNION ALL

SELECT
    'fact_sales',
    COUNT(*)
FROM analytics.fact_sales;

-- Check whether any order items were lost --

SELECT
    (SELECT COUNT(*)
     FROM staging.order_items) AS staging_order_items,

    (SELECT COUNT(*)
     FROM analytics.fact_sales) AS fact_sales_rows;

-- Check for duplicate order items --

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrences
FROM analytics.fact_sales
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1;

-- Check the revenue total --

SELECT
    SUM(price) AS fact_revenue
FROM analytics.fact_sales;

