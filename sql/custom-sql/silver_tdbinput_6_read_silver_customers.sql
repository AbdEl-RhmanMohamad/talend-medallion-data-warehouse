-- Job: Silver_Data_Transformation
-- Component: tDBInput_6 (tMSSqlInput)
-- Purpose: Read current silver customers for SCD Type 2 matching
-- Inputs: silver.customers
-- Outputs: Lookup rows for customer-update mapping / tMSSqlSCD
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

select * from silver.customers;
