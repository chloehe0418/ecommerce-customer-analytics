-- ============================================================
-- Product Performance Analysis
-- ============================================================
-- Purpose:
-- Build product-level revenue metrics for product ranking and
-- revenue concentration analysis.
--
-- Analysis period: Dec 2009 - Nov 2011
-- Grain: One row per StockCode
--
-- Notes:
-- Non-merchandise StockCodes (e.g. postage, manual adjustments,
-- discounts, fees) and gift vouchers are excluded so that the
-- analysis reflects merchandise performance.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Product Performance View
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_product_performance AS

WITH description_rank AS (
    SELECT
        stock_code,
        description,
        COUNT(*) AS description_count,

        ROW_NUMBER() OVER (
            PARTITION BY stock_code
            ORDER BY COUNT(*) DESC, description
        ) AS rn

    FROM online_retail

    WHERE transaction_type = 'Normal Sale'
      AND invoice_date < TIMESTAMP '2011-12-01'

    GROUP BY
        stock_code,
        description
),

stat_cte AS (
    SELECT
        stock_code,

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
        ) AS net_revenue

    FROM online_retail

    WHERE invoice_date < TIMESTAMP '2011-12-01'

      AND stock_code NOT IN (
          'M', 'm',
          'DOT',
          'POST',
          'ADJUST',
          'ADJUST2',
          'S',
          'CRUK',
          'D',
          'B',
          'AMAZONFEE'
      )

      AND description NOT ILIKE '%gift voucher%'

    GROUP BY stock_code
)

SELECT
    s.stock_code,
    d.description,
    s.gross_revenue,
    s.cancelled_revenue,
    s.net_revenue

FROM stat_cte s

JOIN description_rank d
    ON s.stock_code = d.stock_code

WHERE d.rn = 1;


-- ------------------------------------------------------------
-- 2. Top 10 Product Revenue Share
-- ------------------------------------------------------------

WITH ranked_products AS (
    SELECT
        stock_code,
        description,
        net_revenue,

        ROW_NUMBER() OVER (
            ORDER BY net_revenue DESC
        ) AS revenue_rank

    FROM vw_product_performance
)

SELECT
    ROUND(
        SUM(net_revenue)
            FILTER (WHERE revenue_rank <= 10),
        2
    ) AS top_10_net_revenue,

    ROUND(
        SUM(net_revenue),
        2
    ) AS total_merchandise_net_revenue,

    ROUND(
        100.0
        * SUM(net_revenue)
            FILTER (WHERE revenue_rank <= 10)
        / NULLIF(SUM(net_revenue), 0),
        2
    ) AS top_10_revenue_share_pct

FROM ranked_products;


-- ------------------------------------------------------------
-- 3. Products with Non-Positive Net Revenue
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS non_positive_revenue_products
FROM vw_product_performance
WHERE net_revenue <= 0;