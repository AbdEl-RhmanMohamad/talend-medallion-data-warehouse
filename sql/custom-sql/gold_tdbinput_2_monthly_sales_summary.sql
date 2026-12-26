-- Job: Gold_Analytics_Model
-- Component: tDBInput_2 (tMSSqlInput) - "Read Data from Silver Layer"
-- Purpose: Monthly sales summary in EGP with top product and city
-- Inputs: silver.transactions joined to silver.currency_rates
-- Outputs: gold.monthly_sales_summary (via tDBOutput_2)
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

WITH cte AS (
    SELECT
        t.*
        ,FORMAT(t.order_date, 'yyyy-MM') AS year_month,
        COALESCE(t.currency, r.from_currency) AS from_currency,
        CASE
            WHEN t.currency = 'EGP' THEN 1.0
            ELSE LAST_VALUE(r.rate) IGNORE NULLS OVER (
                PARTITION BY COALESCE(t.currency, r.from_currency)
                ORDER BY COALESCE(r.[date], t.order_date)
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
             )
        END AS effective_rate
    FROM [medallion_dw_demo].[silver].[transactions] t
    LEFT JOIN [medallion_dw_demo].silver.currency_rates r
        ON t.order_date = r.[date]
        AND t.currency = r.from_currency
),
cte_revenue AS (
    SELECT
        *,
        (quantity * unit_price * effective_rate) AS revenue_egp
    FROM cte
    WHERE effective_rate IS NOT NULL
),
monthly_totals AS (
    SELECT
        year_month,
        SUM(revenue_egp) AS total_revenue_egp,
        COUNT(order_id) AS total_orders
    FROM cte_revenue
    GROUP BY year_month
)
,
product_ranking AS (
    SELECT
        year_month,
        product,
        ROW_NUMBER() OVER (PARTITION BY year_month ORDER BY SUM(revenue_egp) DESC) as rn
    FROM cte_revenue
    GROUP BY year_month, product
),
city_ranking AS (
    SELECT
        year_month,
        city,
        ROW_NUMBER() OVER (PARTITION BY year_month ORDER BY SUM(revenue_egp) DESC) as rn
    FROM cte_revenue
    GROUP BY year_month, city
)
SELECT
    mt.year_month,
    mt.total_revenue_egp,
    mt.total_orders,
    pr.product AS top_product,
    cr.city AS top_city
FROM monthly_totals mt
JOIN product_ranking pr ON mt.year_month = pr.year_month AND pr.rn = 1
JOIN city_ranking cr ON mt.year_month = cr.year_month AND cr.rn = 1
ORDER BY mt.year_month;
