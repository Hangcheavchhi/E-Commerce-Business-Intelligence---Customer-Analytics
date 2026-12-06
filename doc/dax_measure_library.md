- Average Review Score

Average Review Score =
AVERAGE(
    'analytics fact_order_metrics'[average_review_score]
)

- This measure calculates the average order-level review score. 

- On-Time Delivery Rate

- Measure 1: On-Time Delivered Orders


On-Time Delivered Orders =
CALCULATE(
    DISTINCTCOUNT(
        'analytics fact_order_metrics'[order_id]
    ),
    'analytics fact_order_metrics'[order_status] = "delivered",
    'analytics fact_order_metrics'[delivered_on_time] = TRUE()
)

- Measure 2: Delivered Orders with Delivery Dates


Delivered Orders with Delivery Dates =
CALCULATE(
    DISTINCTCOUNT(
        'analytics fact_order_metrics'[order_id]
    ),
    'analytics fact_order_metrics'[order_status] = "delivered",
    NOT ISBLANK(
        'analytics fact_order_metrics'[order_delivered_customer_date]
    ),
    NOT ISBLANK(
        'analytics fact_order_metrics'[order_estimated_delivery_date]
    )
)

- Measure 3: On-Time Delivery Rate


On-Time Delivery Rate =
DIVIDE(
    [On-Time Delivered Orders],
    [Delivered Orders with Delivery Dates]
)

- This show the percentage of delivered orders arrived on or before the estimated delivery date.

- Repeat Customer Rate

- create a measure to count repeat customers.


Repeat Customers =
COUNTROWS(
    FILTER(
        VALUES(
            'analytics dim_customers'[customer_key]
        ),
        CALCULATE(
            DISTINCTCOUNT(
                'analytics fact_sales'[order_id]
            ),
            'analytics fact_sales'[order_status] = "delivered"
        ) > 1
    )
)

Getting the list of customers.

Calculating each customer's distinct delivered orders.

Keeping customers with more than one order.

Counting those customers.


Repeat Customer Rate =
DIVIDE(
    [Repeat Customers],
    [Total Customers]
)

- Revenue Growth

- Revenue growth helps us understand whether the business is improving over time.

- Measure 1: Previous Month Revenue


Previous Month Revenue =
CALCULATE(
    [Total Revenue],
    DATEADD(
        'analytics dim_date'[full_date],
        -1,
        MONTH
    )
)

- This shifts the date context back one month.

- Measure 2: Revenue Growth


Revenue Growth =
DIVIDE(
    [Total Revenue] - [Previous Month Revenue],
    [Previous Month Revenue]
)


