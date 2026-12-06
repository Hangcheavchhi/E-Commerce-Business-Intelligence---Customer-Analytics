- Counts customers included in the RFM analysis. 

Total RFM Customers =
DISTINCTCOUNT(
    customer_rfm[customer_unique_id]
)

- the average number of days since customers last purchased. 


Average Recency =
AVERAGE(
    customer_rfm[recency_days]
)

- the average number of delivered orders per customer. 


Average Frequency =
AVERAGE(
    customer_rfm[frequency]
)

- the average customer spending. 

Average Monetary Value =
AVERAGE(
    customer_rfm[monetary]
)

- total merchandise revenue represented by RFM customers. 

RFM Revenue =
SUM(
    customer_rfm[monetary]
)

