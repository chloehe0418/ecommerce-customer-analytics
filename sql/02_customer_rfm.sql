-- ============================================================
-- Customer RFM Segmentation
-- ============================================================
-- Purpose:
-- Segment identified customers based on Recency, Frequency,
-- and Monetary value for customer-level performance analysis.
--
-- Analysis period: Dec 2009 - Nov 2011
-- Grain: One row per customer
-- ============================================================

CREATE OR REPLACE VIEW vw_customer_rfm AS

WITH customer_summary AS (
    SELECT
        customer_id,
        MAX(invoice_date) AS last_purchase_date,
        COUNT(DISTINCT invoice) AS frequency,
        DATE '2011-12-01' - MAX(invoice_date)::DATE AS recency,
        SUM(revenue) AS monetary
    FROM online_retail
    WHERE transaction_type = 'Normal Sale'
      AND has_customer_id = TRUE
      AND invoice_date < TIMESTAMP '2011-12-01'
    GROUP BY customer_id
),

score_cte AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_summary
),

customer_score AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4
                 AND f_score >= 4
                 AND m_score >= 4
                THEN 'Champions'

            WHEN r_score >= 3
                 AND f_score >= 4
                THEN 'Loyal Customers'

            WHEN r_score >= 4
                 AND f_score <= 3
                THEN 'Potential Loyalists'

            WHEN r_score <= 2
                 AND f_score >= 3
                THEN 'At Risk'

            WHEN r_score <= 2
                 AND f_score <= 2
                THEN 'Hibernating'

            ELSE 'Others'
        END AS customer_segment
    FROM score_cte
)

SELECT
    customer_id,
    last_purchase_date,
    recency,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    customer_segment
FROM customer_score;