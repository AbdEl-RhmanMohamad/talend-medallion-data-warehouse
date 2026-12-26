-- Job: Silver_Data_Transformation
-- Component: tDBInput_3 (tMSSqlInput) - "Read Currency Rates From Bronze Layer"
-- Purpose: Forward-fill missing currency rates
-- Inputs: bronze.currency_rates
-- Outputs: silver.currency_rates (via tDBOutput_3, after dedup/sort)
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

SELECT
    [date],
    from_currency,
    to_currency,
    LAST_VALUE(rate) IGNORE NULLS OVER (
        PARTITION BY from_currency
        ORDER BY [date]
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) as effective_rate
FROM [medallion_dw_demo].Bronze.currency_rates;
