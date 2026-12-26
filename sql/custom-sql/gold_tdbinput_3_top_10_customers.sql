-- Job: Gold_Analytics_Model
-- Component: tDBInput_3 (tMSSqlInput)
-- Purpose: Top 10 customers by revenue in EGP
-- Inputs: silver.transactions, silver.currency_rates, silver.customers
-- Outputs: gold.top_10_customers (via tDBOutput_3)
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

WITH cte_revenue AS (
    SELECT
        t.customer_id,
        CASE
            WHEN t.currency = 'EGP' THEN 1.0
            ELSE LAST_VALUE(r.rate) IGNORE NULLS OVER (
                PARTITION BY t.currency
                ORDER BY t.order_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
             )
        END AS effective_rate,
        (t.unit_price * t.quantity) as raw_revenue
    FROM [medallion_dw_demo].[silver].[transactions] t
    LEFT JOIN [medallion_dw_demo].silver.currency_rates r
        ON t.order_date = r.[date]
        AND t.currency = r.from_currency
),
customer_spending AS (
    SELECT
        customer_id,
        SUM(raw_revenue * effective_rate) AS total_revenue_egp
    FROM cte_revenue
    WHERE effective_rate IS NOT NULL
    GROUP BY customer_id
),
final_ranked AS (
    SELECT
        c.customer_id,
        c.firstname + ' ' + c.lastname AS customer_name,
        cs.total_revenue_egp,
        ROW_NUMBER() OVER (ORDER BY cs.total_revenue_egp DESC) AS [rank]
    FROM customer_spending cs
    JOIN [medallion_dw_demo].[silver].[customers] c ON cs.customer_id = c.customer_id
)
SELECT
    [rank],
    customer_id,
    customer_name,
    total_revenue_egp
FROM final_ranked
WHERE [rank] <= 10
ORDER BY [rank] ASC;
