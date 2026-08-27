-- ============================================================
-- Country Performance Analysis
-- ============================================================
-- Purpose:
-- Build country-level sales metrics for geographic market
-- comparison and international market analysis.
--
-- Analysis period: Dec 2009 - Nov 2011
-- Grain: One row per country
--
-- Metrics:
-- Gross Revenue   = Normal Sale revenue
-- Cancelled Revenue = Cancellation revenue (negative)
-- Net Revenue     = Gross Revenue + Cancelled Revenue
-- Order Count     = Distinct Normal Sale invoices
-- Customer Count  = Distinct identified customers with a
--                   Normal Sale
-- Net AOV         = Net Revenue / Normal Sale Order Count
-- ============================================================


-- ------------------------------------------------------------
-- 1. Country Performance View
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_country_performance AS

WITH country_performance AS (
    SELECT
        country,

        ROUND(
            COALESCE(
                SUM(revenue) FILTER (
                    WHERE transaction_type = 'Normal Sale'
                ),
                0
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

        COUNT(DISTINCT invoice)
            FILTER (
                WHERE transaction_type = 'Normal Sale'
            ) AS order_count,

        COUNT(DISTINCT customer_id)
            FILTER (
                WHERE has_customer_id = TRUE
                  AND transaction_type = 'Normal Sale'
            ) AS customer_count

    FROM online_retail

    WHERE invoice_date < TIMESTAMP '2011-12-01'

    GROUP BY country
)

SELECT
    *,

    ROUND(
        100.0 * net_revenue
        / NULLIF(SUM(net_revenue) OVER (), 0),
        2
    ) AS revenue_share,

    ROUND(
        net_revenue
        / NULLIF(order_count, 0),
        2
    ) AS net_aov

FROM country_performance;