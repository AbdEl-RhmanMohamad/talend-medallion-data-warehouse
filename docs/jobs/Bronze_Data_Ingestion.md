# Bronze_Data_Ingestion

Ingests dummy source data into the SQL Server `bronze` schema with schema checks and reject capture.

![Bronze_Data_Ingestion canvas](images/Bronze_Data_Ingestion.png)

## Inputs

`data/input/transactions/transactions_01..10.csv`, `data/input/customers_dim.csv`, `data/input/currency_rates.csv`, `data/input/bonus/transactions_incremental.csv`, FakerAPI seeded persons (quantity 500, seed 12345).

## Outputs

`bronze.transactions`, `bronze.customers`, `bronze.currency_rates`; reject CSVs under `data/output/`.

## Main components

`tFileList`, `tFileInputDelimited`, `tSchemaComplianceCheck`, `tMap`, `tUniqRow`, `tUnite`, `tREST`, `tExtractJSONFields`, `tMSSqlConnection`, `tMSSqlOutput`, `tMSSqlClose`.

## Logic

Loops over transaction files, splits valid vs rejected rows (rejects get error code/message and file name, deduplicated to CSV), unites accepted rows into `bronze.transactions`. The incremental file uses insert-if-not-exists for idempotency. Customers are joined with FakerAPI names; currency rates are loaded as-is.

## Configuration

Connection and path settings come from the `MedallionDW` context group (`db_host`, `db_port`, `db_name`, `db_user`, `db_password`, `data_dir`). Values in this repository are placeholders.
