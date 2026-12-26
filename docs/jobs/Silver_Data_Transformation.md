# Silver_Data_Transformation

Cleans and conforms Bronze data into the `silver` schema, logs data-quality issues, and applies SCD Type 2 customer history.

![Silver_Data_Transformation canvas](images/Silver_Data_Transformation.png)

## Inputs

`bronze.transactions`, `bronze.customers`, `bronze.currency_rates`, `data/input/bonus/customers_updated.csv`.

## Outputs

`silver.transactions`, `silver.customers` (with SCD Type 2 columns), `silver.currency_rates`, `silver.data_quality_log`; rejected rows CSV under `data/output/`.

## Main components

`tMSSqlInput`, `tUniqRow`, `tReplace`, `tMap`, `tSchemaComplianceCheck`, `tSortRow`, `tMSSqlRow`, `tMSSqlSCD`, `tMSSqlOutput`.

## Logic

Deduplicates transactions, standardises currency units, rejects non-positive price/quantity rows to CSV, trims and proper-cases customer names, forward-fills missing exchange rates with `LAST_VALUE ... IGNORE NULLS`, builds the data-quality log with EGP conversion logic, adds SCD tracking columns if missing, and applies customer updates through `tMSSqlSCD`.

## Custom SQL

Extracted under [sql/custom-sql/](../../sql/custom-sql/README.md):

- [`tDBInput_1` — read bronze transactions](../../sql/custom-sql/silver_tdbinput_1_read_bronze_transactions.sql)
- [`tDBInput_2` — read bronze customers](../../sql/custom-sql/silver_tdbinput_2_read_bronze_customers.sql)
- [`tDBInput_3` — forward-fill currency rates](../../sql/custom-sql/silver_tdbinput_3_forward_fill_currency_rates.sql)
- [`tDBInput_4` — data-quality log query](../../sql/custom-sql/silver_tdbinput_4_data_quality_log.sql)
- [`tDBRow_1` — SCD Type 2 customer columns DDL](../../sql/custom-sql/silver_tdbrow_1_scd2_customer_columns.sql)
- [`tDBInput_6` — read silver customers for SCD matching](../../sql/custom-sql/silver_tdbinput_6_read_silver_customers.sql)

## Configuration

Connection and path settings come from the `MedallionDW` context group (`db_host`, `db_port`, `db_name`, `db_user`, `db_password`, `data_dir`). Values in this repository are placeholders.
