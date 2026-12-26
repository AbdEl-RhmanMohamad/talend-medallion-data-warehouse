-- Job: Silver_Data_Transformation
-- Component: tDBInput_1 (tMSSqlInput) - "Read Transaction Data from Bronze Layer"
-- Purpose: Read bronze transactions into Silver
-- Inputs: bronze.transactions
-- Outputs: Rows fed to deduplication/cleaning in Silver job
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

SELECT bronze.transactions.order_id,
		bronze.transactions.order_date,
		bronze.transactions.customer_id,
		bronze.transactions.city,
		bronze.transactions.product,
		bronze.transactions.quantity,
		bronze.transactions.unit_price,
		bronze.transactions.currency,
		bronze.transactions.payment_type
FROM	bronze.transactions;
