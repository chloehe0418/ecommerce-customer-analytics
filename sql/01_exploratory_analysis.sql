-- ============================================================
-- Exploratory Business Analysis
-- ============================================================
-- Purpose:
-- Explore overall business performance, sales trends, and
-- customer purchasing behavior before building the analytical
-- views used in Tableau.
--
-- Analysis period: Dec 2009 - Nov 2011
-- Source table: online_retail
-- ============================================================


-- ------------------------------------------------------------
-- 1. Overall Business Performance
-- ------------------------------------------------------------
-- Calculates core business metrics using completed months only.
--
-- Net Revenue = Normal Sale revenue + Cancellation revenue
-- Orders      = Distinct Normal Sale invoices
-- Net AOV     = Net Revenue / Normal Sale Order Count
-- ------------------------------------------------------------

SELECT
    ROUND(
        SUM(revenue) FILTER (
            WHERE transaction_type = 'Normal Sale'
        ),
        2
    ) AS gross_revenue,

    ROUND(
        COALESCE(
            SUM(revenue) FILTER (
                WHERE transaction_type = 'Cancellation'
            ),
            0
        ),
        2
    ) AS cancelled_revenue,

    ROUND(
        COALESCE(
            SUM(revenue) FILTER (
                WHERE transaction_type = 'Normal Sale'
            ),
            0
        )
        +
        COALESCE(
            SUM(revenue) FILTER (
                WHERE transaction_type = 'Cancellation'
            ),
            0
        ),
        2
    ) AS net_revenue,

    COUNT(DISTINCT invoice) FILTER (
        WHERE transaction_type = 'Normal Sale'
    ) AS order_count,

    SUM(quantity) FILTER (
        WHERE transaction_type = 'Normal Sale'
    ) AS units_sold,

    ROUND(
        (
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Normal Sale'
                ),
                0
            )
            +
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Cancellation'
                ),
                0
            )
        )
        /
        NULLIF(
            COUNT(DISTINCT invoice) FILTER (
                WHERE transaction_type = 'Normal Sale'
            ),
            0
        ),
        2
    ) AS net_aov

FROM online_retail

WHERE invoice_date < TIMESTAMP '2011-12-01';


-- ------------------------------------------------------------
-- 2. Monthly Performance Trend
-- ------------------------------------------------------------
-- Tracks net revenue, order volume, and Net AOV by month.
-- ------------------------------------------------------------

SELECT
    DATE_TRUNC('month', invoice_date)::DATE AS month,

    ROUND(
        COALESCE(
            SUM(revenue) FILTER (
                WHERE transaction_type = 'Normal Sale'
            ),
            0
        )
        +
        COALESCE(
            SUM(revenue) FILTER (
                WHERE transaction_type = 'Cancellation'
            ),
            0
        ),
        2
    ) AS net_revenue,

    COUNT(DISTINCT invoice) FILTER (
        WHERE transaction_type = 'Normal Sale'
    ) AS order_count,

    ROUND(
        (
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Normal Sale'
                ),
                0
            )
            +
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Cancellation'
                ),
                0
            )
        )
        /
        NULLIF(
            COUNT(DISTINCT invoice) FILTER (
                WHERE transaction_type = 'Normal Sale'
            ),
            0
        ),
        2
    ) AS net_aov

FROM online_retail

WHERE invoice_date < TIMESTAMP '2011-12-01'

GROUP BY DATE_TRUNC('month', invoice_date)

ORDER BY month;


-- ------------------------------------------------------------
-- 3. Year-over-Year Monthly Revenue Growth
-- ------------------------------------------------------------
-- Compares equivalent months in 2010 and 2011.
-- December is excluded because Dec 2011 is incomplete.
-- ------------------------------------------------------------

WITH monthly_revenue AS (
    SELECT
        EXTRACT(YEAR FROM invoice_date)::INTEGER AS year,
        EXTRACT(MONTH FROM invoice_date)::INTEGER AS month,

        ROUND(
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Normal Sale'
                ),
                0
            )
            +
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Cancellation'
                ),
                0
            ),
            2
        ) AS net_revenue

    FROM online_retail

    WHERE invoice_date < TIMESTAMP '2011-12-01'

    GROUP BY
        EXTRACT(YEAR FROM invoice_date),
        EXTRACT(MONTH FROM invoice_date)
),

yoy_comparison AS (
    SELECT
        year,
        month,
        net_revenue,

        LAG(net_revenue) OVER (
            PARTITION BY month
            ORDER BY year
        ) AS previous_year_revenue

    FROM monthly_revenue
)

SELECT
    month,
    net_revenue AS revenue_2011,
    previous_year_revenue AS revenue_2010,

    ROUND(
        100.0
        * (net_revenue - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0),
        2
    ) AS yoy_growth_pct

FROM yoy_comparison

WHERE year = 2011

ORDER BY month;


-- ------------------------------------------------------------
-- 4. Customer-Level Performance
-- ------------------------------------------------------------
-- Evaluates purchasing behavior among identified customers.
-- Revenue here represents Normal Sale purchase value because
-- the analysis focuses on customer purchasing behavior.
-- ------------------------------------------------------------

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers,

    COUNT(DISTINCT invoice) AS order_count,

    ROUND(
        SUM(revenue),
        2
    ) AS customer_purchase_revenue,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT invoice), 0),
        2
    ) AS gross_aov,

    ROUND(
        SUM(revenue)
        / NULLIF(COUNT(DISTINCT customer_id), 0),
        2
    ) AS avg_revenue_per_customer

FROM online_retail

WHERE transaction_type = 'Normal Sale'
  AND has_customer_id = TRUE
  AND invoice_date < TIMESTAMP '2011-12-01';


-- ------------------------------------------------------------
-- 5. One-Time vs Repeat Customers
-- ------------------------------------------------------------

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice) AS order_count,
        SUM(revenue) AS customer_revenue

    FROM online_retail

    WHERE transaction_type = 'Normal Sale'
      AND has_customer_id = TRUE
      AND invoice_date < TIMESTAMP '2011-12-01'

    GROUP BY customer_id
)

SELECT
    COUNT(*) FILTER (
        WHERE order_count = 1
    ) AS one_time_customers,

    COUNT(*) FILTER (
        WHERE order_count > 1
    ) AS repeat_customers,

    ROUND(
        100.0
        * COUNT(*) FILTER (WHERE order_count > 1)
        / COUNT(*),
        2
    ) AS repeat_customer_pct,

    ROUND(
        SUM(customer_revenue) FILTER (
            WHERE order_count = 1
        ),
        2
    ) AS one_time_customer_revenue,

    ROUND(
        SUM(customer_revenue) FILTER (
            WHERE order_count > 1
        ),
        2
    ) AS repeat_customer_revenue,

    ROUND(
        100.0
        * SUM(customer_revenue) FILTER (
            WHERE order_count > 1
        )
        / NULLIF(SUM(customer_revenue), 0),
        2
    ) AS repeat_customer_revenue_pct

FROM customer_orders;


-- ------------------------------------------------------------
-- 6. Customer Revenue Concentration
-- ------------------------------------------------------------
-- Measures the share of customer purchase revenue generated
-- by the highest-value customer decile.
-- ------------------------------------------------------------

WITH customer_summary AS (
    SELECT
        customer_id,
        SUM(revenue) AS customer_revenue

    FROM online_retail

    WHERE transaction_type = 'Normal Sale'
      AND has_customer_id = TRUE
      AND invoice_date < TIMESTAMP '2011-12-01'

    GROUP BY customer_id
),

customer_decile AS (
    SELECT
        *,
        NTILE(10) OVER (
            ORDER BY customer_revenue DESC
        ) AS revenue_decile

    FROM customer_summary
)

SELECT
    ROUND(
        100.0
        * SUM(customer_revenue) FILTER (
            WHERE revenue_decile = 1
        )
        / NULLIF(SUM(customer_revenue), 0),
        2
    ) AS top_10_pct_customer_revenue_share

FROM customer_decile;