-- Job: Silver_Data_Transformation
-- Component: tDBRow_1 (tMSSqlRow)
-- Purpose: Add SCD Type 2 surrogate key and tracking columns to silver.customers if missing
-- Inputs: silver.customers (DDL)
-- Outputs: silver.customers altered in place
-- Note: Extracted from the Talend job definition in this repository.
-- Database name shown is the demo placeholder (medallion_dw_demo);
-- connection settings come from the MedallionDW context group.

/* 1. Add the Surrogate Key (Primary Key) if it's missing */
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[silver].[customers]') AND name = 'customer_sk')
BEGIN
    ALTER TABLE [silver].[customers] ADD customer_sk INT IDENTITY(1,1) PRIMARY KEY;
END

/* 2. Add SCD Tracking Columns if they are missing */
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[silver].[customers]') AND name = 'is_current')
BEGIN
    ALTER TABLE [silver].[customers]
    ADD [valid_from] DATETIME null,
        [valid_to] DATETIME DEFAULT '9999-12-31 00:00:00' WITH VALUES,
        [is_current] BIT DEFAULT 1 WITH VALUES;
END;
