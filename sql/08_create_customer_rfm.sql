-- create analytics.customer_rfm --


CREATE OR REPLACE VIEW analytics.customer_rfm AS

WITH order_level AS (
    SELECT
        f.customer_key,
        c.customer_unique_id,
        f.order_id,
        MAX(d.full_date) AS purchase_date,
        SUM(f.price) AS order_value

    FROM analytics.fact_sales f

    JOIN analytics.dim_customers c
        ON f.customer_key = c.customer_key

    JOIN analytics.dim_date d
        ON f.order_date_key = d.date_key

    WHERE f.order_status = 'delivered'

    GROUP BY
        f.customer_key,
        c.customer_unique_id,
        f.order_id
),

customer_metrics AS (
    SELECT
        customer_key,
        customer_unique_id,

        MAX(purchase_date) AS last_purchase_date,

        COUNT(DISTINCT order_id) AS frequency,

        SUM(order_value) AS monetary

    FROM order_level

    GROUP BY
        customer_key,
        customer_unique_id
),

rfm_base AS (
    SELECT
        *,

        (SELECT MAX(purchase_date)
         FROM order_level) - last_purchase_date
            AS recency_days

    FROM customer_metrics
),

rfm_scores AS (
    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY recency_days ASC
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score

    FROM rfm_base
)

SELECT
    customer_key,
    customer_unique_id,
    last_purchase_date,
    recency_days,
    frequency,
    monetary,

    r_score,
    f_score,
    m_score,

    CONCAT(
        r_score,
        f_score,
        m_score
    ) AS rfm_score,

    CASE

        WHEN r_score >= 4
         AND f_score >= 4
         AND m_score >= 4
            THEN 'Champions'

        WHEN r_score >= 3
         AND f_score >= 4
            THEN 'Loyal Customers'

        WHEN r_score = 5
         AND f_score <= 2
            THEN 'New Customers'

        WHEN r_score <= 2
         AND f_score >= 3
            THEN 'At Risk'

        WHEN m_score = 5
            THEN 'Big Spenders'

        ELSE 'Others'

    END AS customer_segment

FROM rfm_scores;

-- Verify RFM view --


SELECT *
FROM analytics.customer_rfm
LIMIT 20;

-- check distribution --


SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(monetary), 2) AS total_revenue,
    ROUND(AVG(recency_days), 2) AS avg_recency,
    ROUND(AVG(frequency), 2) AS avg_frequency

FROM analytics.customer_rfm

GROUP BY customer_segment

ORDER BY customer_count DESC;
