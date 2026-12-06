# E-Commerce Business Intelligence & Customer Analytics

A data analytics project using **PostgreSQL and Power BI** to explore Brazilian e-commerce transactions, analyze business performance, and uncover customer and delivery insights using the Brazilian Olist e-commerce dataset.

## Project Overview

This project transforms raw e-commerce data into an analytical data model and interactive Power BI dashboards.

The goal is to understand business performance through sales, customer behavior, product categories, and delivery analysis. PostgreSQL is used for data cleaning, transformation, data modeling, and analytical queries, while Power BI is used to visualize the results and communicate business insights.

### Key Results

| KPI | Result |
|---|---:|
| Total Revenue | $13.22M |
| Total Orders | 96K |
| Average Order Value (AOV) | $137.04 |
| Total Customers | 93K |

*Results reflect the completed project's analysis snapshot.*

## Technologies Used

- **PostgreSQL** – Data cleaning, transformation, analytical SQL, and dimensional modeling.
- **Power BI** – Interactive dashboards, data visualization, and DAX measures.
- **SQL** – Exploratory analysis, aggregations, business metrics, and analytical queries.
- **Git & GitHub** – Version control and project documentation.

## Dataset

The project uses the **Brazilian E-Commerce Public Dataset by Olist**, which contains information about orders, customers, products, sellers, payments, reviews, and deliveries.

The dataset supports analysis of:

- Customer purchasing behavior
- Sales and revenue performance
- Product category performance
- Geographic sales distribution
- Order delivery performance
- Customer and order trends

## Data Preparation & Modeling

PostgreSQL was used to prepare the raw dataset for analysis.

The main workflow included:

1. Inspecting the source tables and understanding their relationships.
2. Cleaning and preparing the data for analytical queries.
3. Joining relevant order, customer, and order-item information.
4. Calculating business metrics using SQL.
5. Building a dimensional model for Power BI.

### Data Warehouse – Star Schema

The analytical model uses a star schema to organize sales data and support reporting.

**Fact table**
- `analytics.fact_sales` – Stores sales-related transactional information.

**Dimension tables**
- `analytics.dim_customers` – Customer information.
- `analytics.dim_products` – Product information.
- `analytics.dim_date` – Date-related attributes for time-based analysis.

This structure makes it easier to analyze sales across customers, products, and time.

## SQL Analysis

SQL was used throughout the project for data preparation and business analysis.

The main SQL scripts are organized as follows:

| SQL Script | Purpose |
|---|---|
| `data_cleaning.sql` | Prepare and clean source data |
| `exploratory_analysis.sql` | Explore the dataset and understand business patterns |
| `advanced_analytics.sql` | Perform deeper business analysis |
| `star_schema.sql` | Create the analytical data model |
| `order_metrics.sql` | Calculate order and sales metrics |

## Power BI Dashboards

The final analytical results are presented through three interactive dashboard pages.

### 1. Executive Overview

Provides a high-level overview of e-commerce business performance.

Key elements:
- Total revenue
- Total orders
- Average order value
- Total customers
- Monthly revenue trends
- Revenue by state
- Revenue by product category
- Year, month, state, and category filters

![Executive Overview](screenshots/executive_overview.png)

### 2. Customer Analytics

Focuses on customer distribution and purchasing behavior.

Key elements:
- Customer-related KPIs
- Customer distribution analysis
- Customer purchasing patterns
- Customer-level analysis and comparisons

![Customer Analytics](screenshots/customer_analytics.png)

### 3. Delivery Analysis

Examines order delivery performance and customer experience.

Key elements:
- Delivery performance analysis
- Delivery time analysis
- Review-related analysis
- Order delivery trends

![Delivery Analysis](screenshots/delivery_analysis.png)

## Key Business Analysis Areas

The project explores several important business questions:

**Sales Performance**
- How much revenue does the business generate?
- How do sales change over time?
- Which product categories contribute the most revenue?
- Which states generate the most sales?

**Customer Analytics**
- How many customers purchase from the platform?
- What does customer purchasing behavior look like?
- How much revenue is generated per order on average?
- How can customer activity be compared?

**Delivery Performance**
- How well are orders being delivered?
- How long does delivery take?
- How are delivery experiences related to customer reviews?

## Project Structure

```text
ecommerce-business-intelligence/
│
├── README.md
│
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_raw_table.sql
│   ├── 03_data_exploration.sql
│   ├── 04_data_quality_checks.sql
│   ├── 05_staging_tables.sql
│   ├── 06_advanced_sql_analytics.sql
│   ├── 07_create_star_schema.sql
│   └── 08_create_customer_rfm.sql[cite: 2]
│
├── powerbi/
│   └── ecommerce_analytics.pbix
│
├── screenshots/
│   ├── executive_overview.png
│   ├── customer_analytics.png
│   └── delivery_analysis.png
│
└── docs/
    └── business_insights.md
```

## How to Explore the Project

1. Clone this repository.
2. Download and prepare the Brazilian Olist dataset.
3. Import the source data into PostgreSQL.
4. Execute the SQL scripts in the appropriate order to clean, transform, and model the data.
5. Open `powerbi/ecommerce_analytics.pbix` in Power BI Desktop.
6. Configure the PostgreSQL connection if prompted.
7. Explore the three dashboard pages.

## Lesson Learned

Through this project, I gained practical experience in:

- Working with relational databases and PostgreSQL.
- Writing SQL queries for data cleaning and exploratory analysis.
- Applying joins, aggregations, and analytical functions.
- Designing a star schema for business intelligence.
- Creating DAX measures and interactive Power BI dashboards.
- Translating data analysis into business-oriented insights.
- Building an end-to-end analytics workflow from raw data to visualization.

## Future Improvements

Potential extensions include:

- More advance on RFM (Recency, Frequency, Monetary) customer segmentation.
- More advanced customer retention and repeat-purchase analysis.
- Deeper delivery performance analysis.
- Additional business metrics and dashboard enhancements.

---

**Project:** E-Commerce Business Intelligence & Customer Analytics  
**Tools:** PostgreSQL | SQL | Power BI  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist
