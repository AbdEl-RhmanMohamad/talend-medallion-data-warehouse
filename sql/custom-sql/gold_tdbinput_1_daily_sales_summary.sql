-- Job: Gold_Analytics_Model
-- Component: tDBInput_1 (tMSSqlInput) - "Read Data From Silver Layer"
-- Purpose: Daily sales summary in EGP
-- Inputs: silver.transactions joined to silver.currency_rates
-- Outputs: gold.daily_sales_summary (via tDBOutput_1)
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

with cte as (
SELECT

    t.*,
    COALESCE(r.[date], t.order_date) AS Currency_date,
    COALESCE(t.currency, r.from_currency) AS from_currency,
    'EGP' AS to_currency,

    case
        when
            t.currency = 'EGP' then 1
        else
            LAST_VALUE(r.rate) IGNORE NULLS OVER (
                PARTITION BY COALESCE(t.currency, r.from_currency)
                ORDER BY COALESCE(r.[date], t.order_date)
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
             )
    end as effective_rate
FROM [medallion_dw_demo].[silver].[transactions] t
left JOIN [medallion_dw_demo].silver.currency_rates r
    ON t.order_date = r.[date]
    AND t.currency = r.from_currency

),
cte2 as (

    select
        *
        ,(quantity * unit_price * effective_rate) AS revenue_egp
    from cte
)
select order_date,
    SUM(revenue_egp) as total_revenue_egp,
    count(order_id) as total_orders,
    SUM(revenue_egp)/count(order_id) as avg_order_value_egp
from cte2
where effective_rate is not null
group by order_date
order by order_date;
