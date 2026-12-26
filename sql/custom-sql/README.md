# Custom SQL used in the Talend jobs

These scripts are the custom SQL statements embedded in the Talend job
components, extracted so they can be reviewed without opening Talend Studio.
The job definitions remain the source of truth; if a query changes in Studio,
update the matching file here.

Database and schema names use the demo placeholders from this repository
(`medallion_dw_demo`, `bronze` / `silver` / `gold`). Connection settings come
from the `MedallionDW` context group.

## Silver_Data_Transformation

| Component | File | Purpose |
|---|---|---|
| `tDBInput_1` | [silver_tdbinput_1_read_bronze_transactions.sql](silver_tdbinput_1_read_bronze_transactions.sql) | Read bronze transactions |
| `tDBInput_2` | [silver_tdbinput_2_read_bronze_customers.sql](silver_tdbinput_2_read_bronze_customers.sql) | Read bronze customers |
| `tDBInput_3` | [silver_tdbinput_3_forward_fill_currency_rates.sql](silver_tdbinput_3_forward_fill_currency_rates.sql) | Forward-fill missing currency rates (`LAST_VALUE ... IGNORE NULLS`) |
| `tDBInput_4` | [silver_tdbinput_4_data_quality_log.sql](silver_tdbinput_4_data_quality_log.sql) | Transactions with no usable EGP rate, written to `silver.data_quality_log` |
| `tDBRow_1` | [silver_tdbrow_1_scd2_customer_columns.sql](silver_tdbrow_1_scd2_customer_columns.sql) | Add SCD Type 2 surrogate key / tracking columns if missing |
| `tDBInput_6` | [silver_tdbinput_6_read_silver_customers.sql](silver_tdbinput_6_read_silver_customers.sql) | Read current silver customers for SCD matching |

## Gold_Analytics_Model

| Component | File | Purpose |
|---|---|---|
| `tDBInput_1` | [gold_tdbinput_1_daily_sales_summary.sql](gold_tdbinput_1_daily_sales_summary.sql) | Daily sales summary in EGP |
| `tDBInput_2` | [gold_tdbinput_2_monthly_sales_summary.sql](gold_tdbinput_2_monthly_sales_summary.sql) | Monthly sales summary in EGP, top product/city |
| `tDBInput_3` | [gold_tdbinput_3_top_10_customers.sql](gold_tdbinput_3_top_10_customers.sql) | Top 10 customers by EGP revenue |

`Bronze_Data_Ingestion` and `Main_Medallion_Pipeline` contain no custom SQL:
Bronze loads files/API data with standard Talend components, and Main only
orchestrates the three layer jobs.
