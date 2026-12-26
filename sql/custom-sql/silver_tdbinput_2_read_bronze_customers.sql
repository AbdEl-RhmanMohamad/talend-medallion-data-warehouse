-- Job: Silver_Data_Transformation
-- Component: tDBInput_2 (tMSSqlInput) - "Read Customers Data from Bronze Layer"
-- Purpose: Read bronze customers into Silver
-- Inputs: bronze.customers
-- Outputs: Rows fed to name formatting / Silver customers load
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

SELECT *
FROM [medallion_dw_demo].[bronze].[customers];
