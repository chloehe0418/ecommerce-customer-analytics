# E-Commerce Customer & Sales Analytics

## Project Overview

This project analyzes transactional e-commerce data from December 2009 through November 2011 to uncover patterns in sales performance, customer behavior, product performance, and international markets.

The analysis follows an end-to-end analytics workflow, including data
exploration and cleaning in Python, business analysis and analytical view
development in PostgreSQL, and interactive dashboard development in Tableau.

The project focuses on translating raw transaction data into business insights, including revenue seasonality, customer value concentration,
product revenue distribution, and differences in international market
performance.


## Business Questions

This analysis aims to answer the following business questions:

1. How does revenue performance change over time, and are there recurring seasonal patterns?
2. How do order volume and average order value contribute to changes in revenue?
3. How is customer value distributed, and which customer segments contribute the most revenue?
4. Which products drive merchandise revenue, and how concentrated is revenue across the product portfolio?
5. How do international markets differ in revenue contribution, order volume, and average order value?

## Tools & Technologies

- **Python (Pandas)** — data exploration, validation, cleaning, and feature engineering
- **PostgreSQL** — business analysis, customer segmentation, analytical views, and metric development
- **Tableau** — interactive dashboard development and data visualization
- **Jupyter Notebook** — documented data exploration and cleaning workflow


## Data

The project uses the **Online Retail II** dataset from the UCI Machine Learning Repository, containing transactional data from a UK-based online retailer between December 2009 and December 2011.

The original workbook contains two yearly worksheets with transaction-level information including:

- Invoice and product identifiers
- Product descriptions
- Quantity and unit price
- Transaction timestamps
- Customer identifiers
- Customer country

Because December 2011 contains only partial-month data, the final analysis period was standardized to **December 2009 through November 2011** to ensure consistent month-to-month and year-over-year comparisons.

Raw and processed data files are excluded from this repository. The notebooks document the steps required to transform the original dataset into the analysis-ready dataset.


## Data Pipeline

The project follows an end-to-end analytics workflow:

**Raw Excel Data → Python/Pandas → Cleaned CSV → PostgreSQL → Analytical Views → Tableau Dashboards**

### 1. Data Understanding & Validation
- Inspected both worksheets for schema consistency, date coverage, duplicates, and missing values.
- Investigated unusual quantities, prices, invoice patterns, and transaction types.
- Validated revenue calculations and cross-sheet overlap before combining the data.

### 2. Data Cleaning & Feature Engineering
- Combined the two yearly worksheets while preventing duplicated records in the overlapping period.
- Removed excess exact duplicates.
- Classified transactions into Normal Sale, Cancellation, Accounting Adjustment, Inventory Adjustment, and Zero-Price/Other.
- Created revenue and date-related analytical fields.
- Preserved missing customer identifiers while creating a flag for customer-level analysis.

### 3. SQL Analysis & Analytical Layer
- Loaded the cleaned transaction-level dataset into PostgreSQL.
- Developed core business metrics including Net Revenue, Order Count, and Net AOV.
- Analyzed monthly trends, year-over-year growth, repeat purchasing, and customer revenue concentration.
- Built reusable SQL views for RFM customer segmentation, product performance, and country performance.

### 4. Tableau Visualization
- Connected Tableau to PostgreSQL for dashboard development.
- Built two interactive dashboards covering executive business performance and product/market analysis.
- Added dynamic product ranking, revenue concentration analysis, customer segmentation, and international market comparisons.


## Dashboards

### 1. Business Performance Overview

Provides an executive-level view of overall business performance, including net revenue, order volume, customer activity, average order value, revenue seasonality, and customer segment performance.

![Business Performance Dashboard](images/Business_Performance_Dashboard.png)

### 2. Product & Market Analysis

Explores merchandise performance, product revenue concentration, and differences across international markets. The dashboard includes a dynamic Top N product parameter and a Pareto-style analysis of cumulative product revenue.

![Product & Market Analysis Dashboard](images/Product_Market_Analysis_dashboard.png)


## Key Insights

### Revenue & Seasonality
- Revenue shows strong year-end seasonality, with November representing the peak month in both observed years.
- The November revenue peaks were primarily volume-driven, as order activity also reached its highest levels during the same period.

### Customer Behavior
- Customer value is highly concentrated among repeat and high-value customers.
- RFM segmentation identifies **Champions** as the most economically valuable segment, contributing a disproportionately large share of revenue relative to their share of customers. Champions represent 22.81% of customers but generate 68.75% of customer revenue
- **At Risk** customers represent a meaningful re-engagement opportunity because they combine relatively strong historical purchasing behavior with low recent activity.

### Product Performance
- The Top 10 products account for only **7.62% of merchandise net revenue**, indicating that revenue is not dominated by a small number of individual bestsellers.
- Approximately **21.2% of products generate 80% of merchandise net revenue**, revealing a meaningful long-tail distribution across the product portfolio.
- Cancellation-adjusted Net Revenue provides a more reliable product performance measure than Gross Revenue alone, as some apparent high-performing products were substantially reversed by cancellations.

### International Markets
- The United Kingdom dominates total revenue, while several smaller international markets exhibit distinct purchasing patterns.
- The Netherlands stands out for particularly high average order value, while Germany and France combine lower AOV with substantially higher order volumes.

## Metric Definitions

To ensure consistency across the analysis and dashboards, the following metric definitions are used:

| Metric | Definition |
|---|---|
| **Gross Revenue** | Revenue generated from transactions classified as Normal Sales |
| **Cancelled Revenue** | Revenue associated with cancellation transactions; values are recorded as negative revenue |
| **Net Revenue** | Gross Revenue + Cancelled Revenue |
| **Order Count** | Number of distinct invoices classified as Normal Sales |
| **Net AOV** | Net Revenue ÷ Normal Sale Order Count |
| **Unique Customers** | Number of distinct identified customers with Normal Sale transactions |

Unless otherwise specified, revenue metrics presented in the Tableau dashboards refer to **Net Revenue**.

Customer RFM analysis uses Normal Sale transactions to measure purchasing behavior, with Monetary Value representing customers' gross purchase value before cancellations.


## Repository Structure

```text
ecommerce-customer-analytics/
│
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   └── 02_data_cleaning.ipynb
│
├── sql/
│   ├── 01_exploratory_analysis.sql
│   ├── 02_customer_rfm.sql
│   ├── 03_product_performance.sql
│   └── 04_country_performance.sql
│
├── tableau/
│   └── ecommerce_customer_analytics.twbx
│
├── images/
│   ├── Business_Performance_Dashboard.png
│   └── Product_Market_Analysis_dashboard.png
│
├── data/
│   ├── raw/
│   └── processed/
│
├── .gitignore
└── README.md

```
## Data Source

**Online Retail II**  
UCI Machine Learning Repository

The dataset contains transactional records from a UK-based non-store online retailer covering December 2009 through December 2011. The final analysis excludes the incomplete December 2011 period and therefore covers **December 2009 through November 2011**.