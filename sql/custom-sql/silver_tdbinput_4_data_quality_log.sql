-- Job: Silver_Data_Transformation
-- Component: tDBInput_4 (tMSSqlInput)
-- Purpose: Find transactions with no usable EGP exchange rate for the data-quality log
-- Inputs: silver.transactions joined to silver.currency_rates
-- Outputs: silver.data_quality_log (via tDBOutput_4)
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
select [order_id]
      ,[order_date]
      ,[customer_id]
      ,[city]
      ,[product]
      ,[quantity]
      ,[unit_price]
      ,[currency]
      ,[payment_type],
    SUM(revenue_egp) as total_revenue_egp,
    count(order_id) as total_orders,
    SUM(revenue_egp)/count(order_id) as avg_order_value_egp
from cte2
where effective_rate is null
group by [order_id]
      ,[order_date]
      ,[customer_id]
      ,[city]
      ,[product]
      ,[quantity]
      ,[unit_price]
      ,[currency]
      ,[payment_type];
